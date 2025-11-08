output "bucket_name" {
  description = "Name of the created bucket"
  value       = yandex_storage_bucket.bucket.bucket
}

output "bucket_domain_name" {
  description = "Bucket domain name"
  value       = yandex_storage_bucket.bucket.bucket_domain_name
}
