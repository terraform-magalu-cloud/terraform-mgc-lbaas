# Busca automaticamente a VPC padrão (vpc_default) caso vpc_id não seja fornecido
data "mgc_network_vpcs" "default" {
  count = var.vpc_id == null ? 1 : 0
}

# Busca o Subnet Pool padrão do tenant para derivar IPs válidos na VPC caso target_ips não sejam informados
data "mgc_network_subnetpools" "default" {
  count = length(var.target_ips) == 0 ? 1 : 0
}

locals {
  discovered_vpc_id = var.vpc_id == null ? try(
    [for vpc in data.mgc_network_vpcs.default[0].items : vpc.id if vpc.name == var.vpc_name][0],
    [for vpc in data.mgc_network_vpcs.default[0].items : vpc.id if vpc.name == "default"][0],
    data.mgc_network_vpcs.default[0].items[0].id
  ) : null

  default_subnetpool_cidr = length(var.target_ips) == 0 ? try(
    [for sp in data.mgc_network_subnetpools.default[0].items : sp.cidr if sp.is_default][0],
    data.mgc_network_subnetpools.default[0].items[0].cidr
  ) : null

  effective_target_ips = length(var.target_ips) > 0 ? var.target_ips : [
    cidrhost(local.default_subnetpool_cidr, 20),
    cidrhost(local.default_subnetpool_cidr, 21),
  ]

  vpc_id       = coalesce(var.vpc_id, local.discovered_vpc_id)
  public_ip_id = var.public_ip_id != null ? var.public_ip_id : mgc_network_public_ips.demo[0].id
}

# Provisiona IP Público automaticamente vinculado à VPC caso não seja fornecido
resource "mgc_network_public_ips" "demo" {
  count       = var.public_ip_id == null ? 1 : 0
  description = "IP Publico demo para LBaaS externo"
  vpc_id      = local.vpc_id
}

# Gera par de chaves e certificado TLS auto-assinado válido caso não sejam fornecidos
resource "tls_private_key" "example" {
  count     = var.certificate_pem == null ? 1 : 0
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "tls_self_signed_cert" "example" {
  count           = var.certificate_pem == null ? 1 : 0
  private_key_pem = tls_private_key.example[0].private_key_pem

  subject {
    common_name  = "api.example.com"
    organization = "Magalu Cloud Example"
  }

  validity_period_hours = 8760 # 1 ano

  allowed_uses = [
    "key_encipherment",
    "digital_signature",
    "server_auth",
  ]
}

module "external_lbaas" {
  source = "../../"

  name         = "complete-external-lb"
  description  = "Production internet-facing load balancer with TLS termination, health check, and ACLs"
  type         = "proxy"
  visibility   = "external"
  vpc_id       = local.vpc_id
  public_ip_id = local.public_ip_id

  depends_on = [
    mgc_network_public_ips.demo,
  ]

  # 1. Health Checks
  health_checks = [
    {
      name                      = "api-healthcheck"
      protocol                  = "http"
      port                      = 8080
      path                      = "/healthz"
      interval_seconds          = 10
      timeout_seconds           = 5
      initial_delay_seconds     = 30
      healthy_status_code       = 200
      healthy_threshold_count   = 3
      unhealthy_threshold_count = 3
    }
  ]

  # 2. Backends with Targets & Health Check Link
  backends = [
    {
      name              = "api-backend"
      description       = "API workload backend servers"
      balance_algorithm = "round_robin"
      targets_type      = "raw"
      health_check_name = "api-healthcheck"
      panic_threshold   = 50
      targets = [
        for ip in local.effective_target_ips : {
          ip_address = ip
          port       = 8080
        }
      ]
    }
  ]

  # 3. TLS Certificate for SSL/TLS Termination
  tls_certificates = [
    {
      name        = "app-tls-cert"
      certificate = coalesce(var.certificate_pem, try(tls_self_signed_cert.example[0].cert_pem, null))
      private_key = coalesce(var.private_key_pem, try(tls_private_key.example[0].private_key_pem, null))
    }
  ]

  # 4. Access Control Lists (ACLs)
  acls = [
    {
      name             = "block-malicious-range"
      action           = "DENY"
      ethertype        = "IPv4"
      protocol         = "tcp"
      remote_ip_prefix = "198.51.100.0/24"
    }
  ]

  # 5. Listeners (TLS termination for port 443 & TCP for port 80)
  listeners = [
    {
      name                 = "https-listener"
      protocol             = "tls"
      port                 = 443
      backend_name         = "api-backend"
      tls_certificate_name = "app-tls-cert"
    },
    {
      name         = "http-listener"
      protocol     = "tcp"
      port         = 80
      backend_name = "api-backend"
    }
  ]
}
