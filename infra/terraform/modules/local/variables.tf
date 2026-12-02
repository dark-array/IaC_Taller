variable "project_name" {
  description = "Nombre corto del proyecto."
  type        = string
}

variable "environment" {
  description = "Ambiente dev o prod."
  type        = string
}

variable "region" {
  description = "Región simulada."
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
  description = "Modo de base local."
  type        = string
}

variable "owner" {
  description = "Responsable del laboratorio."
  type        = string
}

variable "deployed_at" {
  description = "Marca de tiempo del despliegue."
  type        = string
}

variable "local_connection_string" {
  description = "Conexión de SQL usada por Docker Compose."
  type        = string
  sensitive   = true
}
