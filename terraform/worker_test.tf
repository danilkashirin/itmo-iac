resource "yandex_vpc_subnet" "worker_test" {
  name           = "itmo-test-subnet"
  zone           = "ru-central1-e"
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = ["10.10.2.0/24"]

  lifecycle {
    prevent_destroy = true
  }
}

resource "yandex_compute_instance" "worker_test" {
  name                      = "worker-test"
  zone                      = yandex_vpc_subnet.worker_test.zone
  platform_id               = "standard-v3"
  allow_stopping_for_update = true

  resources {
    cores         = 2
    memory        = 8
    core_fraction = 50
  }

  boot_disk {
    auto_delete = true

    initialize_params {
      image_id = "fd877ecp8lspqr9a5otj"
      type     = "network-hdd"
      size     = 20
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.worker_test.id
    ip_address         = "10.10.2.5"
    nat                = true
    nat_ip_address     = yandex_vpc_address.worker_test.external_ipv4_address[0].address
    security_group_ids = [yandex_vpc_security_group.cluster.id]
  }

  metadata = {
    ssh-keys = "ubuntu:${trimspace(file(pathexpand(var.ssh_public_key_path)))}"
  }

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      metadata["user-data"],
      metadata["private_ui_created_from"],
      boot_disk[0].initialize_params[0].image_id
    ]
  }
}
