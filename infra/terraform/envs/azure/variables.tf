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
  description = "Región de Azure."
  type        = string
}

variable "image_tag" {
  description = "Etiqueta de la imagen."
  type        = string
}

variable "min_replicas" {
  description = "Réplicas mínimas."
  type        = number
}

variable "max_replicas" {
  description = "Réplicas máximas."
  type        = number
}

variable "cpu" {
  description = "CPU por réplica."
  type        = number
}

variable "memory" {
  description = "Memoria por réplica."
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
  description = "Publica asistencia en Cloudflare."
  type        = bool
}

variable "cloudflare_zone" {
  description = "Zona DNS, sin asistencia."
  type        = string
}

variable "cloudflare_record_name" {
  description = "Subdominio Cloudflare (ej. asistencia-azure)."
  type        = string
  default     = "asistencia-azure"
}

variable "owner" {
  description = "Responsable de los recursos."
  type        = string
}

variable "sql_admin_password" {
  description = "Definir por variable segura TF_VAR_sql_admin_password."
  type        = string
  sensitive   = true
}
