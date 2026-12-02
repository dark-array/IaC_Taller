variable "project_name" {
  description = "Nombre corto del proyecto."
  type        = string
}

variable "environment" {
  description = "Ambiente dev o prod."
  type        = string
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
  description = "Memoria por réplica, por ejemplo 1Gi."
  type        = string
}

variable "db_mode" {
  description = "shared usa Basic; dedicated usa S1."
  type        = string
}

variable "owner" {
  description = "Responsable de los recursos."
  type        = string
}

variable "sql_admin_login" {
  description = "Usuario administrador de SQL."
  type        = string
  default     = "sqladmin"
}

variable "sql_admin_password" {
  description = "Contraseña de laboratorio; no guardar valores reales."
  type        = string
  sensitive   = true
}

variable "deployed_at" {
  description = "Marca de tiempo del despliegue."
  type        = string
}

variable "container_port" {
  description = "Puerto HTTP de la API."
  type        = number
  default     = 8080
}
