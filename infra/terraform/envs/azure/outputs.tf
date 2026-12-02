output "api_url" {
  value = module.platform.api_url
}

output "public_url" {
  value = var.enable_cloudflare ? module.cloudflare[0].public_url : module.platform.api_url
}

output "storage_name" {
  value = module.platform.storage_name
}

output "db_server" {
  value = module.platform.db_server
}
