resource "random_string" "suffix" {
  length  = 6
  lower   = true
  upper   = false
  numeric = true
  special = false
}

locals {
  prefix = lower(replace("${var.project_name}-${var.environment}", "_", "-"))
  tags = {
    project     = var.project_name
    environment = var.environment
    owner       = var.owner
    managed_by  = "terraform"
  }
}

resource "aws_s3_bucket" "fotos" {
  bucket        = "${local.prefix}-fotos-${random_string.suffix.result}"
  force_destroy = true
  tags          = local.tags
}

resource "aws_secretsmanager_secret" "sql" {
  name                    = "${local.prefix}/sql-connection-${random_string.suffix.result}"
  recovery_window_in_days = 0
  tags                    = local.tags
}

resource "aws_secretsmanager_secret_version" "sql" {
  secret_id     = aws_secretsmanager_secret.sql.id
  secret_string = var.local_connection_string
}
