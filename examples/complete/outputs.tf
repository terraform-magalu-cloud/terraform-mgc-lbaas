output "load_balancer_id" {
  description = "The unique identifier of the provisioned load balancer."
  value       = module.external_lbaas.id
}

output "load_balancer_name" {
  description = "Name of the provisioned load balancer."
  value       = module.external_lbaas.name
}

output "public_ip_id" {
  description = "Public IP identifier associated with the load balancer."
  value       = module.external_lbaas.public_ip_id
}

output "visibility" {
  description = "Network visibility (external)."
  value       = module.external_lbaas.visibility
}

output "backends" {
  description = "Configured backend pools."
  value       = module.external_lbaas.backends
}

output "listeners" {
  description = "Configured listeners."
  value       = module.external_lbaas.listeners
}
