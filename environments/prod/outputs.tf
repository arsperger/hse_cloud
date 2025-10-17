output "instance_id" {
  description = "ID of the created instance"
  value       = module.nginx_vm.instance_id
}

output "instance_name" {
  description = "Name of the instance"
  value       = module.nginx_vm.instance_name
}

output "nat_ip" {
  description = "Public NAT IP assigned to the instance"
  value       = module.nginx_vm.nat_ip
}

output "internal_ip" {
  description = "Internal IP address"
  value       = module.nginx_vm.internal_ip
}

output "nginx_url" {
  description = "URL to access the nginx server"
  value       = "http://${module.nginx_vm.nat_ip}"
}