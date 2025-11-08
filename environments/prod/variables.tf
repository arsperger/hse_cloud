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

# New variables for web service infrastructure
variable "service_account_name" {
  description = "Name of the service account"
  type        = string
  default     = "hse-app-sa"
}

variable "bucket_name" {
  description = "Name of the S3 bucket"
  type        = string
}

variable "db_cluster_name" {
  description = "PostgreSQL cluster name"
  type        = string
  default     = "hse-postgres-cluster"
}

variable "postgresql_version" {
  description = "PostgreSQL version"
  type        = string
  default     = "15"
}

variable "db_resource_preset_id" {
  description = "Database resource preset"
  type        = string
  default     = "s2.micro"
}

variable "db_disk_type_id" {
  description = "Database disk type"
  type        = string
  default     = "network-hdd"
}

variable "db_disk_size" {
  description = "Database disk size in GB"
  type        = number
  default     = 10
}

variable "database_name" {
  description = "Database name"
  type        = string
  default     = "hse_db"
}

variable "db_user_name" {
  description = "Database user name"
  type        = string
  default     = "hse_admin"
}

variable "db_user_password" {
  description = "Database user password"
  type        = string
  sensitive   = true
}

variable "app_subnet_name" {
  description = "Application subnet name"
  type        = string
  default     = "app-subnet"
}

variable "app_subnet_cidr" {
  description = "CIDR for the application subnet"
  type        = string
  default     = "10.30.0.0/24"
}
