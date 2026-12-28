output "load_balancer_id" {
  description = "ID of the created internal load balancer."
  value       = module.internal_lbaas.id
}

output "load_balancer_name" {
  description = "Name of the load balancer."
  value       = module.internal_lbaas.name
}

output "visibility" {
  description = "Network visibility."
  value       = module.internal_lbaas.visibility
}
