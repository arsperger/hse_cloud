# GitLab Module Variables

variable "gitlab_name" {
  description = "Name of the GitLab instance"
  type        = string
}

variable "gitlab_description" {
  description = "Description of the GitLab instance"
  type        = string
  default     = "Managed GitLab instance"
}

variable "domain" {
  description = "Domain name for GitLab (e.g., example.gitlab.yandexcloud.net)"
  type        = string
}

variable "resource_preset_id" {
  description = "Resource preset ID (s2.micro, s2.small, s2.medium, etc.)"
  type        = string
  default     = "s2.micro"
}

variable "approval_rules_id" {
  description = "Approval rules ID (required, use empty string if not needed)"
  type        = string
  default     = "NONE"
}

variable "backup_retain_period_days" {
  description = "Number of days to retain backups"
  type        = number
  default     = 7
}

variable "disk_size" {
  description = "Disk size in GB for GitLab"
  type        = number
  default     = 20
}

variable "deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = false
}

# Network configuration
variable "subnet_id" {
  description = "Subnet ID for GitLab instance"
  type        = string
}

# Admin configuration
variable "admin_login" {
  description = "GitLab admin login"
  type        = string
  default     = "gitadmin"
}

variable "admin_email" {
  description = "GitLab admin email"
  type        = string
}

# Labels
variable "labels" {
  description = "Labels to apply to GitLab instance"
  type        = map(string)
  default     = {}
}
