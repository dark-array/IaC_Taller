namespace Asistencia.Api.Storage;

public interface IFileStorage
{
    Task<string> UploadAsync(string fileName, Stream content, string contentType, CancellationToken ct = default);
}
