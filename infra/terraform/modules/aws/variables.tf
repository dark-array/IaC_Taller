variable "project_name" {
  description = "Nombre corto del proyecto."
  type        = string
}

variable "environment" {
  description = "Ambiente dev o prod."
  type        = string
}

variable "region" {
  description = "Región de AWS."
  type        = string
}

variable "image_tag" {
  description = "Etiqueta de la imagen."
  type        = string
}

variable "min_replicas" {
  description = "Tareas mínimas."
  type        = number
}

variable "max_replicas" {
  description = "Tareas máximas."
  type        = number
}

variable "cpu" {
  description = "CPU Fargate, por ejemplo 256."
  type        = number
}

variable "memory" {
  description = "Memoria Fargate en MiB."
  type        = number
}

variable "db_mode" {
  description = "shared usa t3.small; dedicated usa t3.medium."
  type        = string
}

variable "owner" {
  description = "Responsable de los recursos."
  type        = string
}

variable "db_admin_login" {
  description = "Usuario administrador de SQL Server."
  type        = string
  default     = "sqladmin"
}

variable "db_admin_password" {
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
