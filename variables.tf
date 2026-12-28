variable "create" {
  description = "Controls whether the LBaaS network resource should be created. Useful for toggling creation or safely destroying without breaking references."
  type        = bool
  default     = true
}

variable "name" {
  description = "The name of the load balancer. Must be unique within the VPC."
  type        = string
  default     = ""
}

variable "description" {
  description = "An optional description explaining the purpose of the load balancer."
  type        = string
  default     = null
}

variable "type" {
  description = "The type of load balancer. Magalu Cloud currently supports 'proxy' (Layer 7)."
  type        = string
  default     = "proxy"
}

variable "visibility" {
  description = "Visibility of the load balancer. Options are 'internal' (private within VPC) or 'external' (public internet-facing, requires public_ip_id)."
  type        = string
  default     = "internal"

  validation {
    condition     = contains(["internal", "external"], var.visibility)
    error_message = "The visibility variable must be either 'internal' or 'external'."
  }
}

variable "vpc_id" {
  description = "The identifier of the VPC where the load balancer will be deployed."
  type        = string
  default     = null
}

variable "public_ip_id" {
  description = "The identifier of the public IP address to associate with the load balancer. Required when visibility is 'external'."
  type        = string
  default     = null
}

variable "subnetpool_id" {
  description = "The identifier of the Subnet Pool to allocate the load balancer VIP/interfaces. If null, the tenant's default subnet pool is used."
  type        = string
  default     = null
}

variable "backends" {
  description = <<-EOT
    List of backend configuration blocks. Each backend supports:
    - name (string, required): Unique identifier for the backend.
    - description (string, optional): Description of the backend.
    - balance_algorithm (string, optional): Balancing algorithm (e.g. 'round_robin').
    - targets_type (string, optional): Target type, either 'raw' (IP addresses) or 'instance' (nic_id).
    - panic_threshold (number, optional): Percentage threshold to enter panic routing mode.
    - close_connections_on_host_health_failure (bool, optional): Close active connections when a target fails health checks.
    - health_check_name (string, optional): Name of the health check to associate.
    - targets (list(object), optional): List of targets with ip_address (for 'raw') or nic_id (for 'instance'), and port.
  EOT
  type        = any
  default     = []
}

variable "listeners" {
  description = <<-EOT
    List of listener configuration blocks. Each listener supports:
    - name (string, required): Unique identifier for the listener.
    - protocol (string, required): Protocol used by the listener. Allowed values: 'tcp' (for HTTP/TCP) or 'tls' (for HTTPS/TLS).
    - port (number, required): Port number on which the load balancer listens.
    - backend_name (string, required): Name of the associated backend pool.
    - tls_certificate_name (string, optional): Name of the associated TLS certificate for SSL/TLS termination.
  EOT
  type        = any
  default     = []
}

variable "health_checks" {
  description = <<-EOT
    List of health check configuration blocks. Each health check supports:
    - name (string, required): Unique identifier for the health check.
    - protocol (string, required): Protocol to test ('http', 'tcp').
    - port (number, required): Port on the target to probe.
    - path (string, optional): HTTP path for probe (e.g. '/healthz').
    - interval_seconds (number, optional): Probe interval in seconds.
    - timeout_seconds (number, optional): Probe timeout in seconds.
    - initial_delay_seconds (number, optional): Initial delay in seconds before starting probes.
    - healthy_status_code (number, optional): Expected HTTP status code (e.g. 200).
    - healthy_threshold_count (number, optional): Consecutive successes before marking healthy.
    - unhealthy_threshold_count (number, optional): Consecutive failures before marking unhealthy.
  EOT
  type        = any
  default     = []
}

variable "tls_certificates" {
  description = <<-EOT
    List of TLS certificate configuration blocks for SSL/TLS termination. Each item supports:
    - name (string, required): Unique identifier for the TLS certificate.
    - certificate (string, required): PEM-encoded certificate chain.
    - private_key (string, required): PEM-encoded private key.
  EOT
  type        = any
  default     = []
  sensitive   = true
}

variable "acls" {
  description = <<-EOT
    List of Access Control List (ACL) rules to filter traffic. Each ACL supports:
    - name (string, required): Name of the ACL rule.
    - action (string, required): 'ALLOW' or 'DENY'.
    - ethertype (string, required): 'IPv4' or 'IPv6'.
    - protocol (string, optional): 'tcp' or 'udp'.
    - remote_ip_prefix (string, optional): Source IP CIDR notation (e.g. '192.0.2.0/24').
  EOT
  type        = any
  default     = []
}
