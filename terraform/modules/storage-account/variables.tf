variable "name" {
  description = "Globally unique Storage Account name (3-24 lowercase alphanumeric characters)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.name))
    error_message = "Storage Account name must be 3-24 lowercase letters and digits only."
  }
}

variable "resource_group_name" {
  description = "Name of the Resource Group for the Storage Account."
  type        = string

  validation {
    condition     = length(trimspace(var.resource_group_name)) > 0
    error_message = "resource_group_name must not be empty."
  }
}

variable "location" {
  description = "Azure region where the Storage Account will be created."
  type        = string

  validation {
    condition     = length(trimspace(var.location)) > 0
    error_message = "location must not be empty."
  }
}

variable "account_tier" {
  description = "Performance tier of the Storage Account ('Standard' or 'Premium')."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "Premium"], var.account_tier)
    error_message = "account_tier must be 'Standard' or 'Premium'."
  }
}

variable "account_replication_type" {
  description = "Replication strategy ('LRS', 'GRS', 'RAGRS', 'ZRS', 'GZRS', 'RAGZRS')."
  type        = string
  default     = "ZRS"

  validation {
    condition     = contains(["LRS", "GRS", "RAGRS", "ZRS", "GZRS", "RAGZRS"], var.account_replication_type)
    error_message = "account_replication_type must be one of LRS, GRS, RAGRS, ZRS, GZRS, or RAGZRS."
  }
}

variable "account_kind" {
  description = "Kind of Storage Account ('StorageV2', 'BlobStorage', 'BlockBlobStorage', 'FileStorage')."
  type        = string
  default     = "StorageV2"

  validation {
    condition     = contains(["StorageV2", "BlobStorage", "BlockBlobStorage", "FileStorage"], var.account_kind)
    error_message = "account_kind must be one of StorageV2, BlobStorage, BlockBlobStorage, or FileStorage."
  }
}

variable "shared_access_key_enabled" {
  description = "Allow authorization with Shared Access Keys (false enforces Microsoft Entra ID RBAC)."
  type        = bool
  default     = false
}

variable "public_network_access_enabled" {
  description = "Allow public network access to the Storage Account."
  type        = bool
  default     = false
}

variable "versioning_enabled" {
  description = "Enable blob versioning for data protection."
  type        = bool
  default     = true
}

variable "blob_soft_delete_retention_days" {
  description = "Retention period in days for soft-deleted blobs (1-365)."
  type        = number
  default     = 30

  validation {
    condition     = var.blob_soft_delete_retention_days >= 1 && var.blob_soft_delete_retention_days <= 365 && floor(var.blob_soft_delete_retention_days) == var.blob_soft_delete_retention_days
    error_message = "blob_soft_delete_retention_days must be an integer between 1 and 365."
  }
}

variable "container_soft_delete_retention_days" {
  description = "Retention period in days for soft-deleted blob containers (1-365)."
  type        = number
  default     = 30

  validation {
    condition     = var.container_soft_delete_retention_days >= 1 && var.container_soft_delete_retention_days <= 365 && floor(var.container_soft_delete_retention_days) == var.container_soft_delete_retention_days
    error_message = "container_soft_delete_retention_days must be an integer between 1 and 365."
  }
}

variable "network_rules" {
  description = "Network firewall rules restricting access to the Storage Account."
  type = object({
    default_action             = optional(string, "Deny")
    bypass                     = optional(list(string), ["AzureServices"])
    ip_rules                   = optional(list(string), [])
    virtual_network_subnet_ids = optional(list(string), [])
  })
  default = {}

  validation {
    condition     = contains(["Allow", "Deny"], var.network_rules.default_action)
    error_message = "network_rules.default_action must be 'Allow' or 'Deny'."
  }

  validation {
    condition     = alltrue([for b in var.network_rules.bypass : contains(["AzureServices", "Logging", "Metrics", "None"], b)])
    error_message = "network_rules.bypass entries must be AzureServices, Logging, Metrics, or None."
  }
}

variable "containers" {
  description = "Set of private blob container names to provision inside the Storage Account."
  type        = set(string)
  default     = []

  validation {
    condition = alltrue([
      for c in var.containers : can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", c)) && !can(regex("--", c))
    ])
    error_message = "Each container name must be 3-63 lowercase alphanumeric/hyphen characters with no consecutive hyphens."
  }
}

variable "lock_level" {
  description = "Optional management lock level ('CanNotDelete' or 'ReadOnly') applied to the Storage Account."
  type        = string
  default     = null

  validation {
    condition     = var.lock_level == null || contains(["CanNotDelete", "ReadOnly"], var.lock_level)
    error_message = "lock_level must be null, 'CanNotDelete', or 'ReadOnly'."
  }
}

variable "tags" {
  description = "Map of governance tags applied to the Storage Account."
  type        = map(string)
  default     = {}

  validation {
    condition     = contains(keys(var.tags), "Environment") && contains(keys(var.tags), "ManagedBy")
    error_message = "Governance tags must include at least 'Environment' and 'ManagedBy'."
  }
}
