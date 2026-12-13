module "landing_zone" {
  source = "../../modules/landing-zone"

  project                                 = var.project
  environment                             = var.environment
  location                                = var.location
  location_short                          = var.location_short
  unique_suffix                           = var.unique_suffix
  resource_group_lock_level               = var.resource_group_lock_level
  vnet_address_space                      = var.vnet_address_space
  subnets                                 = var.subnets
  key_vault_sku                           = var.key_vault_sku
  key_vault_purge_protection_enabled      = var.key_vault_purge_protection_enabled
  key_vault_public_network_access_enabled = var.key_vault_public_network_access_enabled
  storage_account_replication_type        = var.storage_account_replication_type
  storage_public_network_access_enabled   = var.storage_public_network_access_enabled
  storage_containers                      = var.storage_containers
  allowed_ip_cidrs                        = var.allowed_ip_cidrs
  network_allowed_subnet_keys             = var.network_allowed_subnet_keys
  tags                                    = var.tags
}
