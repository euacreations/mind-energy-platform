variable "admin_source_cidr" {
  description = "Trusted public IPv4 CIDR allowed to SSH into management resources"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.admin_source_cidr)) && var.admin_source_cidr != "0.0.0.0/0"
    error_message = "admin_source_cidr must be a valid IPv4 CIDR and must not allow access from the entire internet."
  }
}

variable "resource_group_name" {
  type = string
}

variable "network_security_group_name" {
  type = string
}
