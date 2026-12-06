location = "centralindia"

resource_groups = {
  "rg-hubspoke-storage-pe" = {
    location = "centralindia"
  }
}

virtual_networks = {
  "vnet-spoke-10-143" = {
    resource_group_key = "rg-hubspoke-storage-pe"
    address_space      = ["10.143.0.0/16"]
    subnets = {
      "snet-vm" = {
        address_prefixes                  = ["10.143.0.0/24"]
        private_endpoint_network_policies = "Enabled"
      }
    }
  }
  "vnet-hub-10-124" = {
    resource_group_key = "rg-hubspoke-storage-pe"
    address_space      = ["10.124.0.0/16"]
    subnets = {
      "snet-pe" = {
        address_prefixes                  = ["10.124.2.0/24"]
        private_endpoint_network_policies = "Enabled"
      }
    }
  }
}

vnet_peerings = {
  "spoke-to-hub" = {
    source_vnet_key = "vnet-spoke-10-143"
    target_vnet_key = "vnet-hub-10-124"
  }
}

storage_accounts = {
  "storage-primary" = {
    resource_group_key            = "rg-hubspoke-storage-pe"
    storage_account_prefix        = "distorage"
    container_name                = "blob-container"
    public_network_access_enabled = false
  }
}

private_endpoints = {
  "pe-distorage-blob" = {
    resource_group_key    = "rg-hubspoke-storage-pe"
    vnet_key              = "vnet-hub-10-124"
    subnet_name           = "snet-pe"
    storage_key           = "storage-primary"
    subresource_names     = ["blob"]
    private_dns_zone_name = "privatelink.blob.core.windows.net"
    linked_vnet_keys      = ["vnet-spoke-10-143", "vnet-hub-10-124"]
  }
}

virtual_machines = {
  "vm-test-client" = {
    resource_group_key        = "rg-hubspoke-storage-pe"
    vnet_key                  = "vnet-spoke-10-143"
    subnet_name               = "snet-vm"
    vm_size                   = "Standard_D2s_v5"
    admin_username            = "azureuser"
    enable_public_ip          = true
    ssh_source_address_prefix = "*"
  }
}

tags = {
  Environment = "PoC"
  Architect   = "DevOps-Team"
  ManagedBy   = "Terraform"
}
