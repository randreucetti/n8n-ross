variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "ssh_public_key" {
  description = "SSH public key for EC2 access"
  type        = string
}

variable "n8n_encryption_key" {
  description = "Encryption key for n8n credentials (generate with: openssl rand -hex 32)"
  type        = string
  sensitive   = true
}

variable "allowed_ip" {
  description = "Your IP address to allow access (get with: curl ifconfig.me)"
  type        = string
  default     = "0.0.0.0/0"
}
