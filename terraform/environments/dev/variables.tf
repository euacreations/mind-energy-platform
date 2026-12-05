variable "resource_group_name" {
  type    = string
  default = "rg-mind-platform-lab"
}

variable "location" {
  type    = string
  default = "westus3"
}

variable "vnet_name" {
  type    = string
  default = "vnet-mind-platform"
}

variable "address_space" {
  type    = string
  default = "10.20.0.0/16"
}

variable "management_subnet_prefix" {
  type    = string
  default = "10.20.1.0/24"
}

variable "workload_subnet_prefix" {
  type    = string
  default = "10.20.2.0/24"
}

variable "admin_source_cidr" {
  description = "Trusted public IPv4 CIDR allowed to SSH into management resources"
  type        = string
}

variable "vm_admin_username" {
  type    = string
  default = "azureadmin"
}

variable "vm_ssh_public_key" {
  description = "Public SSH key used for passwordless Linux administrator access"
  type        = string
  sensitive   = true
}

variable "vm_size" {
  type    = string
  default = "Standard_B1s"
}

variable "storage_account_name" {
  description = "Globally unique lowercase Azure Storage account name"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "storage_account_name must contain 3-24 lowercase letters or numbers."
  }
}