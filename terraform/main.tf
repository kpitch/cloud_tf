locals {
  vm_names = ["vm-test-1", "vm-test-2"]
  tags = {
    assessment  = "elekta-devops"
    environment = var.environment
    managed_by    = "terraform"
  }
}

resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location

  tags = local.tags
}
