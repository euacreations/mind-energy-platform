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

  validation {
    condition     = can(regex("^(ssh-rsa|ssh-ed25519|ecdsa-sha2-nistp256) [A-Za-z0-9+/]{20,}={0,2}( .*)?$", var.ssh_public_key))
    error_message = "ssh_public_key must be a complete SSH public key in OpenSSH format."
  }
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
