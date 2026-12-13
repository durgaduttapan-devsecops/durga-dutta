output "id" {
  description = "Resource ID of the Azure Storage Account."
  value       = azurerm_storage_account.this.id
}

output "name" {
  description = "Name of the Azure Storage Account."
  value       = azurerm_storage_account.this.name
}

output "primary_blob_endpoint" {
  description = "Primary HTTPS Blob service endpoint."
  value       = azurerm_storage_account.this.primary_blob_endpoint
}

output "identity_principal_id" {
  description = "System-assigned Managed Identity Principal ID of the Storage Account."
  value       = azurerm_storage_account.this.identity[0].principal_id
}

output "container_ids" {
  description = "Map of container names to their Azure Resource IDs."
  value       = { for k, c in azurerm_storage_container.this : k => c.id }
}
