output "resource_groups" {
  description = "Map of created Resource Groups."
  value       = { for k, v in module.resource_groups : k => v.name }
}

output "virtual_network_ids" {
  description = "Map of Virtual Network IDs."
  value       = { for k, v in module.virtual_networks : k => v.vnet_id }
}

output "storage_accounts" {
  description = "Map of created Storage Account names and blob hosts."
  value = {
    for k, v in module.storage_accounts : k => {
      name      = v.storage_account_name
      blob_fqdn = v.primary_blob_host
    }
  }
}

output "private_endpoints" {
  description = "Map of Private Endpoint IDs, private IPs, and DNS zones."
  value = {
    for k, v in module.private_endpoints : k => {
      id       = v.private_endpoint_id
      ip       = v.private_endpoint_ip
      dns_zone = v.private_dns_zone_name
    }
  }
}

output "virtual_machines" {
  description = "Map of provisioned test VMs and their IPs."
  value = {
    for k, v in module.compute_vms : k => {
      name        = v.vm_name
      private_ip  = v.private_ip_address
      public_ip   = v.public_ip_address
      ssh_command = v.ssh_command
    }
  }
}
