variable "subscription_id" {
  description = "Target Azure Subscription UUID for this environment."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.subscription_id))
    error_message = "subscription_id must be a valid UUID."
  }
}

variable "project" {
  description = "Short workload/project identifier used in CAF resource names (lowercase alphanumeric)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{2,10}$", var.project))
    error_message = "project must be 2-10 lowercase alphanumeric characters."
  }
}

variable "environment" {
  description = "Deployment environment name."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "location" {
  description = "Primary Azure region."
  type        = string
  default     = "eastus2"

  validation {
    condition     = length(trimspace(var.location)) > 0
    error_message = "location must not be empty."
  }
}

variable "location_short" {
  description = "Short region code for CAF naming (e.g., eus2, wus2, weu)."
  type        = string
  default     = "eus2"

  validation {
    condition     = can(regex("^[a-z0-9]{2,6}$", var.location_short))
    error_message = "location_short must be 2-6 lowercase alphanumeric characters."
  }
}

variable "unique_suffix" {
  description = "2-4 character alphanumeric suffix to ensure globally unique Key Vault and Storage names."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{2,4}$", var.unique_suffix))
    error_message = "unique_suffix must be 2-4 lowercase alphanumeric characters."
  }
}

variable "resource_group_lock_level" {
  description = "Optional management lock level for core resources ('CanNotDelete', 'ReadOnly', or null)."
  type        = string
  default     = "CanNotDelete"

  validation {
    condition     = var.resource_group_lock_level == null || contains(["CanNotDelete", "ReadOnly"], var.resource_group_lock_level)
    error_message = "resource_group_lock_level must be null, 'CanNotDelete', or 'ReadOnly'."
  }
}

variable "vnet_address_space" {
  description = "CIDR address space for the landing zone Virtual Network."
  type        = list(string)

  validation {
    condition     = length(var.vnet_address_space) > 0 && alltrue([for cidr in var.vnet_address_space : can(cidrhost(cidr, 0))])
    error_message = "vnet_address_space must contain at least one valid CIDR block."
  }
}

variable "subnets" {
  description = "Subnet definitions passed to the network child module."
  type = map(object({
    address_prefixes                  = list(string)
    service_endpoints                 = optional(list(string), [])
    private_endpoint_network_policies = optional(string, "Disabled")
    default_outbound_access_enabled   = optional(bool, false)
    create_nsg                        = optional(bool, true)
    delegation = optional(object({
      name         = string
      service_name = string
      actions      = list(string)
    }), null)
    nsg_rules = optional(map(object({
      priority                     = number
      direction                    = string
      access                       = string
      protocol                     = string
      source_port_range            = optional(string)
      source_port_ranges           = optional(list(string))
      destination_port_range       = optional(string)
      destination_port_ranges      = optional(list(string))
      source_address_prefix        = optional(string)
      source_address_prefixes      = optional(list(string))
      destination_address_prefix   = optional(string)
      destination_address_prefixes = optional(list(string))
      description                  = optional(string, "")
    })), {})
  }))
}

variable "key_vault_sku" {
  description = "Key Vault SKU ('standard' or 'premium')."
  type        = string
  default     = "premium"

  validation {
    condition     = contains(["standard", "premium"], var.key_vault_sku)
    error_message = "key_vault_sku must be 'standard' or 'premium'."
  }
}

variable "key_vault_purge_protection_enabled" {
  description = "Enable purge protection on the Key Vault."
  type        = bool
  default     = true
}

variable "key_vault_public_network_access_enabled" {
  description = "Enable public network access on the Key Vault."
  type        = bool
  default     = false
}

variable "storage_account_replication_type" {
  description = "Replication type for the Storage Account."
  type        = string
  default     = "GZRS"

  validation {
    condition     = contains(["LRS", "GRS", "RAGRS", "ZRS", "GZRS", "RAGZRS"], var.storage_account_replication_type)
    error_message = "storage_account_replication_type must be one of LRS, GRS, RAGRS, ZRS, GZRS, RAGZRS."
  }
}

variable "storage_public_network_access_enabled" {
  description = "Enable public network access on the Storage Account."
  type        = bool
  default     = false
}

variable "storage_containers" {
  description = "Private blob containers to provision."
  type        = set(string)
  default     = ["app-data", "audit-logs"]
}

variable "allowed_ip_cidrs" {
  description = "List of corporate/CI-CD egress IPv4 addresses or CIDRs allowed through Key Vault and Storage firewalls."
  type        = list(string)
  default     = []
}

variable "network_allowed_subnet_keys" {
  description = "Keys from var.subnets permitted in Key Vault and Storage network rules."
  type        = list(string)
  default     = ["snet-app", "snet-data"]
}

variable "tags" {
  description = "Additional governance tags merged with standard landing zone tags."
  type        = map(string)
  default     = {}
}
