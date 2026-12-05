variable "resource_group_name" {
  type    = string
  default = "rg-mind-platform-tfstate"
}

variable "location" {
  type    = string
  default = "westus3"
}

variable "storage_account_name" {
  description = "Globally unique Azure Storage account name (3-24 lowercase letters and numbers)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "storage_account_name must contain 3-24 lowercase letters or numbers."
  }
}