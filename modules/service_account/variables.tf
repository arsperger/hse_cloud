variable "service_account_name" {
  description = "Name of the service account"
  type        = string
}

variable "service_account_description" {
  description = "Description of the service account"
  type        = string
  default     = "Service account for application"
}

variable "folder_id" {
  description = "Yandex Cloud folder ID"
  type        = string
}

variable "roles" {
  description = "List of roles to assign to the service account"
  type        = list(string)
  default     = ["storage.admin", "editor"]
}
