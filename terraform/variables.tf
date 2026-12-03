variable "region" {
  type    = string
  default = "eu-central-1"
}
variable "instance_type" {
  type    = string
  default = "t3.micro"
}
variable "admin_cidr" {
  description = "Single administrator public IPv4 address with /32 prefix."
  type        = string
  validation {
    condition     = can(cidrnetmask(var.admin_cidr)) && endswith(var.admin_cidr, "/32") && var.admin_cidr != "0.0.0.0/32"
    error_message = "Supply one IPv4 administrator address ending in /32."
  }
}
variable "ssh_public_key_path" {
  description = "Local path to an OpenSSH public key."
  type        = string
  validation {
    condition     = can(regex("^(ssh-ed25519|ssh-rsa) [A-Za-z0-9+/=]+( |$)", trimspace(file(pathexpand(var.ssh_public_key_path)))))
    error_message = "Select a readable Ed25519 or RSA OpenSSH public key file."
  }
}
variable "enable_http" {
  type    = bool
  default = false
}
