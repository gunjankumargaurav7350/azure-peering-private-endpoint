variable "location" {
  type        = string
  description = "Default Azure region for all resources"
  default     = "centralindia"
}

variable "resource_groups" {
  type = map(object({
    location = optional(string)
    tags     = optional(map(string), {})
  }))
  description = "Map of Azure Resource Groups to create."
  default = {
    "rg-peering-private-endpoint" = {
      location = "centralindia"
    }
  }
}

variable "virtual_networks" {
  type = map(object({
    resource_group_key = string
    location           = optional(string)
    address_space      = list(string)
    subnets = map(object({
      address_prefixes                  = list(string)
      private_endpoint_network_policies = optional(string, "Enabled")
    }))
    tags = optional(map(string), {})
  }))
  description = "Map of Virtual Networks and their subnets."
  default = {
    "vnet-spoke-workload" = {
      resource_group_key = "rg-peering-private-endpoint"
      address_space      = ["10.143.0.0/16"]
      subnets = {
        "snet-vm" = {
          address_prefixes                  = ["10.143.0.0/24"]
          private_endpoint_network_policies = "Enabled"
        }
      }
    }
    "vnet-hub-core" = {
      resource_group_key = "rg-peering-private-endpoint"
      address_space      = ["10.124.0.0/16"]
      subnets = {
        "snet-pe" = {
          address_prefixes                  = ["10.124.2.0/24"]
          private_endpoint_network_policies = "Enabled"
        }
      }
    }
  }
}

variable "vnet_peerings" {
  type = map(object({
    source_vnet_key              = string
    target_vnet_key              = string
    allow_virtual_network_access = optional(bool, true)
    allow_forwarded_traffic      = optional(bool, true)
  }))
  description = "Map of VNet peering pairs between Hub and Spoke VNets."
  default = {
    "spoke-to-hub" = {
      source_vnet_key = "vnet-spoke-workload"
      target_vnet_key = "vnet-hub-core"
    }
  }
}

variable "storage_accounts" {
  type = map(object({
    resource_group_key            = string
    storage_account_prefix        = string
    container_name                = string
    public_network_access_enabled = optional(bool, false)
    tags                          = optional(map(string), {})
  }))
  description = "Map of Storage Accounts to expose via Private Link."
  default = {
    "storage-primary" = {
      resource_group_key            = "rg-peering-private-endpoint"
      storage_account_prefix        = "distorage"
      container_name                = "blob-container"
      public_network_access_enabled = false
    }
  }
}

variable "private_endpoints" {
  type = map(object({
    resource_group_key    = string
    vnet_key              = string
    subnet_name           = string
    storage_key           = string
    subresource_names     = optional(list(string), ["blob"])
    private_dns_zone_name = optional(string, "privatelink.blob.core.windows.net")
    linked_vnet_keys      = list(string)
    tags                  = optional(map(string), {})
  }))
  description = "Map of Private Endpoints and linked Private DNS Zones."
  default = {
    "pe-storage-blob" = {
      resource_group_key    = "rg-peering-private-endpoint"
      vnet_key              = "vnet-hub-core"
      subnet_name           = "snet-pe"
      storage_key           = "storage-primary"
      subresource_names     = ["blob"]
      private_dns_zone_name = "privatelink.blob.core.windows.net"
      linked_vnet_keys      = ["vnet-spoke-workload", "vnet-hub-core"]
    }
  }
}

variable "virtual_machines" {
  type = map(object({
    resource_group_key        = string
    vnet_key                  = string
    subnet_name               = string
    vm_size                   = optional(string, "Standard_D2s_v5")
    admin_username            = optional(string, "azureuser")
    enable_public_ip          = optional(bool, true)
    ssh_source_address_prefix = optional(string, "*")
    tags                      = optional(map(string), {})
  }))
  description = "Map of Linux test VMs deployed inside spoke subnets."
  default = {
    "vm-client-01" = {
      resource_group_key = "rg-peering-private-endpoint"
      vnet_key           = "vnet-spoke-workload"
      subnet_name        = "snet-vm"
      vm_size            = "Standard_D2s_v5"
      admin_username     = "azureuser"
      enable_public_ip   = true
    }
  }
}

variable "tags" {
  type        = map(string)
  description = "Default governance tags applied across all resources."
  default = {
    Environment = "PoC"
    Project     = "PrivateEndpoint-Peering-Demo"
    ManagedBy   = "Terraform"
  }
}
