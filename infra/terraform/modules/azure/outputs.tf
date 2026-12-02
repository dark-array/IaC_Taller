output "api_url" {
  description = "URL pública de Container Apps."
  value       = "https://${azurerm_container_app.api.latest_revision_fqdn}"
}

output "storage_name" {
  description = "Nombre de la cuenta de Storage."
  value       = azurerm_storage_account.main.name
}

output "db_server" {
  description = "Servidor lógico de Azure SQL."
  value       = azurerm_mssql_server.main.fully_qualified_domain_name
}

output "acr_login_server" {
  description = "Servidor del registro de contenedores."
  value       = azurerm_container_registry.main.login_server
}
