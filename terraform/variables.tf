variable "pve_endpoint" {
  type    = string
  default = "https://192.168.0.200:8006/"
}

variable "pve_api_token" {
  type      = string
  sensitive = true
}

variable "pve_node" {
  type    = string
  default = "pve"
}

variable "template_id" {
  type    = number
  default = 9000
}

variable "gateway" {
  type    = string
  default = "192.168.0.1"
}

variable "ssh_public_keys" {
  type = list(string)
}

variable "vms" {
  type = map(object({
    id     = number
    ip     = string
    cores  = number
    memory = number
    disk   = number
  }))
  default = {
    "k3s-master"   = { id = 201, ip = "192.168.0.201", cores = 2, memory = 4096, disk = 30 }
    "k3s-worker-1" = { id = 202, ip = "192.168.0.202", cores = 2, memory = 4096, disk = 30 }
    "k3s-worker-2" = { id = 203, ip = "192.168.0.203", cores = 2, memory = 4096, disk = 30 }
  }
}
