variable "region" {
  description = "Magalu Cloud region (e.g. br-ne1, br-se1)."
  type        = string
  default     = "br-se1"
}

variable "api_key" {
  description = "API Key for Magalu Cloud authentication. Can also be set via MGC_API_KEY environment variable."
  type        = string
  sensitive   = true
  default     = null
}

variable "vpc_name" {
  description = "Name of the existing VPC to look up when vpc_id is null (defaults to 'vpc_default')."
  type        = string
  default     = "vpc_default"
}

variable "vpc_id" {
  description = "Optional VPC identifier. If null, automatically looks up the account's default VPC ('vpc_default')."
  type        = string
  default     = null
}

variable "public_ip_id" {
  description = "Optional Public IP identifier. If null, a demo Public IP is automatically provisioned in the VPC."
  type        = string
  default     = null
}

variable "target_ips" {
  description = "Optional list of target private IP addresses inside the VPC. If empty, automatically derives valid IPs from the default subnet pool."
  type        = list(string)
  default     = []
}

variable "certificate_pem" {
  description = "Custom PEM encoded SSL/TLS certificate. If null, a valid self-signed certificate is automatically generated for testing."
  type        = string
  default     = null
}

variable "private_key_pem" {
  description = "Custom PEM encoded private key. If null, a valid self-signed key is automatically generated for testing."
  type        = string
  sensitive   = true
  default     = null
}
