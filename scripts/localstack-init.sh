#!/bin/sh
set -e
awslocal s3 mb s3://asistencia-fotos || true
awslocal secretsmanager create-secret --name asistencia/db --secret-string '{"ConnectionString":"Server=sql;Database=Asistencia;User Id=sa;Password=Your_password123;TrustServerCertificate=True;"}' || true
echo "LocalStack listo: S3 + Secrets Manager"
