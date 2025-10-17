variable "zone" {
  description = "Compute zone (e.g. ru-central1-a)"
  type        = string
}

variable "image_family" {
  description = "Image family to use for boot disk"
  type        = string
}

variable "instance_name" {
  description = "Name of the compute instance"
  type        = string
}

variable "cores" {
  description = "Number of CPU cores"
  type        = number
}

variable "memory" {
  description = "Memory in GB"
  type        = number
}

variable "boot_disk_size" {
  description = "Boot disk size in GB"
  type        = number
}

# New: networking inputs
variable "subnet_id" {
  description = "Target subnet ID for the VM NIC"
  type        = string
}

variable "security_group_ids" {
  description = "Security groups to attach to the VM"
  type        = list(string)
  default     = []
}

variable "enable_nat" {
  description = "Attach external IP (true for public VM, false for private)"
  type        = bool
  default     = true
}

variable "ssh_keys" {
  description = "SSH public key entry in format 'username:ssh-rsa AAAA..'"
  type        = string
  default     = ""
}

variable "user_data" {
  description = "Cloud-init user data for instance initialization"
  type        = string
  default     = ""
}

variable "instance_tags" {
  description = "Optional tags for the instance"
  type        = list(string)
  default     = []
}

variable "fixed_ip" {
  description = "Fixed internal IP address (optional)"
  type        = string
  default     = ""
}