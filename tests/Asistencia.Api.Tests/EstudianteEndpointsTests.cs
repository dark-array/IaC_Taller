using System.Net;
using System.Net.Http.Json;
using Asistencia.Api.Data;
using Asistencia.Api.Models;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.Extensions.DependencyInjection;

namespace Asistencia.Api.Tests;

public class EstudianteEndpointsTests : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly HttpClient _client;

    public EstudianteEndpointsTests(WebApplicationFactory<Program> factory)
    {
        _client = factory.WithWebHostBuilder(builder =>
        {
            builder.UseEnvironment("Testing");
            builder.ConfigureServices(services =>
            {
                // EF Core 10: quitar SqlServer por completo antes de registrar InMemory.
                foreach (var d in services.Where(IsEfRegistration).ToList())
                    services.Remove(d);

                services.AddDbContext<AsistenciaDbContext>(o =>
                    o.UseInMemoryDatabase("asistencia-tests"));
            });
        }).CreateClient();
    }

    private static bool IsEfRegistration(ServiceDescriptor d) =>
        d.ServiceType == typeof(AsistenciaDbContext)
        || d.ServiceType == typeof(DbContextOptions)
        || d.ServiceType == typeof(DbContextOptions<AsistenciaDbContext>)
        || d.ServiceType == typeof(IDbContextOptionsConfiguration<AsistenciaDbContext>)
        || (d.ServiceType.IsGenericType
            && d.ServiceType.GetGenericTypeDefinition() == typeof(DbContextOptions<>));

    [Fact]
    public async Task Health_Ok()
    {
        var res = await _client.GetAsync("/health");
        Assert.Equal(HttpStatusCode.OK, res.StatusCode);
    }

    [Fact]
    public async Task Info_DevuelveNube()
    {
        var res = await _client.GetAsync("/info");
        res.EnsureSuccessStatusCode();
        var json = await res.Content.ReadFromJsonAsync<Dictionary<string, object>>();
        Assert.NotNull(json);
        Assert.True(json.ContainsKey("nube"));
    }

    [Fact]
    public async Task Crud_Estudiante()
    {
        var create = await _client.PostAsJsonAsync("/estudiantes", new { nombre = "Ana", carnet = "A001", presente = true });
        Assert.Equal(HttpStatusCode.Created, create.StatusCode);
        var entity = await create.Content.ReadFromJsonAsync<Estudiante>();
        Assert.NotNull(entity);

        var list = await _client.GetFromJsonAsync<List<Estudiante>>("/estudiantes");
        Assert.Contains(list!, e => e.Id == entity.Id);

        var del = await _client.DeleteAsync($"/estudiantes/{entity.Id}");
        Assert.Equal(HttpStatusCode.NoContent, del.StatusCode);
    }
}
