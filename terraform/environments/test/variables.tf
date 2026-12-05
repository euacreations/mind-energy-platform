variable "resource_group_name" {
  type    = string
  default = "rg-mind-platform-test"
}

variable "location" {
  type    = string
  default = "westus3"
}

variable "vnet_name" {
  type    = string
  default = "vnet-mind-platform-test"
}

variable "address_space" {
  type    = string
  default = "10.30.0.0/16"
}

variable "management_subnet_prefix" {
  type    = string
  default = "10.30.1.0/24"
}

variable "workload_subnet_prefix" {
  type    = string
  default = "10.30.2.0/24"
}

variable "admin_source_cidr" {
  description = "Trusted public IPv4 CIDR allowed to SSH into management resources"
  type        = string
}
