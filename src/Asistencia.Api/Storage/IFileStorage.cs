namespace Asistencia.Api.Storage;

public interface IFileStorage
{
    Task<string> UploadAsync(string fileName, Stream content, string contentType, CancellationToken ct = default);

    /// <summary>URL usable en el navegador (presign / path público). Por defecto la misma referencia guardada.</summary>
    Task<string> GetReadUrlAsync(string storedUrl, CancellationToken ct = default) =>
        Task.FromResult(storedUrl);
}
