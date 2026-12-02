output "public_url" {
  description = "URL pública protegida por Cloudflare."
  value       = "https://${var.record_name}.${var.zone_name}"
}
