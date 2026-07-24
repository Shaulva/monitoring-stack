output "instance_public_ip" {
  description = "Adresse IP publique de la VM de monitoring"
  value       = oci_core_instance.monitoring_vm.public_ip
}

output "instance_id" {
  description = "OCID de l'instance créée"
  value       = oci_core_instance.monitoring_vm.id
}
