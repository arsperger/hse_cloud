terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.88"
    }
  }
  required_version = ">= 1.2.0"
}

provider "yandex" {
  token     = var.yc_token != "" ? var.yc_token : null
  cloud_id  = var.cloud_id
  folder_id = var.folder_id
  zone      = var.zone
}

locals {
  nginx_cloud_init = <<-EOF
#cloud-config
package_update: true
packages:
  - nginx

users:
  - name: ${var.custom_username}
    groups: sudo
    shell: /bin/bash
    sudo: ['ALL=(ALL) NOPASSWD:ALL']
    ssh_authorized_keys:
      - ${var.ssh_keys}

write_files:
  - path: /var/www/html/index.html
    permissions: "0644"
    content: |
      <!DOCTYPE html>
      <html>
      <head>
        <title>Welcome to NGINX on Yandex Cloud</title>
        <style>
          body { font-family: Arial, sans-serif; margin: 40px; }
          h1 { color: #333; }
        </style>
      </head>
      <body>
        <h1>NGINX is running in private subnet!</h1>
        <p>This server is running in a private subnet and is accessible through NAT instance port forwarding.</p>
        <p>Server time: <!-- #echo var="DATE_LOCAL" --></p>
      </body>
      </html>

runcmd:
  - echo "Starting nginx setup at $(date)" > /var/log/nginx-setup.log
  - systemctl enable nginx
  - systemctl start nginx
  - echo "Nginx setup completed at $(date)" >> /var/log/nginx-setup.log
EOF
}

module "network" {
  source = "../../modules/network"

  network_name = var.network_name

  nat_subnet_name = var.nat_subnet_name
  nat_subnet_zone = var.nat_subnet_zone
  nat_subnet_cidr = var.nat_subnet_cidr

  private_subnet_name = var.private_subnet_name
  private_subnet_zone = var.private_subnet_zone
  private_subnet_cidr = var.private_subnet_cidr

  nat_instance_name  = var.nat_instance_name
  nat_image_family   = var.nat_image_family
  nat_cores          = var.nat_cores
  nat_memory         = var.nat_memory
  nat_boot_disk_size = var.nat_boot_disk_size

  nat_admin_username   = var.custom_username
  nat_admin_public_key = var.ssh_keys

  admin_cidrs         = var.admin_cidrs
  nginx_vm_private_ip = var.nginx_vm_private_ip
}

module "nginx_vm" {
  source = "../../modules/vm"

  providers = { yandex = yandex }

  zone           = var.zone
  image_family   = var.image_family
  instance_name  = var.instance_name
  cores          = var.cores
  memory         = var.memory
  boot_disk_size = var.boot_disk_size

  subnet_id          = module.network.private_subnet_id
  security_group_ids = [module.network.private_sg_id]
  enable_nat         = false

  fixed_ip = var.nginx_vm_private_ip

  ssh_keys      = ""
  user_data     = local.nginx_cloud_init
  instance_tags = var.instance_tags
}
