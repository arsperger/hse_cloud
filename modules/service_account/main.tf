terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.158"
    }
  }
}

resource "yandex_iam_service_account" "sa" {
  name        = var.service_account_name
  description = var.service_account_description
  folder_id   = var.folder_id
}

resource "yandex_resourcemanager_folder_iam_member" "sa_roles" {
  for_each = toset(var.roles)

  folder_id = var.folder_id
  role      = each.value
  member    = "serviceAccount:${yandex_iam_service_account.sa.id}"
}

resource "yandex_iam_service_account_static_access_key" "sa_static_key" {
  service_account_id = yandex_iam_service_account.sa.id
  description        = "Static access key for Object Storage"
}
