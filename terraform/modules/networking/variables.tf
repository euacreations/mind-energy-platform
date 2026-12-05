variable "vnet_name" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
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

variable "aks_subnet_prefix" {
  type    = string
  default = null
}

variable "tags" {
  type    = map(string)
  default = {}
}