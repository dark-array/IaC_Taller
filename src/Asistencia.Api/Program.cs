using Amazon.S3;
using Asistencia.Api.Data;
using Asistencia.Api.Dtos;
using Asistencia.Api.Models;
using Asistencia.Api.Storage;
using Azure.Storage.Blobs;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

var dbProvider = (builder.Configuration["Database:Provider"]
    ?? Environment.GetEnvironmentVariable("Database__Provider")
    ?? "sqlserver").ToLowerInvariant();

if (dbProvider is "inmemory" or "memory")
{
    // Demo local sin Docker/SQL
    builder.Services.AddDbContext<AsistenciaDbContext>(o => o.UseInMemoryDatabase("asistencia-local"));
}
else
{
    var connectionString = builder.Configuration.GetConnectionString("Asistencia")
        ?? Environment.GetEnvironmentVariable("ConnectionStrings__Asistencia")
        ?? "Server=localhost,1433;Database=Asistencia;User Id=sa;Password=Your_password123;TrustServerCertificate=True;";
    builder.Services.AddDbContext<AsistenciaDbContext>(o => o.UseSqlServer(connectionString));
}

var storageProvider = (builder.Configuration["Storage:Provider"]
    ?? Environment.GetEnvironmentVariable("Storage__Provider")
    ?? "local").ToLowerInvariant();

switch (storageProvider)
{
    case "azure":
        builder.Services.AddSingleton(_ =>
            new BlobServiceClient(
                builder.Configuration["Storage:ConnectionString"]
                ?? Environment.GetEnvironmentVariable("Storage__ConnectionString")
                ?? throw new InvalidOperationException("Storage__ConnectionString requerida para Azure.")));
        builder.Services.AddSingleton<IFileStorage, AzureBlobFileStorage>();
        break;
    case "s3":
        builder.Services.AddSingleton<IAmazonS3>(_ =>
        {
            var cfg = new AmazonS3Config();
            var serviceUrl = builder.Configuration["Storage:ServiceUrl"]
                ?? Environment.GetEnvironmentVariable("Storage__ServiceUrl");
            if (!string.IsNullOrWhiteSpace(serviceUrl))
            {
                cfg.ServiceURL = serviceUrl;
                cfg.ForcePathStyle = true;
            }
            return new AmazonS3Client(cfg);
        });
        builder.Services.AddSingleton<IFileStorage, S3FileStorage>();
        break;
    default:
        builder.Services.AddSingleton<IFileStorage, LocalFileStorage>();
        break;
}

var app = builder.Build();

using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<AsistenciaDbContext>();
    if (db.Database.IsRelational())
        db.Database.Migrate(); // demo SQL Server
    else
        db.Database.EnsureCreated(); // InMemory / Testing
}

app.UseSwagger();
app.UseSwaggerUI();
app.UseDefaultFiles();
app.UseStaticFiles();

app.MapGet("/health", () => Results.Ok(new { status = "ok" }));

app.MapGet("/info", (IConfiguration config, IHostEnvironment env) =>
{
    var cloud = config["CLOUD"] ?? Environment.GetEnvironmentVariable("CLOUD") ?? "local";
    return Results.Ok(new
    {
        nube = cloud,
        region = config["REGION"] ?? Environment.GetEnvironmentVariable("REGION") ?? "local",
        host = Environment.MachineName,
        ambiente = env.EnvironmentName,
        version = config["APP_VERSION"] ?? Environment.GetEnvironmentVariable("APP_VERSION") ?? "0.1.0",
        fechaDespliegue = config["DEPLOYED_AT"] ?? Environment.GetEnvironmentVariable("DEPLOYED_AT") ?? DateTime.UtcNow.ToString("o"),
        storageProvider
    });
});

app.MapGet("/estudiantes", async (AsistenciaDbContext db) =>
    await db.Estudiantes.AsNoTracking().OrderByDescending(e => e.Fecha).ToListAsync());

app.MapGet("/estudiantes/{id:int}", async (int id, AsistenciaDbContext db) =>
{
    var item = await db.Estudiantes.AsNoTracking().FirstOrDefaultAsync(e => e.Id == id);
    return item is null ? Results.NotFound() : Results.Ok(item);
});

app.MapPost("/estudiantes", async (EstudianteCreateDto dto, AsistenciaDbContext db) =>
{
    var entity = new Estudiante
    {
        Nombre = dto.Nombre,
        Carnet = dto.Carnet,
        Presente = dto.Presente,
        Fecha = DateTime.UtcNow
    };
    db.Estudiantes.Add(entity);
    await db.SaveChangesAsync();
    return Results.Created($"/estudiantes/{entity.Id}", entity);
});

app.MapPut("/estudiantes/{id:int}", async (int id, EstudianteUpdateDto dto, AsistenciaDbContext db) =>
{
    var entity = await db.Estudiantes.FindAsync(id);
    if (entity is null) return Results.NotFound();

    entity.Nombre = dto.Nombre;
    entity.Carnet = dto.Carnet;
    entity.Presente = dto.Presente;
    if (dto.Fecha.HasValue) entity.Fecha = dto.Fecha.Value;

    await db.SaveChangesAsync();
    return Results.Ok(entity);
});

app.MapDelete("/estudiantes/{id:int}", async (int id, AsistenciaDbContext db) =>
{
    var entity = await db.Estudiantes.FindAsync(id);
    if (entity is null) return Results.NotFound();
    db.Estudiantes.Remove(entity);
    await db.SaveChangesAsync();
    return Results.NoContent();
});

app.MapPost("/estudiantes/{id:int}/foto", async (int id, IFormFile file, AsistenciaDbContext db, IFileStorage storage) =>
{
    var entity = await db.Estudiantes.FindAsync(id);
    if (entity is null) return Results.NotFound();
    if (file.Length == 0) return Results.BadRequest("Archivo vacío.");

    var name = $"{id}-{Guid.NewGuid():N}{Path.GetExtension(file.FileName)}";
    await using var stream = file.OpenReadStream();
    entity.FotoUrl = await storage.UploadAsync(name, stream, file.ContentType, CancellationToken.None);
    await db.SaveChangesAsync();
    return Results.Ok(entity);
}).DisableAntiforgery();

app.Run();

public partial class Program;
