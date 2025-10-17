output "network_id" {
  value       = data.yandex_vpc_network.default.id
  description = "VPC network id (default network)"
}

output "nat_subnet_id" {
  value       = yandex_vpc_subnet.nat.id
  description = "Subnet id for NAT/public"
}

output "private_subnet_id" {
  value       = yandex_vpc_subnet.private.id
  description = "Subnet id for private workloads"
}

output "nat_instance_id" {
  value       = yandex_compute_instance.nat.id
  description = "NAT instance id"
}

output "nat_instance_internal_ip" {
  value       = yandex_compute_instance.nat.network_interface[0].ip_address
  description = "Internal IP of NAT instance"
}

output "nat_instance_external_ip" {
  value       = yandex_compute_instance.nat.network_interface[0].nat_ip_address
  description = "External IP of NAT instance"
}

output "nat_sg_id" {
  value       = yandex_vpc_security_group.nat_sg.id
  description = "Security group for NAT instance"
}

output "private_sg_id" {
  value       = yandex_vpc_security_group.private_sg.id
  description = "Security group for private subnet VMs"
}