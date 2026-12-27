resource "yandex_vpc_network" "main" {
  name = "itmo-network"
}

resource "yandex_vpc_subnet" "main" {
  name           = "itmo-subnet"
  zone           = var.zone
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = [var.subnet_cidr]
}

resource "yandex_vpc_security_group" "cluster" {
  name       = "itmo-k8s-sg"
  network_id = yandex_vpc_network.main.id

  ingress {
    description    = "SSH from administrator"
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = ["${var.admin_ip}/32"]
  }

  ingress {
    description       = "Internal cluster communication"
    protocol          = "ANY"
    predefined_target = "self_security_group"
  }

  ingress {
    description    = "Application NodePort"
    protocol       = "TCP"
    port           = 30080
    v4_cidr_blocks = ["${var.admin_ip}/32"]
  }

  egress {
    description    = "Outbound internet access"
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}
