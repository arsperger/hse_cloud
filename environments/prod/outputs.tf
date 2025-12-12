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

output "k8s_node_group_id" {
  description = "Kubernetes node group ID"
  value       = module.k8s_cluster.node_group_id
}

output "k8s_service_account_id" {
  description = "Kubernetes service account ID"
  value       = module.k8s_cluster.service_account_id
}

output "k8s_configure_kubectl" {
  description = "Command to configure kubectl"
  value       = "yc managed-kubernetes cluster get-credentials ${module.k8s_cluster.cluster_id} --external"
}

# GitLab outputs
output "gitlab_id" {
  description = "Managed GitLab instance ID"
  value       = module.gitlab.gitlab_id
}

output "gitlab_url" {
  description = "GitLab web URL"
  value       = module.gitlab.gitlab_url
}

output "gitlab_admin_login" {
  description = "GitLab admin login"
  value       = module.gitlab.admin_login
}

