variable "vnet_name" {
  description = "Name of the Virtual Network."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9][a-zA-Z0-9._-]{0,62}[a-zA-Z0-9_]$", var.vnet_name))
    error_message = "VNet name must be 2-64 characters, start with alphanumeric, and end with alphanumeric or underscore."
  }
}

variable "resource_group_name" {
  description = "Name of the Resource Group in which to create networking resources."
  type        = string

  validation {
    condition     = length(trimspace(var.resource_group_name)) > 0
    error_message = "resource_group_name must not be empty."
  }
}

variable "location" {
  description = "Azure region for the Virtual Network and NSGs."
  type        = string

  validation {
    condition     = length(trimspace(var.location)) > 0
    error_message = "location must not be empty."
  }
}

variable "address_space" {
  description = "List of CIDR address spaces for the Virtual Network."
  type        = list(string)

  validation {
    condition     = length(var.address_space) > 0 && alltrue([for cidr in var.address_space : can(cidrhost(cidr, 0))])
    error_message = "address_space must contain at least one valid CIDR block."
  }
}

variable "dns_servers" {
  description = "Optional custom DNS server IP addresses for the Virtual Network."
  type        = list(string)
  default     = []
}

variable "subnets" {
  description = "Map of subnets to create with optional service endpoints, private endpoint policies, NSG creation, and security rules."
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

  validation {
    condition = length(var.subnets) > 0 && alltrue([
      for _, s in var.subnets : length(s.address_prefixes) > 0 && alltrue([for cidr in s.address_prefixes : can(cidrhost(cidr, 0))])
    ])
    error_message = "At least one subnet is required and every subnet must have valid CIDR address_prefixes."
  }

  validation {
    condition = alltrue([
      for _, s in var.subnets : contains(["Disabled", "Enabled", "NetworkSecurityGroupEnabled", "RouteTableEnabled"], s.private_endpoint_network_policies)
    ])
    error_message = "private_endpoint_network_policies must be one of Disabled, Enabled, NetworkSecurityGroupEnabled, or RouteTableEnabled."
  }

  validation {
    condition = alltrue(flatten([
      for _, s in var.subnets : [
        for _, r in s.nsg_rules : (
          r.priority >= 100 && r.priority <= 4096 &&
          contains(["Inbound", "Outbound"], r.direction) &&
          contains(["Allow", "Deny"], r.access) &&
          contains(["Tcp", "Udp", "Icmp", "Esp", "Ah", "*"], r.protocol)
        )
      ]
    ]))
    error_message = "Each NSG rule must have priority 100-4096, direction Inbound/Outbound, access Allow/Deny, and a valid protocol."
  }
}

variable "tags" {
  description = "Map of governance tags applied to networking resources."
  type        = map(string)
  default     = {}

  validation {
    condition     = contains(keys(var.tags), "Environment") && contains(keys(var.tags), "ManagedBy")
    error_message = "Governance tags must include at least 'Environment' and 'ManagedBy'."
  }
}
