variable "proxmox_endpoint" {
  description = "URL de l'API Proxmox (ex: https://192.168.1.X:8006/)"
  type        = string
}

variable "proxmox_api_token" {
  description = "Token API au format 'user@realm!tokenid=secret'"
  type        = string
  sensitive   = true
}

variable "proxmox_node" {
  description = "Nom du node Proxmox (visible dans l'interface, souvent 'pve')"
  type        = string
}

variable "proxmox_storage" {
  description = "Nom du stockage utilisé pour les disques (ex: local-lvm)"
  type        = string
  default     = "local-lvm"
}

variable "template_vm_id" {
  description = "ID du template cloud-init créé précédemment"
  type        = number
  default     = 9000
}

variable "instance_cores" {
  description = "Nombre de vCPU alloués à la VM"
  type        = number
  default     = 2
}

variable "instance_memory_mb" {
  description = "RAM allouée à la VM, en Mo"
  type        = number
  default     = 4096
}

variable "instance_disk_gb" {
  description = "Taille du disque de la VM, en Go"
  type        = number
  default     = 20
}

variable "vm_username" {
  description = "Nom d'utilisateur créé sur la VM via cloud-init"
  type        = string
  default     = "julien"
}

variable "ssh_public_key_path" {
  description = "Chemin vers la clé SSH publique à injecter dans la VM"
  type        = string
  default     = "~/.ssh/proxmox_provisioning.pub"
}
