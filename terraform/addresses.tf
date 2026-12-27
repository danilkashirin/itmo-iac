resource "yandex_vpc_address" "control_plane" {
  external_ipv4_address {
    zone_id = var.zone
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "yandex_vpc_address" "worker_test" {
  external_ipv4_address {
    zone_id = yandex_vpc_subnet.worker_test.zone
  }

  lifecycle {
    prevent_destroy = true
  }
}
