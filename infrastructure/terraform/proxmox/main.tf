terraform {
  required_version = ">= 1.6.0"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.112.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  api_token = var.proxmox_api_token
  insecure  = true
}

resource "proxmox_virtual_environment_container" "dhcp01" {
  description   = "Servidor Kea DHCP - VirtualCorp 05"
  node_name     = var.proxmox_node
  vm_id         = var.dhcp_vm_id
  unprivileged  = true
  started       = true
  start_on_boot = true

  cpu {
    cores = 1
  }

  memory {
    dedicated = 512
  }

  disk {
    datastore_id = "local-lvm"
    size         = 6
  }

  operating_system {
    template_file_id = "local:vztmpl/debian-13-standard_13.1-2_amd64.tar.zst"
    type             = "debian"
  }

  network_interface {
    name   = "eth0"
    bridge = "vmbr0"
  }

  initialization {
    hostname = "dhcp01"

    ip_config {
      ipv4 {
        address = var.dhcp_ip
        gateway = var.dhcp_gateway
      }
    }

    dns {
      servers = ["8.8.8.8"]
    }

    user_account {
      keys = [
        trimspace(file("${path.module}/../../../configs/ssh/vcorp_sysadmin.pub")),
        trimspace(file("${path.module}/../../../configs/ssh/vcorp_auditor.pub"))
      ]
    }
  }

  features {
    nesting = true
  }
}
