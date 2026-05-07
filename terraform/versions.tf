terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.114"
    }
  }

  # Values supplied via `terraform init -backend-config=...` (CI and local).
  backend "azurerm" {}
}
