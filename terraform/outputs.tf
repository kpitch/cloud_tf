output "virtual_machine_names" {
  description = "Names of the Windows Server VMs."
  value       = [for name in local.vm_names : azurerm_windows_virtual_machine.vm[name].name]
}

output "virtual_machine_public_ips" {
  description = "Public IP addresses for external RDP."
  value       = { for name in local.vm_names : name => azurerm_public_ip.vm[name].ip_address }
}

output "virtual_machine_private_ips" {
  description = "Private IP addresses on the VM subnet."
  value       = { for name in local.vm_names : name => azurerm_network_interface.vm[name].private_ip_address }
}

output "resource_group_name" {
  description = "Resource group containing all assessment resources."
  value       = azurerm_resource_group.main.name
}
