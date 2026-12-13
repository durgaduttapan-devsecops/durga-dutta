variable "name" {
  description = "Name of the Azure Resource Group (CAF convention recommended, e.g., rg-core-prod-eastus)."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9._()-]{1,90}$", var.name)) && !endswith(var.name, ".")
    error_message = "Resource group name must be 1-90 characters, match ^[a-zA-Z0-9._()-]+$, and not end with a period."
  }
}

variable "location" {
  description = "Azure region where the Resource Group will be created."
  type        = string

  validation {
    condition     = length(trimspace(var.location)) > 0
    error_message = "Location must be a non-empty Azure region name."
  }
}

variable "lock_level" {
  description = "Optional management lock level for the Resource Group ('CanNotDelete' or 'ReadOnly'). Set null to disable."
  type        = string
  default     = null

  validation {
    condition     = var.lock_level == null || contains(["CanNotDelete", "ReadOnly"], var.lock_level)
    error_message = "lock_level must be null, 'CanNotDelete', or 'ReadOnly'."
  }
}

variable "tags" {
  description = "Map of governance tags applied to the Resource Group."
  type        = map(string)
  default     = {}

  validation {
    condition     = contains(keys(var.tags), "Environment") && contains(keys(var.tags), "ManagedBy")
    error_message = "Governance tags must include at least 'Environment' and 'ManagedBy'."
  }
}
