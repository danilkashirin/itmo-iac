data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2404-lts"
}

# Keep the existing VM when splitting it out of the original for_each.
moved {
  from = yandex_compute_instance.node["control-plane"]
  to   = yandex_compute_instance.control_plane
}

resource "yandex_compute_instance" "control_plane" {
  name                      = "control-plane"
  hostname                  = "control-plane"
  zone                      = yandex_vpc_subnet.main.zone
  platform_id               = "standard-v3"
  allow_stopping_for_update = true

  resources {
    cores         = var.control_plane.cores
    memory        = var.control_plane.memory
    core_fraction = var.control_plane.core_fraction
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      type     = "network-hdd"
      size     = var.control_plane.disk_size
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.main.id
    ip_address         = var.control_plane.internal_ip
    nat                = true
    nat_ip_address     = yandex_vpc_address.control_plane.external_ipv4_address[0].address
    security_group_ids = [yandex_vpc_security_group.cluster.id]
  }

  metadata = {
    ssh-keys = "ubuntu:${trimspace(file(pathexpand(var.ssh_public_key_path)))}"
  }

  labels = {
    project = "itmo-iac"
    role    = "control-plane"
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [boot_disk[0].initialize_params[0].image_id]
  }
}
