using Asistencia.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace Asistencia.Api.Data;

public class AsistenciaDbContext(DbContextOptions<AsistenciaDbContext> options) : DbContext(options)
{
    public DbSet<Estudiante> Estudiantes => Set<Estudiante>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Estudiante>(e =>
        {
            e.HasKey(x => x.Id);
            e.Property(x => x.Nombre).HasMaxLength(200).IsRequired();
            e.Property(x => x.Carnet).HasMaxLength(50).IsRequired();
            e.Property(x => x.FotoUrl).HasMaxLength(500);
        });
    }
}
