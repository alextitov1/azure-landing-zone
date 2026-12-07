# Workload ls260 (tier 2): two Ubuntu VMs in the hub shared subnet.
locals {
  config = yamldecode(file("${path.module}/../config/dev.yaml"))
}

# The hub subnet ID is owned and published by ESLZ/connectivity.
data "tfe_outputs" "connectivity" {
  organization = "4esnok"
  workspace    = "4esnok_vs_azure_networking_r1"
}

module "naming" {
  for_each = local.config.servers

  source  = "Azure/avm-utl-naming/azure"
  version = "0.2.0"

  suffix               = [local.config.workload, local.config.environment, local.config.region_code]
  instance             = each.value.instance
  instance_format      = "%02d"
  unique_length        = 0
  custom_override_file = "${path.module}/naming-overrides.json"
}

module "server" {
  for_each = local.config.servers

  source  = "Azure/avm-res-compute-virtualmachine/azurerm"
  version = "0.21.0"

  name                = module.naming[each.key].names.compute_virtual_machine.name
  computer_name       = each.value.computer_name
  resource_group_name = local.config.resource_group
  location            = local.config.location
  zone                = try(each.value.zone, null)
  tags                = local.config.tags
  enable_telemetry    = false

  os_type                = "Linux"
  sku_size               = each.value.vm_size
  source_image_reference = local.config.image
  patch_assessment_mode  = "AutomaticByPlatform"
  patch_mode             = "AutomaticByPlatform"
  os_disk = {
    name                 = module.naming[each.key].names.disk_managed_disk_o.name
    caching              = "ReadWrite"
    storage_account_type = each.value.os_disk.storage_account_type
    disk_size_gb         = each.value.os_disk.size_gb
  }

  secure_boot_enabled        = true
  vtpm_enabled               = true
  encryption_at_host_enabled = false

  account_credentials = {
    admin_credentials = {
      username                           = "azureadmin"
      generate_admin_password_or_ssh_key = true
    }
    password_authentication_disabled = true
  }

  managed_identities = { system_assigned = true }

  network_interfaces = {
    primary = {
      name = module.naming[each.key].names.network_interface.name
      ip_configurations = {
        primary = {
          name                          = "ipconfig1"
          private_ip_subnet_resource_id = data.tfe_outputs.connectivity.nonsensitive_values.subnets[local.config.subnet]
          create_public_ip_address      = true
          public_ip_address_name        = module.naming[each.key].names.public_ip_address.name
        }
      }
    }
  }

  extensions = {
    entra_ssh_login = {
      name                       = "AADSSHLoginForLinux"
      publisher                  = "Microsoft.Azure.ActiveDirectory"
      type                       = "AADSSHLoginForLinux"
      type_handler_version       = "1.0"
      auto_upgrade_minor_version = true
      deploy_sequence            = 1
    }
  }
}
