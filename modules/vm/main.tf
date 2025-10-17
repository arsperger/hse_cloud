terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.158"
    }
  }
}

data "yandex_compute_image" "os" {
  family = var.image_family
}

resource "yandex_compute_instance" "vm" {
  name = var.instance_name
  zone = var.zone

  allow_stopping_for_update = true

  resources {
    cores  = var.cores
    memory = var.memory
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.os.id
      size     = var.boot_disk_size
    }
  }

  network_interface {
    subnet_id          = var.subnet_id
    nat                = var.enable_nat
    security_group_ids = var.security_group_ids
    ip_address         = var.fixed_ip != "" ? var.fixed_ip : null
  }

  metadata = {
    ssh-keys  = var.ssh_keys
    user-data = var.user_data
  }
}