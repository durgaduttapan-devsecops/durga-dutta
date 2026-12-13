subscription_id = "00000000-0000-0000-0000-000000000000"
project         = "core"
environment     = "staging"
location        = "eastus2"
location_short  = "eus2"
unique_suffix   = "01"

resource_group_lock_level = "CanNotDelete"

vnet_address_space = ["10.20.0.0/16"]

subnets = {
  "snet-app" = {
    address_prefixes  = ["10.20.1.0/24"]
    service_endpoints = ["Microsoft.KeyVault", "Microsoft.Storage"]
    nsg_rules = {
      "allow-https-inbound-vnet" = {
        priority                   = 100
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "443"
        source_address_prefix      = "VirtualNetwork"
        destination_address_prefix = "10.20.1.0/24"
        description                = "Allow internal HTTPS traffic within the VNet."
      }
      "deny-all-inbound" = {
        priority                   = 4096
        direction                  = "Inbound"
        access                     = "Deny"
        protocol                   = "*"
        source_port_range          = "*"
        destination_port_range     = "*"
        source_address_prefix      = "*"
        destination_address_prefix = "*"
        description                = "Explicitly deny all other inbound traffic."
      }
    }
  }
  "snet-data" = {
    address_prefixes  = ["10.20.2.0/24"]
    service_endpoints = ["Microsoft.KeyVault", "Microsoft.Storage"]
    nsg_rules = {
      "allow-app-to-data-tls" = {
        priority                   = 100
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_ranges    = ["443", "1433", "5432"]
        source_address_prefix      = "10.20.1.0/24"
        destination_address_prefix = "10.20.2.0/24"
        description                = "Allow TLS/DB ports only from application subnet."
      }
      "deny-all-inbound" = {
        priority                   = 4096
        direction                  = "Inbound"
        access                     = "Deny"
        protocol                   = "*"
        source_port_range          = "*"
        destination_port_range     = "*"
        source_address_prefix      = "*"
        destination_address_prefix = "*"
        description                = "Explicitly deny all other inbound traffic."
      }
    }
  }
  "snet-private-endpoints" = {
    address_prefixes                  = ["10.20.3.0/24"]
    private_endpoint_network_policies = "Disabled"
    create_nsg                        = true
  }
}

key_vault_sku                           = "standard"
key_vault_purge_protection_enabled      = true
key_vault_public_network_access_enabled = false

storage_account_replication_type      = "ZRS"
storage_public_network_access_enabled = false
storage_containers                    = ["app-data", "audit-logs"]

allowed_ip_cidrs            = []
network_allowed_subnet_keys = ["snet-app", "snet-data"]

tags = {
  CostCenter = "CC-STG-001"
  Owner      = "Platform-Engineering"
}
