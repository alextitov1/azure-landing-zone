terraform {
  required_version = "~> 1.16"

  # Remote runs: HCP Terraform workspace 4esnok_vs_azure_ls260_r2 (HCP/config.yaml).
  cloud {
    organization = "4esnok"
    workspaces {
      project = "4esnok_vs_r2"
      name    = "4esnok_vs_azure_ls260_r2"
    }
  }

  required_providers {
    azapi = {
      source  = "Azure/azapi"
      version = "~> 2.13"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.81"
    }
    tfe = {
      source  = "hashicorp/tfe"
      version = "~> 0.82"
    }
  }
}

# Signs in with dynamic credentials natively. No provider registrations: the pipeline has rights on its resource group only.
provider "azurerm" {
  features {}
  subscription_id                 = local.config.subscription_id
  resource_provider_registrations = "none"
}

# The virtual-machine module requires azapi. Remote runs use HCP Terraform dynamic credentials; local runs use az login.
provider "azapi" {
  subscription_id      = local.config.subscription_id
  use_cli              = var.tfc_azure_dynamic_credentials == null
  use_oidc             = var.tfc_azure_dynamic_credentials != null
  client_id_file_path  = try(var.tfc_azure_dynamic_credentials.default.client_id_file_path, null)
  oidc_token_file_path = try(var.tfc_azure_dynamic_credentials.default.oidc_token_file_path, null)
}

# Remote runs use their HCP token to read the connectivity outputs shared with this workspace.
provider "tfe" {}
