locals {
  cluster_nodes = {
    control-plane = yandex_compute_instance.control_plane
    worker-test   = yandex_compute_instance.worker_test
  }
}

output "external_ips" {
  description = "Public IP addresses"
  value = {
    for name, vm in local.cluster_nodes :
    name => vm.network_interface[0].nat_ip_address
  }
}

output "internal_ips" {
  description = "Private IP addresses"
  value = {
    for name, vm in local.cluster_nodes :
    name => vm.network_interface[0].ip_address
  }
}
