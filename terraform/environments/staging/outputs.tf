output "resource_group_id" {
  description = "Resource ID of the environment Resource Group."
  value       = module.landing_zone.resource_group_id
}

output "resource_group_name" {
  description = "Name of the environment Resource Group."
  value       = module.landing_zone.resource_group_name
}

output "vnet_id" {
  description = "Resource ID of the environment Virtual Network."
  value       = module.landing_zone.vnet_id
}

output "subnet_ids" {
  description = "Map of subnet names to Resource IDs."
  value       = module.landing_zone.subnet_ids
}

output "nsg_ids" {
  description = "Map of subnet names to Network Security Group IDs."
  value       = module.landing_zone.nsg_ids
}

output "key_vault_id" {
  description = "Resource ID of the environment Key Vault."
  value       = module.landing_zone.key_vault_id
}

output "key_vault_uri" {
  description = "URI of the environment Key Vault."
  value       = module.landing_zone.key_vault_uri
}

output "storage_account_id" {
  description = "Resource ID of the environment Storage Account."
  value       = module.landing_zone.storage_account_id
}

output "storage_account_name" {
  description = "Name of the environment Storage Account."
  value       = module.landing_zone.storage_account_name
}

output "storage_primary_blob_endpoint" {
  description = "Primary Blob endpoint of the environment Storage Account."
  value       = module.landing_zone.storage_primary_blob_endpoint
}
