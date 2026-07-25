terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.66"
    }
  }
  required_version = ">= 1.5.0"
}

provider "proxmox" {
  endpoint  = var.proxmox_endpoint   # ex: https://192.168.1.X:8006/
  api_token = var.proxmox_api_token  # format: root@pam!terraform=xxxxxxxx-xxxx-...

  insecure = true
}

resource "proxmox_virtual_environment_vm" "monitoring_vm" {
  name      = "monitoring-vm"
  node_name = var.proxmox_node

  clone {
    vm_id = var.template_vm_id
    full  = true # clone complet (pas un lien vers le template)
  }

  cpu {
    cores = var.instance_cores
  }

  memory {
    dedicated = var.instance_memory_mb
  }

  disk {
    datastore_id = var.proxmox_storage
    interface    = "scsi0"
    size         = var.instance_disk_gb
  }

  network_device {
    bridge = "vmbr0"
  }

  initialization {
    ip_config {
      ipv4 {
        address = "dhcp" # ou une IP fixe si tu préfères, ex: "192.168.1.50/24"
      }
    }

    user_account {
      username = var.vm_username
      keys     = [trimspace(file(var.ssh_public_key_path))]
    }
  }

  operating_system {
    type = "l26" # Linux kernel 2.6+ (valable pour Debian 12)
  }
}
