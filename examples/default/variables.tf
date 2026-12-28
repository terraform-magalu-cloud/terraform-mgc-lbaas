variable "region" {
  description = "Magalu Cloud region to provision resources (e.g. br-ne1, br-se1)."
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

variable "target_ip" {
  description = "Optional target private IP address inside the VPC. If null, automatically derives a valid IP from the default subnet pool."
  type        = string
  default     = null
}
