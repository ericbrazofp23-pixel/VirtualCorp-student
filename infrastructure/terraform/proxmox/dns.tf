resource "proxmox_virtual_environment_container" "dns01" {
  description   = "Servidor DNS BIND9 - VirtualCorp 05"
  node_name     = var.proxmox_node
  vm_id         = 202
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
    name        = "eth0"
    bridge      = "vmbr0"
    mac_address = "02:00:00:00:00:89"
  }

  initialization {
    hostname = "dns01"

    ip_config {
      ipv4 {
        address = "dhcp"
      }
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
