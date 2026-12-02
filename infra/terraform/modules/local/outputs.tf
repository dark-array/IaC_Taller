output "api_url" {
  description = "API ejecutada por Docker Compose."
  value       = "http://localhost:8080"
}

output "storage_name" {
  description = "Bucket creado en LocalStack."
  value       = aws_s3_bucket.fotos.bucket
}

output "db_server" {
  description = "SQL Server ejecutado por Docker Compose."
  value       = "localhost,1433"
}
