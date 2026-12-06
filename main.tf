# ==============================================================================
# 1. Resource Groups (for_each)
# ==============================================================================
module "resource_groups" {
  source   = "./modules/resource_group"
  for_each = var.resource_groups

  resource_group_name = each.key
  location            = coalesce(each.value.location, var.location)
  tags                = merge(var.tags, each.value.tags)
}

# ==============================================================================
# 2. Virtual Networks (Hub & Spoke via for_each)
# ==============================================================================
module "virtual_networks" {
  source   = "./modules/network"
  for_each = var.virtual_networks

  vnet_name           = each.key
  location            = coalesce(each.value.location, module.resource_groups[each.value.resource_group_key].location)
  resource_group_name = module.resource_groups[each.value.resource_group_key].name
  address_space       = each.value.address_space
  subnets             = each.value.subnets
  tags                = merge(var.tags, each.value.tags)
}

# ==============================================================================
# 3. Virtual Network Peerings (for_each)
# ==============================================================================
module "vnet_peerings" {
  source   = "./modules/vnet_peering"
  for_each = var.vnet_peerings

  source_vnet_name           = module.virtual_networks[each.value.source_vnet_key].vnet_name
  source_resource_group_name = module.virtual_networks[each.value.source_vnet_key].resource_group_name
  source_vnet_id             = module.virtual_networks[each.value.source_vnet_key].vnet_id

  target_vnet_name           = module.virtual_networks[each.value.target_vnet_key].vnet_name
  target_resource_group_name = module.virtual_networks[each.value.target_vnet_key].resource_group_name
  target_vnet_id             = module.virtual_networks[each.value.target_vnet_key].vnet_id

  allow_virtual_network_access = each.value.allow_virtual_network_access
  allow_forwarded_traffic      = each.value.allow_forwarded_traffic
}

# ==============================================================================
# 4. Storage Accounts (for_each)
# ==============================================================================
module "storage_accounts" {
  source   = "./modules/storage"
  for_each = var.storage_accounts

  storage_account_prefix        = each.value.storage_account_prefix
  resource_group_name           = module.resource_groups[each.value.resource_group_key].name
  location                      = module.resource_groups[each.value.resource_group_key].location
  container_name                = each.value.container_name
  public_network_access_enabled = each.value.public_network_access_enabled
  tags                          = merge(var.tags, each.value.tags)
}

# ==============================================================================
# 5. Private Endpoints & Private DNS Zones (for_each)
# ==============================================================================
module "private_endpoints" {
  source   = "./modules/private_endpoint"
  for_each = var.private_endpoints

  private_endpoint_name = each.key
  resource_group_name   = module.resource_groups[each.value.resource_group_key].name
  location              = module.resource_groups[each.value.resource_group_key].location
  subnet_id             = module.virtual_networks[each.value.vnet_key].subnet_ids[each.value.subnet_name]
  target_resource_id    = module.storage_accounts[each.value.storage_key].storage_account_id
  subresource_names     = each.value.subresource_names
  private_dns_zone_name = each.value.private_dns_zone_name

  linked_vnet_ids = {
    for vk in each.value.linked_vnet_keys : vk => module.virtual_networks[vk].vnet_id
  }

  tags       = merge(var.tags, each.value.tags)
  depends_on = [module.vnet_peerings]
}

# ==============================================================================
# 6. Compute VMs (for_each, verified cross-region Ubuntu 22.04 LTS + D2s_v5)
# ==============================================================================
module "compute_vms" {
  source   = "./modules/compute_vm"
  for_each = var.virtual_machines

  vm_name                   = each.key
  resource_group_name       = module.resource_groups[each.value.resource_group_key].name
  location                  = module.resource_groups[each.value.resource_group_key].location
  subnet_id                 = module.virtual_networks[each.value.vnet_key].subnet_ids[each.value.subnet_name]
  vm_size                   = each.value.vm_size
  admin_username            = each.value.admin_username
  enable_public_ip          = each.value.enable_public_ip
  ssh_source_address_prefix = each.value.ssh_source_address_prefix
  tags                      = merge(var.tags, each.value.tags)
}
