using Amazon.S3;
using Amazon.S3.Model;

namespace Asistencia.Api.Storage;

/// <summary>Compatible con AWS S3, LocalStack y Cloudflare R2.</summary>
public class S3FileStorage(IAmazonS3 s3, IConfiguration config) : IFileStorage
{
    private readonly string _bucket = config["Storage:Bucket"] ?? "asistencia-fotos";
    private readonly TimeSpan _readUrlTtl = TimeSpan.FromHours(1);

    public async Task<string> UploadAsync(string fileName, Stream content, string contentType, CancellationToken ct = default)
    {
        await s3.PutObjectAsync(new PutObjectRequest
        {
            BucketName = _bucket,
            Key = fileName,
            InputStream = content,
            ContentType = contentType
        }, ct);

        // Guardamos referencia estable; la URL de lectura se resuelve al consultar.
        var endpoint = config["Storage:PublicBaseUrl"];
        if (!string.IsNullOrWhiteSpace(endpoint))
            return $"{endpoint.TrimEnd('/')}/{fileName}";

        return $"s3://{_bucket}/{fileName}";
    }

    public Task<string> GetReadUrlAsync(string storedUrl, CancellationToken ct = default)
    {
        if (string.IsNullOrWhiteSpace(storedUrl))
            return Task.FromResult(storedUrl);

        if (storedUrl.StartsWith("http://", StringComparison.OrdinalIgnoreCase)
            || storedUrl.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
            return Task.FromResult(storedUrl);

        var key = storedUrl;
        var bucket = _bucket;
        if (storedUrl.StartsWith("s3://", StringComparison.OrdinalIgnoreCase))
        {
            var path = storedUrl["s3://".Length..];
            var slash = path.IndexOf('/');
            if (slash <= 0 || slash == path.Length - 1)
                return Task.FromResult(storedUrl);
            bucket = path[..slash];
            key = path[(slash + 1)..];
        }

        var url = s3.GetPreSignedURL(new GetPreSignedUrlRequest
        {
            BucketName = bucket,
            Key = key,
            Verb = HttpVerb.GET,
            Expires = DateTime.UtcNow.Add(_readUrlTtl)
        });
        return Task.FromResult(url);
    }
}
