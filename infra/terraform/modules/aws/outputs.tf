output "api_url" {
  description = "URL pública del ALB."
  value       = "http://${aws_lb.api.dns_name}"
}

output "storage_name" {
  description = "Nombre del bucket S3."
  value       = aws_s3_bucket.fotos.bucket
}

output "db_server" {
  description = "Endpoint de RDS SQL Server."
  value       = aws_db_instance.main.address
}

output "ecr_repository_url" {
  description = "Repositorio de imágenes."
  value       = aws_ecr_repository.api.repository_url
}
