# Managed GitLab Module
# Yandex Managed Service for GitLab

terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
    }
  }
}

resource "yandex_gitlab_instance" "this" {
  name        = var.gitlab_name
  description = var.gitlab_description

  # Required fields
  domain                    = var.domain
  resource_preset_id        = var.resource_preset_id
  approval_rules_id         = var.approval_rules_id
  backup_retain_period_days = var.backup_retain_period_days

  # Instance configuration
  disk_size           = var.disk_size
  deletion_protection = var.deletion_protection

  # Network configuration
  subnet_id = var.subnet_id

  # Admin configuration
  admin_login = var.admin_login
  admin_email = var.admin_email

  # Labels
  labels = var.labels
}
