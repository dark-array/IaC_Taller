variable "zone_name" {
  description = "Zona DNS administrada en Cloudflare."
  type        = string
}

variable "api_url" {
  description = "URL de origen de la API."
  type        = string
}

variable "record_type" {
  description = "CNAME para hostname o A para IPv4."
  type        = string
  default     = "CNAME"
}

variable "record_name" {
  description = "Subdominio público."
  type        = string
  default     = "asistencia"
}

variable "enable_strict_ssl" {
  description = "Activa Full strict cuando el origen usa HTTPS."
  type        = bool
  default     = true
}
