output "service_account_id" {
  description = "ID of the service account"
  value       = yandex_iam_service_account.sa.id
}

output "service_account_name" {
  description = "Name of the service account"
  value       = yandex_iam_service_account.sa.name
}

output "access_key_id" {
  description = "Access key ID for S3"
  value       = yandex_iam_service_account_static_access_key.sa_static_key.access_key
  sensitive   = true
}

output "secret_access_key" {
  description = "Secret access key for S3"
  value       = yandex_iam_service_account_static_access_key.sa_static_key.secret_key
  sensitive   = true
}
