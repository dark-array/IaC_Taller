variable "project_name" {
  description = "Nombre corto del proyecto."
  type        = string
}

variable "environment" {
  description = "Ambiente dev o prod."
  type        = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment debe ser dev o prod."
  }
}

variable "region" {
  description = "Región simulada en LocalStack."
  type        = string
}

variable "image_tag" {
  description = "Versión local de la API."
  type        = string
}

variable "min_replicas" {
  description = "Réplicas para Docker Compose."
  type        = number
}

variable "max_replicas" {
  description = "Máximo para la demostración."
  type        = number
}

variable "cpu" {
  description = "CPU para Docker Compose."
  type        = number
}

variable "memory" {
  description = "Memoria para Docker Compose."
  type        = string
}

variable "db_mode" {
  description = "shared o dedicated."
  type        = string

  validation {
    condition     = contains(["shared", "dedicated"], var.db_mode)
    error_message = "db_mode debe ser shared o dedicated."
  }
}

variable "enable_cloudflare" {
  description = "No se usa para localhost; conserva la interfaz."
  type        = bool
}

variable "cloudflare_zone" {
  description = "Zona de ejemplo; no se publica localmente."
  type        = string
}

variable "owner" {
  description = "Responsable del laboratorio."
  type        = string
}

variable "local_connection_string" {
  description = "Conexión SQL de Compose. Override con TF_VAR_local_connection_string."
  type        = string
  sensitive   = true
  # Mismo valor de demo que docker-compose.yml (solo laboratorio local).
  default     = "Server=sql;Database=Asistencia;User Id=sa;Password=Your_password123;TrustServerCertificate=True;"
}
