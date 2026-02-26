terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.100.0, < 5.0.0"
    }
  }

  # Optional remote state backend (recommended for teams)
  backend "azurerm" {
    resource_group_name  = "REVA-RACE-PROJECT-ACCESS"
    storage_account_name = "devopsracerevaprodccloud"
    container_name       = "revaprotfstate"
    key                  = "devalzoon.tfstate"
    #use_azuread_auth     = true
  }
}

provider "azurerm" {
  features {}
  subscription_id = "3d88343d-13f8-4ac6-9b35-44e30ba1e895"
}
