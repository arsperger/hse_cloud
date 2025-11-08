output "instance_id" {
  description = "ID of the created instance"
  value       = module.app_vm.instance_id
}

output "instance_name" {
  description = "Name of the instance"
  value       = module.app_vm.instance_name
}

output "public_ip" {
  description = "Public IP assigned to the instance"
  value       = module.app_vm.nat_ip
}

output "internal_ip" {
  description = "Internal IP address"
  value       = module.app_vm.internal_ip
}

output "app_url" {
  description = "URL to access the application"
  value       = "http://${module.app_vm.nat_ip}"
}

output "api_url" {
  description = "URL to access the FastAPI endpoint"
  value       = "http://${module.app_vm.nat_ip}:8000"
}

output "health_check_url" {
  description = "Health check endpoint"
  value       = "http://${module.app_vm.nat_ip}:8000/health"
}

output "database_host" {
  description = "PostgreSQL database host"
  value       = module.postgresql.cluster_host_fqdn
  sensitive   = true
}

output "database_name" {
  description = "PostgreSQL database name"
  value       = module.postgresql.database_name
}

output "bucket_name" {
  description = "S3 bucket name"
  value       = module.storage.bucket_name
}

output "service_account_id" {
  description = "Service account ID"
  value       = module.service_account.service_account_id
}
