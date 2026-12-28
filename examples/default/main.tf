# Busca automaticamente a VPC padrão (vpc_default) caso vpc_id não seja fornecido
data "mgc_network_vpcs" "default" {
  count = var.vpc_id == null ? 1 : 0
}

# Busca o Subnet Pool padrão do tenant para derivar um IP válido na VPC caso target_ip não seja informado
data "mgc_network_subnetpools" "default" {
  count = var.target_ip == null ? 1 : 0
}

locals {
  discovered_vpc_id = var.vpc_id == null ? try(
    [for vpc in data.mgc_network_vpcs.default[0].items : vpc.id if vpc.name == var.vpc_name][0],
    [for vpc in data.mgc_network_vpcs.default[0].items : vpc.id if vpc.name == "default"][0],
    data.mgc_network_vpcs.default[0].items[0].id
  ) : null

  default_subnetpool_cidr = var.target_ip == null ? try(
    [for sp in data.mgc_network_subnetpools.default[0].items : sp.cidr if sp.is_default][0],
    data.mgc_network_subnetpools.default[0].items[0].cidr
  ) : null

  vpc_id    = coalesce(var.vpc_id, local.discovered_vpc_id)
  target_ip = coalesce(var.target_ip, try(cidrhost(local.default_subnetpool_cidr, 10), null))
}

module "internal_lbaas" {
  source = "../../"

  name        = "simple-internal-lb"
  description = "Internal load balancer for microservices traffic"
  type        = "proxy"
  visibility  = "internal"
  vpc_id      = local.vpc_id

  backends = [
    {
      name              = "web-backend"
      description       = "Backend pool for HTTP services"
      balance_algorithm = "round_robin"
      targets_type      = "raw"
      targets = [
        {
          ip_address = local.target_ip
          port       = 80
        }
      ]
    }
  ]

  listeners = [
    {
      name         = "http-listener"
      protocol     = "tcp"
      port         = 80
      backend_name = "web-backend"
    }
  ]
}
