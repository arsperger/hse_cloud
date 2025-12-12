# GitLab Module Outputs

output "gitlab_id" {
  description = "GitLab instance ID"
  value       = yandex_gitlab_instance.this.id
}

output "gitlab_name" {
  description = "GitLab instance name"
  value       = yandex_gitlab_instance.this.name
}

output "gitlab_url" {
  description = "GitLab web URL"
  value       = "https://${yandex_gitlab_instance.this.domain}"
}

output "gitlab_domain" {
  description = "GitLab domain"
  value       = yandex_gitlab_instance.this.domain
}

output "gitlab_status" {
  description = "GitLab instance status"
  value       = yandex_gitlab_instance.this.status
}

output "admin_login" {
  description = "GitLab admin login"
  value       = var.admin_login
}
