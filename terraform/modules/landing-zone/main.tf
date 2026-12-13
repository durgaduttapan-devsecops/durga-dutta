data "azurerm_client_config" "current" {}

locals {
  name_prefix = "${var.project}-${var.environment}-${var.location_short}"

  common_tags = merge(
    {
      Project     = var.project
      Environment = var.environment
      ManagedBy   = "Terraform"
      LandingZone = "Core"
    },
    var.tags
  )

  allowed_subnet_ids = [
    for key in var.network_allowed_subnet_keys : module.network.subnet_ids[key]
    if contains(keys(module.network.subnet_ids), key)
  ]
}

module "resource_group" {
  source = "../resource-group"

  name       = "rg-${local.name_prefix}"
  location   = var.location
  lock_level = var.resource_group_lock_level
  tags       = local.common_tags
}

module "network" {
  source = "../network"

  vnet_name           = "vnet-${local.name_prefix}"
  resource_group_name = module.resource_group.name
  location            = module.resource_group.location
  address_space       = var.vnet_address_space
  subnets             = var.subnets
  tags                = local.common_tags
}

module "key_vault" {
  source = "../key-vault"

  name                          = "kv-${var.project}-${var.environment}-${var.unique_suffix}"
  resource_group_name           = module.resource_group.name
  location                      = module.resource_group.location
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = var.key_vault_sku
  purge_protection_enabled      = var.key_vault_purge_protection_enabled
  rbac_authorization_enabled    = true
  public_network_access_enabled = var.key_vault_public_network_access_enabled
  lock_level                    = var.resource_group_lock_level

  network_acls = {
    default_action             = "Deny"
    bypass                     = "AzureServices"
    ip_rules                   = var.allowed_ip_cidrs
    virtual_network_subnet_ids = local.allowed_subnet_ids
  }

  tags = local.common_tags
}

module "storage_account" {
  source = "../storage-account"

  name                          = "st${var.project}${var.environment}${var.location_short}${var.unique_suffix}"
  resource_group_name           = module.resource_group.name
  location                      = module.resource_group.location
  account_tier                  = "Standard"
  account_replication_type      = var.storage_account_replication_type
  shared_access_key_enabled     = false
  public_network_access_enabled = var.storage_public_network_access_enabled
  containers                    = var.storage_containers
  lock_level                    = var.resource_group_lock_level

  network_rules = {
    default_action             = "Deny"
    bypass                     = ["AzureServices"]
    ip_rules                   = var.allowed_ip_cidrs
    virtual_network_subnet_ids = local.allowed_subnet_ids
  }

  tags = local.common_tags
}
