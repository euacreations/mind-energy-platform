variable "name" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "admin_username" {
  type = string
}

variable "ssh_public_key" {
  type      = string
  sensitive = true
}

variable "size" {
  type    = string
  default = "Standard_B1s"
}

variable "cloud_init" {
  type    = string
  default = "#cloud-config\nruncmd:\n  - apt-get update\n"
}

variable "tags" {
  type    = map(string)
  default = {}
}
