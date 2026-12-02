using Amazon.S3;
using Amazon.S3.Model;

namespace Asistencia.Api.Storage;

/// <summary>Compatible con AWS S3, LocalStack y Cloudflare R2.</summary>
public class S3FileStorage(IAmazonS3 s3, IConfiguration config) : IFileStorage
{
    private readonly string _bucket = config["Storage:Bucket"] ?? "asistencia-fotos";

    public async Task<string> UploadAsync(string fileName, Stream content, string contentType, CancellationToken ct = default)
    {
        await s3.PutObjectAsync(new PutObjectRequest
        {
            BucketName = _bucket,
            Key = fileName,
            InputStream = content,
            ContentType = contentType
        }, ct);

        var endpoint = config["Storage:PublicBaseUrl"];
        if (!string.IsNullOrWhiteSpace(endpoint))
            return $"{endpoint.TrimEnd('/')}/{fileName}";

        return $"s3://{_bucket}/{fileName}";
    }
}
