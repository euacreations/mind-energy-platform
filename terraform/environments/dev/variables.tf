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
  default = "Standard_D2_v4"
}

variable "acr_name" {
  description = "Globally unique Azure Container Registry name"
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9]{5,50}$", var.acr_name))
    error_message = "acr_name must contain 5-50 alphanumeric characters."
  }
}

variable "aks_cluster_name" {
  type    = string
  default = "aks-mind-platform-dev"
}

variable "aks_dns_prefix" {
  type    = string
  default = "mind-platform-dev"
}

variable "aks_node_count" {
  type    = number
  default = 1

  validation {
    condition     = var.aks_node_count >= 1 && var.aks_node_count <= 3
    error_message = "aks_node_count must be between 1 and 3 for this lab."
  }
}

variable "aks_vm_size" {
  type    = string
  default = "Standard_D2_v4"
}

variable "aks_subnet_prefix" {
  type    = string
  default = "10.20.3.0/24"
}

variable "log_retention_days" {
  type    = number
  default = 30

  validation {
    condition     = var.log_retention_days >= 30 && var.log_retention_days <= 730
    error_message = "log_retention_days must be between 30 and 730."
  }
}

variable "alert_emails" {
  description = "Email addresses notified by the DEV AKS CPU alert"
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for email in var.alert_emails : can(regex("^[^@]+@[^@]+\\.[^@]+$", email))])
    error_message = "alert_emails must contain valid email addresses."
  }
}

variable "storage_account_name" {
  description = "Globally unique lowercase Azure Storage account name"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "storage_account_name must contain 3-24 lowercase letters or numbers."
  }
}
