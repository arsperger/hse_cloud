variable "cluster_name" {
  description = "Name of the PostgreSQL cluster"
  type        = string
}

variable "environment" {
  description = "Environment type (PRODUCTION or PRESTABLE)"
  type        = string
  default     = "PRODUCTION"
}

variable "network_id" {
  description = "Network ID where the cluster will be created"
  type        = string
}

variable "folder_id" {
  description = "Yandex Cloud folder ID"
  type        = string
}

variable "postgresql_version" {
  description = "PostgreSQL version"
  type        = string
  default     = "15"
}

variable "resource_preset_id" {
  description = "Resource preset ID (e.g., s2.micro, s2.small)"
  type        = string
  default     = "s2.micro"
}

variable "disk_type_id" {
  description = "Disk type ID (network-hdd or network-ssd)"
  type        = string
  default     = "network-hdd"
}

variable "disk_size" {
  description = "Disk size in GB"
  type        = number
  default     = 10
}

variable "zone" {
  description = "Availability zone"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for the database host"
  type        = string
}

variable "database_name" {
  description = "Name of the database"
  type        = string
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
