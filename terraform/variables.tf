variable "location" {
  type        = string
  description = "Azure region for all resources."
  default     = "eastus"
}

variable "resource_group_name" {
  type        = string
  description = "Resource group name (fixed per assessment)."
  default     = "elekta-devops-test"
}

variable "environment" {
  type        = string
  description = "Logical environment tag (dev/staging/prod)."
  default     = "dev"
}

variable "vnet_address_space" {
  type        = list(string)
  description = "Address space for the virtual network."
  default     = ["10.50.0.0/16"]
}

variable "subnet_address_prefixes" {
  type        = list(string)
  description = "Subnet for VMs (must fit inside vnet_address_space)."
  default     = ["10.50.10.0/24"]
}

variable "vm_admin_username" {
  type        = string
  description = "Local administrator username for Windows VMs."
  default     = "Elekta"
}

variable "vm_admin_password" {
  type        = string
  description = "Local administrator password (use TF_VAR_vm_admin_password or GitHub secret in CI; do not commit)."
  sensitive   = true
}

variable "vm_size" {
  type        = string
  description = "SKU for Windows VMs."
  default     = "Standard_B2s"
}

variable "allowed_rdp_source_addresses" {
  type        = string
  description = "CIDR or Azure Service Tag source for inbound RDP from the Internet. Use your office/home IP for better security."
  default     = "*"
}
