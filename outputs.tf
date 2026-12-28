output "id" {
  description = "The ID of the Load Balancer as a Service (LBaaS) network resource."
  value       = try(mgc_lbaas_network.this[0].id, "")
}

output "name" {
  description = "The name of the load balancer."
  value       = try(mgc_lbaas_network.this[0].name, "")
}

output "description" {
  description = "The description of the load balancer."
  value       = try(mgc_lbaas_network.this[0].description, "")
}

output "type" {
  description = "The type of the load balancer (e.g. proxy)."
  value       = try(mgc_lbaas_network.this[0].type, "")
}

output "visibility" {
  description = "The network visibility of the load balancer ('internal' or 'external')."
  value       = try(mgc_lbaas_network.this[0].visibility, "")
}

output "vpc_id" {
  description = "The identifier of the VPC where the load balancer is deployed."
  value       = try(mgc_lbaas_network.this[0].vpc_id, "")
}

output "public_ip_id" {
  description = "The identifier of the public IP attached to the load balancer, if external."
  value       = try(mgc_lbaas_network.this[0].public_ip_id, null)
}

output "subnetpool_id" {
  description = "The identifier of the Subnet Pool associated with the load balancer."
  value       = try(mgc_lbaas_network.this[0].subnetpool_id, null)
}

output "backends" {
  description = "The backend pool configurations defined for the load balancer."
  value       = try(mgc_lbaas_network.this[0].backends, [])
}

output "listeners" {
  description = "The listener configurations defined for the load balancer."
  value       = try(mgc_lbaas_network.this[0].listeners, [])
}

output "health_checks" {
  description = "The health checks configured on the load balancer."
  value       = try(mgc_lbaas_network.this[0].health_checks, [])
}

output "tls_certificates" {
  description = "The TLS certificates associated with the load balancer."
  value       = try(mgc_lbaas_network.this[0].tls_certificates, [])
  sensitive   = true
}

output "acls" {
  description = "The Access Control Lists (ACLs) configured on the load balancer."
  value       = try(mgc_lbaas_network.this[0].acls, [])
}

output "raw" {
  description = "The full load balancer resource object, exposing all underlying provider attributes."
  value       = try(mgc_lbaas_network.this[0], null)
  sensitive   = true
}
