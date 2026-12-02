namespace Asistencia.Api.Storage;

/// <summary>Fallback local cuando no hay blob/S3 (demo sin storage).</summary>
public class LocalFileStorage(IWebHostEnvironment env) : IFileStorage
{
    public async Task<string> UploadAsync(string fileName, Stream content, string contentType, CancellationToken ct = default)
    {
        var dir = Path.Combine(env.ContentRootPath, "uploads");
        Directory.CreateDirectory(dir);
        var path = Path.Combine(dir, fileName);
        await using var fs = File.Create(path);
        await content.CopyToAsync(fs, ct);
        return $"/uploads/{fileName}";
    }
}
