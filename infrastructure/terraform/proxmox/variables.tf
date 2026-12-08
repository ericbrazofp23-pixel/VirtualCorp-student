variable "proxmox_endpoint" {
  type    = string
  default = "https://10.5.0.133:8006/"
}

variable "proxmox_api_token" {
  type      = string
  sensitive = true
}

variable "proxmox_node" {
  type    = string
  default = "pve01"
}

variable "dhcp_vm_id" {
  type    = number
  default = 201
}

variable "dhcp_ip" {
  type    = string
  default = "10.5.0.136/26"
}

variable "dhcp_gateway" {
  type    = string
  default = "10.5.0.129"
}
