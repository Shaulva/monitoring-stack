output "vm_name" {
  description = "Nom de la VM créée"
  value       = proxmox_virtual_environment_vm.monitoring_vm.name
}

output "vm_id" {
  description = "ID Proxmox de la VM créée"
  value       = proxmox_virtual_environment_vm.monitoring_vm.vm_id
}
