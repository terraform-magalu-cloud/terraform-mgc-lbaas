# Changelog

All notable changes to this project will be documented in this file.

## 1.0.0 (2026-12-28)


### Features

* **examples:** add default (internal) and complete (external with TLS/ACL) LBaaS examples ([3dc73b8](https://github.com/terraform-magalu-cloud/terraform-mgc-lbaas/commit/3dc73b84ba52ceb2a771411e93b57a9144fe8467))
* **lbaas:** implement Magalu Cloud LBaaS network module for provider >= 0.56.0 ([37ef8f3](https://github.com/terraform-magalu-cloud/terraform-mgc-lbaas/commit/37ef8f3b5f0805c8afb6bfe5ed1a49245190e45d))

## 1.0.0 (2026-12-28)


### Features

* **examples:** add default (internal) and complete (external with TLS/ACL) LBaaS examples ([3dc73b8](https://github.com/terraform-magalu-cloud/terraform-mgc-lbaas/commit/3dc73b84ba52ceb2a771411e93b57a9144fe8467))
* **lbaas:** implement Magalu Cloud LBaaS network module for provider >= 0.56.0 ([37ef8f3](https://github.com/terraform-magalu-cloud/terraform-mgc-lbaas/commit/37ef8f3b5f0805c8afb6bfe5ed1a49245190e45d))

## [1.0.0](https://github.com/terraform-magalu-cloud/terraform-mgc-lbaas/releases/tag/v1.0.0) (2026-12-28)

### Features

* **lbaas:** implement Magalu Cloud LBaaS network module for provider `>= 0.56.0` ([37ef8f3](https://github.com/terraform-magalu-cloud/terraform-mgc-lbaas/commit/37ef8f3))
  * Support for `mgc_lbaas_network` (`type = "proxy"`, `visibility = "internal" | "external"`), `vpc_id`, `subnetpool_id`, and `public_ip_id`
  * Lifecycle safety with `create` toggle and resilient `try(...)` outputs to avoid breaking changes
  * Automatic PEM-to-Base64 normalization for `tls_certificates`
  * Workaround for provider `0.56.0` empty `acls` set consistency (`acls = var.acls`)
* **examples:** add `default` (internal) and `complete` (external with TLS, Health Check, and ACLs) LBaaS examples using `vpc_default` and dynamic subnet pool target IPs ([3dc73b8](https://github.com/terraform-magalu-cloud/terraform-mgc-lbaas/commit/3dc73b8))

### Tests

* **lbaas:** add native Terraform test suite (`tests/*.tftest.hcl`) with `mock_provider` covering simple, complete, disabled creation (`create = false`), and input validation scenarios ([5345bb9](https://github.com/terraform-magalu-cloud/terraform-mgc-lbaas/commit/5345bb9))

### Continuous Integration

* **workflows:** add `test.yaml`, `pre-commit.yaml`, `release.yaml` (semantic-release), `telegram.yaml` (HTML release notifications), and `gemini-code-assist.yaml` (automated PR review) ([915cf2f](https://github.com/terraform-magalu-cloud/terraform-mgc-lbaas/commit/915cf2f))

### Chores & Tooling

* **tooling:** update `Makefile` with `all`, `init`, `fmt`, `docs`, `validate`, `lint`, `test`, `test-examples`, `destroy`, `pre-commit`, and `clean` targets, plus updated `.pre-commit-config.yaml` and `.gitignore` ([9f7bda5](https://github.com/terraform-magalu-cloud/terraform-mgc-lbaas/commit/9f7bda5))

### Documentation

* **readme:** add architecture Mermaid diagram, workflow/registry badges, quickstart guide, and automated `terraform-docs` reference tables ([a96b049](https://github.com/terraform-magalu-cloud/terraform-mgc-lbaas/commit/a96b049))
