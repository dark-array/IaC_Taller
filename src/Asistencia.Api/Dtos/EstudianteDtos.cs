namespace Asistencia.Api.Dtos;

public record EstudianteCreateDto(string Nombre, string Carnet, bool Presente = true);
public record EstudianteUpdateDto(string Nombre, string Carnet, bool Presente, DateTime? Fecha);
