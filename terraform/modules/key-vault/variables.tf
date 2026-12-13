variable "name" {
  description = "Globally unique name of the Azure Key Vault (3-24 chars, alphanumeric and hyphens)."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$", var.name)) && !can(regex("--", var.name))
    error_message = "Key Vault name must be 3-24 characters, start with a letter, end with alphanumeric, and contain no consecutive hyphens."
  }
}

variable "resource_group_name" {
  description = "Name of the Resource Group for the Key Vault."
  type        = string

  validation {
    condition     = length(trimspace(var.resource_group_name)) > 0
    error_message = "resource_group_name must not be empty."
  }
}

variable "location" {
  description = "Azure region where the Key Vault will be deployed."
  type        = string

  validation {
    condition     = length(trimspace(var.location)) > 0
    error_message = "location must not be empty."
  }
}

variable "tenant_id" {
  description = "Microsoft Entra ID (Azure AD) tenant UUID."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.tenant_id))
    error_message = "tenant_id must be a valid UUID."
  }
}

variable "sku_name" {
  description = "Key Vault SKU ('standard' or 'premium' for HSM-backed keys)."
  type        = string
  default     = "standard"

  validation {
    condition     = contains(["standard", "premium"], var.sku_name)
    error_message = "sku_name must be either 'standard' or 'premium'."
  }
}

variable "soft_delete_retention_days" {
  description = "Number of days to retain soft-deleted vaults and objects (7-90)."
  type        = number
  default     = 90

  validation {
    condition     = var.soft_delete_retention_days >= 7 && var.soft_delete_retention_days <= 90 && floor(var.soft_delete_retention_days) == var.soft_delete_retention_days
    error_message = "soft_delete_retention_days must be an integer between 7 and 90."
  }
}

variable "purge_protection_enabled" {
  description = "Enable purge protection to prevent permanent deletion before retention expires (recommended true for production)."
  type        = bool
  default     = true
}

variable "rbac_authorization_enabled" {
  description = "Use Azure RBAC for Key Vault data plane authorization instead of legacy access policies."
  type        = bool
  default     = true
}

variable "public_network_access_enabled" {
  description = "Whether public network access is permitted to the Key Vault."
  type        = bool
  default     = false
}

variable "network_acls" {
  description = "Network firewall rules restricting access to the Key Vault."
  type = object({
    default_action             = optional(string, "Deny")
    bypass                     = optional(string, "AzureServices")
    ip_rules                   = optional(list(string), [])
    virtual_network_subnet_ids = optional(list(string), [])
  })
  default = {}

  validation {
    condition     = contains(["Allow", "Deny"], var.network_acls.default_action)
    error_message = "network_acls.default_action must be 'Allow' or 'Deny'."
  }

  validation {
    condition     = contains(["AzureServices", "None"], var.network_acls.bypass)
    error_message = "network_acls.bypass must be 'AzureServices' or 'None'."
  }
}

variable "lock_level" {
  description = "Optional management lock level ('CanNotDelete' or 'ReadOnly') applied to the Key Vault."
  type        = string
  default     = null

  validation {
    condition     = var.lock_level == null || contains(["CanNotDelete", "ReadOnly"], var.lock_level)
    error_message = "lock_level must be null, 'CanNotDelete', or 'ReadOnly'."
  }
}

variable "tags" {
  description = "Map of governance tags applied to the Key Vault."
  type        = map(string)
  default     = {}

  validation {
    condition     = contains(keys(var.tags), "Environment") && contains(keys(var.tags), "ManagedBy")
    error_message = "Governance tags must include at least 'Environment' and 'ManagedBy'."
  }
}
