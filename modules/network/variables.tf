variable "network_name" {
  type = string
  default = "default"
  description = "Network name (not used when using default network)"
}

variable "nat_subnet_name"  { type = string }
variable "nat_subnet_zone"  { type = string }
variable "nat_subnet_cidr"  { type = string }

variable "private_subnet_name" { type = string }
variable "private_subnet_zone" { type = string }
variable "private_subnet_cidr" { type = string }

variable "nat_instance_name"   { type = string }
variable "nat_image_family"    {
  type = string
  default = "ubuntu-2204-lts"
}
variable "nat_cores"           {
  type = number
  default = 2
}
variable "nat_memory"          {
  type = number
  default = 2
}

variable "nat_boot_disk_size"  {
  type = number
  default = 10
}

variable "nat_admin_username"   { type = string }
variable "nat_admin_public_key" { type = string } # ssh-rsa AAAA...

variable "admin_cidrs" {
  type        = list(string)
  description = "CIDRs allowed to SSH to NAT instance"
  default     = ["0.0.0.0/0"]
}

variable "nginx_vm_private_ip" {
  description = "Private IP address for nginx VM (for port forwarding)"
  type        = string
  default     = "10.20.0.10"
}