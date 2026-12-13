output "resource_group_id" {
  description = "Resource ID of the environment Resource Group."
  value       = module.resource_group.id
}

output "resource_group_name" {
  description = "Name of the environment Resource Group."
  value       = module.resource_group.name
}

output "vnet_id" {
  description = "Resource ID of the environment Virtual Network."
  value       = module.network.vnet_id
}

output "subnet_ids" {
  description = "Map of subnet names to Resource IDs."
  value       = module.network.subnet_ids
}

output "nsg_ids" {
  description = "Map of subnet names to Network Security Group IDs."
  value       = module.network.nsg_ids
}

output "key_vault_id" {
  description = "Resource ID of the environment Key Vault."
  value       = module.key_vault.id
}

output "key_vault_uri" {
  description = "URI of the environment Key Vault."
  value       = module.key_vault.vault_uri
}

output "storage_account_id" {
  description = "Resource ID of the environment Storage Account."
  value       = module.storage_account.id
}

output "storage_account_name" {
  description = "Name of the environment Storage Account."
  value       = module.storage_account.name
}

output "storage_primary_blob_endpoint" {
  description = "Primary Blob endpoint of the environment Storage Account."
  value       = module.storage_account.primary_blob_endpoint
}
