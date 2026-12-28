locals {
  # Automatically normalize TLS certificates: if passed as raw PEM (starts with "-----BEGIN"),
  # encode to Base64 as required by the Magalu Cloud API; if already Base64, leave as-is.
  formatted_tls_certificates = length(var.tls_certificates) > 0 ? [
    for cert in var.tls_certificates : merge(cert, {
      certificate = try(startswith(trimspace(cert.certificate), "-----BEGIN") ? base64encode(trimspace(cert.certificate)) : cert.certificate, cert.certificate)
      private_key = try(startswith(trimspace(cert.private_key), "-----BEGIN") ? base64encode(trimspace(cert.private_key)) : cert.private_key, cert.private_key)
    })
  ] : null
}

resource "mgc_lbaas_network" "this" {
  count = var.create ? 1 : 0

  name          = var.name
  description   = var.description
  type          = var.type
  visibility    = var.visibility
  vpc_id        = var.vpc_id
  public_ip_id  = var.public_ip_id
  subnetpool_id = var.subnetpool_id

  backends         = length(var.backends) > 0 ? var.backends : null
  listeners        = length(var.listeners) > 0 ? var.listeners : null
  health_checks    = length(var.health_checks) > 0 ? var.health_checks : null
  tls_certificates = local.formatted_tls_certificates
  acls             = var.acls
}
