variable "yc_token" {
  description = "(optional) Yandex Cloud IAM token. If empty, provider will try environment variables or instance metadata."
  type        = string
  default     = ""
}

variable "cloud_id" {
  description = "Yandex Cloud cloud id"
  type        = string
}

variable "folder_id" {
  description = "Yandex Cloud folder id"
  type        = string
}

variable "zone" {
  description = "Compute zone (e.g. ru-central1-a)"
  type        = string
  default     = "ru-central1-a"
}

variable "image_family" {
  description = "Image family to use for boot disk (Ubuntu by default)"
  type        = string
  default     = "ubuntu-2204-lts"
}

variable "instance_name" {
  description = "Name of the compute instance"
  type        = string
  default     = "hse-ycloud-vm-prod"
}

variable "cores" {
  description = "Number of CPU cores"
  type        = number
  default     = 2
}

variable "memory" {
  description = "Memory in GB"
  type        = number
  default     = 2
}

variable "boot_disk_size" {
  description = "Boot disk size in GB"
  type        = number
  default     = 20
}

variable "network_name" {
  description = "VPC network name"
  type        = string
  default     = "yc-net-prod"
}

variable "nat_subnet_name" {
  description = "NAT subnet name"
  type        = string
  default     = "nat-instance-subnet"
}

variable "nat_subnet_zone" {
  description = "NAT subnet zone"
  type        = string
  default     = "ru-central1-a"
}

variable "nat_subnet_cidr" {
  description = "CIDR for the NAT subnet"
  type        = string
  default     = "10.10.0.0/24"
}

variable "private_subnet_name" {
  description = "Private subnet name"
  type        = string
  default     = "private-subnet"
}

variable "private_subnet_zone" {
  description = "Private subnet zone"
  type        = string
  default     = "ru-central1-a"
}

variable "private_subnet_cidr" {
  description = "CIDR for the private subnet"
  type        = string
  default     = "10.20.0.0/24"
}

variable "nat_instance_name" {
  description = "NAT instance name"
  type        = string
  default     = "nat-instance"
}

variable "nat_image_family" {
  description = "Image family to use for NAT instance boot disk"
  type        = string
  default     = "ubuntu-2204-lts"
}

variable "nat_cores" {
  description = "Number of CPU cores for NAT instance"
  type        = number
  default     = 2
}

variable "nat_memory" {
  description = "Memory in GB for NAT instance"
  type        = number
  default     = 2
}

variable "nat_boot_disk_size" {
  description = "Boot disk size in GB for NAT instance"
  type        = number
  default     = 10
}

variable "admin_cidrs" {
  type        = list(string)
  default     = ["0.0.0.0/0"]
  description = "CIDRs allowed to SSH to NAT instance"
}

variable "sg_name" {
  description = "Security group name"
  type        = string
  default     = "hse-ycloud-sg-prod"
}

variable "custom_username" {
  description = "Username for the custom user to be created"
  type        = string
  default     = "devops"
}

variable "ssh_keys" {
  description = "SSH public key entry in format 'username:ssh-rsa AAAA..'"
  type        = string
  default     = ""
}

variable "instance_tags" {
  description = "Optional tags for the instance"
  type        = list(string)
  default     = ["prod", "nginx"]
}

variable "nginx_vm_private_ip" {
  description = "Fixed private IP address for nginx VM"
  type        = string
  default     = "10.20.0.10"
}

# GitLab variables
variable "gitlab_name" {
  description = "Name of the Managed GitLab instance"
  type        = string
  default     = "hse-gitlab"
}

variable "gitlab_domain" {
  description = "Domain for GitLab (e.g., hse-gitops.gitlab.yandexcloud.net)"
  type        = string
}

variable "gitlab_admin_email" {
  description = "GitLab admin email"
  type        = string
}

variable "gitlab_resource_preset" {
  description = "Resource preset for GitLab (s2.micro, s2.small, etc.)"
  type        = string
  default     = "s2.micro"
}

variable "gitlab_disk_size" {
  description = "Disk size in GB for GitLab"
  type        = number
  default     = 20
}
