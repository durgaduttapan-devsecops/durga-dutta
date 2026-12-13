output "vnet_id" {
  description = "Resource ID of the Virtual Network."
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Name of the Virtual Network."
  value       = azurerm_virtual_network.this.name
}

output "vnet_address_space" {
  description = "Address space CIDRs assigned to the Virtual Network."
  value       = azurerm_virtual_network.this.address_space
}

output "subnet_ids" {
  description = "Map of subnet names to their Azure Resource IDs."
  value       = { for k, s in azurerm_subnet.this : k => s.id }
}

output "subnet_address_prefixes" {
  description = "Map of subnet names to their assigned CIDR prefixes."
  value       = { for k, s in azurerm_subnet.this : k => s.address_prefixes }
}

output "nsg_ids" {
  description = "Map of subnet names to their associated Network Security Group IDs."
  value       = { for k, n in azurerm_network_security_group.this : k => n.id }
}
