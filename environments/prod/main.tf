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

# Service Account for S3 access
module "service_account" {
  source = "../../modules/service_account"

  service_account_name        = var.service_account_name
  service_account_description = "Service account for application S3 access"
  folder_id                   = var.folder_id
  roles                       = ["storage.admin"]
}

# Object Storage bucket
module "storage" {
  source = "../../modules/storage"

  access_key  = module.service_account.access_key_id
  secret_key  = module.service_account.secret_access_key
  bucket_name = var.bucket_name
  acl         = "private"
}

# PostgreSQL Database
module "postgresql" {
  source = "../../modules/postgresql"

  cluster_name         = var.db_cluster_name
  environment          = "PRODUCTION"
  network_id           = data.yandex_vpc_network.default.id
  folder_id            = var.folder_id
  postgresql_version   = var.postgresql_version
  resource_preset_id   = var.db_resource_preset_id
  disk_type_id         = var.db_disk_type_id
  disk_size            = var.db_disk_size
  zone                 = var.zone
  subnet_id            = yandex_vpc_subnet.app_subnet.id
  database_name        = var.database_name
  db_user_name         = var.db_user_name
  db_user_password     = var.db_user_password
}

data "yandex_vpc_network" "default" {
  name = "default"
}

# Application subnet
resource "yandex_vpc_subnet" "app_subnet" {
  name           = var.app_subnet_name
  zone           = var.zone
  network_id     = data.yandex_vpc_network.default.id
  v4_cidr_blocks = [var.app_subnet_cidr]
}

# Security group for application VM
resource "yandex_vpc_security_group" "app_sg" {
  name       = "${var.app_subnet_name}-sg"
  network_id = data.yandex_vpc_network.default.id

  ingress {
    description    = "Allow HTTP"
    protocol       = "TCP"
    port           = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description    = "Allow FastAPI port"
    protocol       = "TCP"
    port           = 8000
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description    = "SSH from admin"
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = var.admin_cidrs
  }

  egress {
    description    = "Allow all egress"
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

locals {
  fastapi_cloud_init = <<-EOF
#cloud-config
package_update: true
packages:
  - python3
  - python3-pip
  - git
  - nginx

users:
  - name: ${var.custom_username}
    groups: sudo
    shell: /bin/bash
    sudo: ['ALL=(ALL) NOPASSWD:ALL']
    ssh_authorized_keys:
      - ${var.ssh_keys}

write_files:
  - path: /home/${var.custom_username}/app/main.py
    permissions: "0644"
    content: |
      ${indent(6, file("${path.module}/../../app/main.py"))}
  
  - path: /home/${var.custom_username}/app/requirements.txt
    permissions: "0644"
    content: |
      ${indent(6, file("${path.module}/../../app/requirements.txt"))}
  
  - path: /home/${var.custom_username}/app/.env
    permissions: "0600"
    owner: ${var.custom_username}:${var.custom_username}
    content: |
      DB_HOST=${module.postgresql.cluster_host_fqdn}
      DB_PORT=6432
      DB_NAME=${var.database_name}
      DB_USER=${var.db_user_name}
      DB_PASSWORD=${var.db_user_password}
      S3_ENDPOINT=https://storage.yandexcloud.net
      S3_ACCESS_KEY=${module.service_account.access_key_id}
      S3_SECRET_KEY=${module.service_account.secret_access_key}
      S3_BUCKET=${var.bucket_name}
  
  - path: /etc/systemd/system/fastapi.service
    permissions: "0644"
    content: |
      [Unit]
      Description=FastAPI Application
      After=network.target

      [Service]
      Type=simple
      User=${var.custom_username}
      WorkingDirectory=/home/${var.custom_username}/app
      EnvironmentFile=/home/${var.custom_username}/app/.env
      ExecStart=/usr/local/bin/uvicorn main:app --host 0.0.0.0 --port 8000
      Restart=always
      RestartSec=10

      [Install]
      WantedBy=multi-user.target
  
  - path: /etc/nginx/sites-available/fastapi
    permissions: "0644"
    content: |
      server {
          listen 80;
          server_name _;

          location / {
              proxy_pass http://127.0.0.1:8000;
              proxy_set_header Host $host;
              proxy_set_header X-Real-IP $remote_addr;
              proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
          }
      }

runcmd:
  - echo "Starting application setup at $(date)" > /var/log/app-setup.log
  - chown -R ${var.custom_username}:${var.custom_username} /home/${var.custom_username}/app
  - cd /home/${var.custom_username}/app
  - pip3 install -r requirements.txt
  - systemctl enable fastapi
  - systemctl start fastapi
  - rm /etc/nginx/sites-enabled/default || true
  - ln -s /etc/nginx/sites-available/fastapi /etc/nginx/sites-enabled/
  - systemctl restart nginx
  - echo "Application setup completed at $(date)" >> /var/log/app-setup.log
EOF
}

# Application VM
module "app_vm" {
  source = "../../modules/vm"

  providers = { yandex = yandex }

  zone           = var.zone
  image_family   = var.image_family
  instance_name  = var.instance_name
  cores          = var.cores
  memory         = var.memory
  boot_disk_size = var.boot_disk_size

  subnet_id          = yandex_vpc_subnet.app_subnet.id
  security_group_ids = [yandex_vpc_security_group.app_sg.id]
  enable_nat         = true

  ssh_keys      = ""
  user_data     = local.fastapi_cloud_init
  instance_tags = var.instance_tags
}
