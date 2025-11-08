terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.158"
    }
  }
}

resource "yandex_mdb_postgresql_cluster" "db_cluster" {
  name        = var.cluster_name
  environment = var.environment
  network_id  = var.network_id
  folder_id   = var.folder_id

  config {
    version = var.postgresql_version
    resources {
      resource_preset_id = var.resource_preset_id
      disk_type_id       = var.disk_type_id
      disk_size          = var.disk_size
    }
  }

  host {
    zone      = var.zone
    subnet_id = var.subnet_id
  }
}

resource "yandex_mdb_postgresql_database" "db" {
  cluster_id = yandex_mdb_postgresql_cluster.db_cluster.id
  name       = var.database_name
  owner      = yandex_mdb_postgresql_user.db_user.name
}

resource "yandex_mdb_postgresql_user" "db_user" {
  cluster_id = yandex_mdb_postgresql_cluster.db_cluster.id
  name       = var.db_user_name
  password   = var.db_user_password
}
