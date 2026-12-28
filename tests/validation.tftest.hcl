# Test for lifecycle safety and validations
# Verifies create = false produces clean zero-resource outputs and invalid inputs fail early.

mock_provider "mgc" {}

run "verify_disabled_creation" {
  command = plan

  variables {
    create = false
    name   = "disabled-lb"
  }

  assert {
    condition     = length(mgc_lbaas_network.this) == 0
    error_message = "Resource should not be created when create is false"
  }

  assert {
    condition     = output.id == ""
    error_message = "Output id should be empty string when create is false"
  }

  assert {
    condition     = output.raw == null
    error_message = "Output raw should be null when create is false"
  }
}

run "verify_invalid_visibility_rejected" {
  command = plan

  variables {
    create     = true
    name       = "invalid-visibility-lb"
    visibility = "invalid_value"
    vpc_id     = "vpc-test-123"
  }

  expect_failures = [
    var.visibility
  ]
}
