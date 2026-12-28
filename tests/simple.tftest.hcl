# Test for simple internal LB configuration
# Uses mock_provider so tests run completely offline without needing live credentials or hitting external APIs.

mock_provider "mgc" {}

variables {
  name        = "test-simple-lb"
  description = "Simple test internal load balancer"
  type        = "proxy"
  visibility  = "internal"
  vpc_id      = "vpc-test-12345"

  backends = [
    {
      name              = "backend-http"
      balance_algorithm = "round_robin"
      targets_type      = "raw"
      targets = [
        {
          ip_address = "10.0.1.100"
          port       = 80
        }
      ]
    }
  ]

  listeners = [
    {
      name         = "listener-http"
      protocol     = "tcp"
      port         = 80
      backend_name = "backend-http"
    }
  ]
}

run "plan_simple_internal_lb" {
  command = plan

  assert {
    condition     = mgc_lbaas_network.this[0].name == "test-simple-lb"
    error_message = "Load balancer name does not match expected value"
  }

  assert {
    condition     = mgc_lbaas_network.this[0].visibility == "internal"
    error_message = "Load balancer visibility should be internal"
  }

  assert {
    condition     = mgc_lbaas_network.this[0].type == "proxy"
    error_message = "Load balancer type should be proxy"
  }

  assert {
    condition     = length(mgc_lbaas_network.this[0].backends) == 1
    error_message = "There should be exactly 1 backend configured"
  }

  assert {
    condition     = length(mgc_lbaas_network.this[0].listeners) == 1
    error_message = "There should be exactly 1 listener configured"
  }
}
