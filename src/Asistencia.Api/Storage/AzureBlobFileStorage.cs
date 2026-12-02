using Azure.Storage.Blobs;
using Azure.Storage.Blobs.Models;

namespace Asistencia.Api.Storage;

public class AzureBlobFileStorage(BlobServiceClient client, IConfiguration config) : IFileStorage
{
    private readonly string _container = config["Storage:Container"] ?? "fotos";

    public async Task<string> UploadAsync(string fileName, Stream content, string contentType, CancellationToken ct = default)
    {
        var container = client.GetBlobContainerClient(_container);
        await container.CreateIfNotExistsAsync(PublicAccessType.None, cancellationToken: ct);

        var blob = container.GetBlobClient(fileName);
        await blob.UploadAsync(content, new BlobHttpHeaders { ContentType = contentType }, cancellationToken: ct);
        return blob.Uri.ToString();
    }
}
