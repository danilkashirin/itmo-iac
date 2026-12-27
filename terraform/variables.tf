variable "zone" {
  description = "Control plane availability zone"
  type        = string
  default     = "ru-central1-a"
}

variable "subnet_cidr" {
  description = "Control plane subnet CIDR"
  type        = string
  default     = "10.10.0.0/24"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/itmo_iac.pub"
}

variable "admin_ip" {
  description = "Administrator public IPv4 address"
  type        = string
}

variable "control_plane" {
  type = object({
    cores         = number
    memory        = number
    core_fraction = number
    disk_size     = number
    internal_ip   = string
  })

  default = {
    cores         = 2
    memory        = 4
    core_fraction = 20
    disk_size     = 20
    internal_ip   = "10.10.0.10"
  }
}
