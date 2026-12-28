# Test for complete external LB configuration with Health Checks, ACLs, and Backends
# Note: tls_certificates is omitted here due to an upstream Terraform mock_provider bug
# (HashiCorp Issue #36819) where mock_provider incorrectly generates return values for
# write-only attributes (certificate/private_key) during plan.

mock_provider "mgc" {}

variables {
  name          = "test-complete-lb"
  description   = "Complete test external load balancer"
  type          = "proxy"
  visibility    = "external"
  vpc_id        = "vpc-test-67890"
  subnetpool_id = "subpool-test-11111"
  public_ip_id  = "pip-test-54321"

  health_checks = [
    {
      name                      = "healthcheck-api"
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

  backends = [
    {
      name              = "backend-api"
      description       = "Backend for API services"
      balance_algorithm = "round_robin"
      targets_type      = "raw"
      health_check_name = "healthcheck-api"
      panic_threshold   = 50
      targets = [
        {
          ip_address = "10.0.1.10"
          port       = 8080
        },
        {
          ip_address = "10.0.1.11"
          port       = 8080
        }
      ]
    }
  ]

  acls = [
    {
      name             = "acl-block-bad-range"
      action           = "DENY"
      ethertype        = "IPv4"
      protocol         = "tcp"
      remote_ip_prefix = "192.0.2.0/24"
    }
  ]

  listeners = [
    {
      name         = "listener-tcp-443"
      protocol     = "tcp"
      port         = 443
      backend_name = "backend-api"
    },
    {
      name         = "listener-tcp-80"
      protocol     = "tcp"
      port         = 80
      backend_name = "backend-api"
    }
  ]
}

run "plan_complete_external_lb" {
  command = plan

  assert {
    condition     = mgc_lbaas_network.this[0].name == "test-complete-lb"
    error_message = "Load balancer name does not match expected value"
  }

  assert {
    condition     = mgc_lbaas_network.this[0].visibility == "external"
    error_message = "Load balancer visibility should be external"
  }

  assert {
    condition     = mgc_lbaas_network.this[0].public_ip_id == "pip-test-54321"
    error_message = "Public IP ID should match variable value"
  }

  assert {
    condition     = mgc_lbaas_network.this[0].subnetpool_id == "subpool-test-11111"
    error_message = "Subnet Pool ID should match variable value"
  }

  assert {
    condition     = length(mgc_lbaas_network.this[0].health_checks) == 1
    error_message = "There should be exactly 1 health check configured"
  }

  assert {
    condition     = length(mgc_lbaas_network.this[0].backends) == 1
    error_message = "There should be exactly 1 backend configured"
  }

  assert {
    condition     = length(mgc_lbaas_network.this[0].acls) == 1
    error_message = "There should be exactly 1 ACL configured"
  }

  assert {
    condition     = mgc_lbaas_network.this[0].listeners != null
    error_message = "Listeners should be planned"
  }

  assert {
    condition     = length(var.listeners) == 2
    error_message = "There should be 2 listeners configured in inputs"
  }
}
