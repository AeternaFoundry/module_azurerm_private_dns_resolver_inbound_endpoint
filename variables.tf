variable "private_dns_resolver_inbound_endpoints" {
  description = <<EOT
Map of private_dns_resolver_inbound_endpoints, attributes below
Required:
    - location
    - name
    - private_dns_resolver_id
    - ip_configurations (block):
        - private_ip_address (optional)
        - private_ip_allocation_method (optional)
        - subnet_id (required)
Optional:
    - tags
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                = string
    name                    = string
    private_dns_resolver_id = string
    tags                    = optional(map(string))
    ip_configurations = object({
      private_ip_address           = optional(string)
      private_ip_allocation_method = optional(string)
      subnet_id                    = string
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.private_dns_resolver_inbound_endpoints : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.private_dns_resolver_inbound_endpoints : (
        can(regex("^(/[^/]+/[^/]+)+$", v.private_dns_resolver_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.private_dns_resolver_inbound_endpoints : (
        can(regex("^(/[^/]+/[^/]+)+$", v.ip_configurations.subnet_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.private_dns_resolver_inbound_endpoints : (
        v.ip_configurations.private_ip_allocation_method == null || (contains(["Dynamic", "Static"], v.ip_configurations.private_ip_allocation_method))
      )
    ])
    error_message = "must be one of: \"Dynamic\", \"Static\""
  }
  validation {
    condition = alltrue([
      for k, v in var.private_dns_resolver_inbound_endpoints : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.private_dns_resolver_inbound_endpoints : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

