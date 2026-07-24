variable "tenancy_ocid" {
  description = "OCID de ton tenancy Oracle Cloud (trouvable dans la console, en bas à gauche)"
  type        = string
}

variable "user_ocid" {
  description = "OCID de ton utilisateur OCI"
  type        = string
}

variable "fingerprint" {
  description = "Empreinte de la clé API générée dans la console OCI"
  type        = string
}

variable "private_key_path" {
  description = "Chemin local vers la clé privée API"
  type        = string
}

variable "region" {
  description = "Région Oracle Cloud"
  type        = string
}

variable "compartment_ocid" {
  description = "OCID du compartiment OCI où créer les ressources"
  type        = string
}

variable "availability_domain" {
  description = "Nom du domaine de disponibilité (ex: 'xxxx:EU-PARIS-1-AD-1'), visible dans la console"
  type        = string
}

variable "ssh_public_key_path" {
  description = "Chemin vers clé SSH"
  type        = string
  default     = "~/.ssh/oci_monitoring.pub"
}

variable "instance_ocpus" {
  description = "Nombre d'OCPU alloués à la VM (Free Tier : jusqu'à 4 au total)"
  type        = number
  default     = 2
}

variable "instance_memory_in_gbs" {
  description = "RAM allouée à la VM en Go (Free Tier : jusqu'à 24 au total)"
  type        = number
  default     = 12
}
