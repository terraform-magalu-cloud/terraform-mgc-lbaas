SHELL := /usr/bin/env bash
.DEFAULT_GOAL := help

.PHONY: all init fmt fmt-check docs validate lint test test-verbose test-examples test-example-default test-example-complete destroy destroy-default destroy-complete pre-commit clean help

all: fmt docs validate test ## Executa o pipeline completo (fmt, docs, validate e test)

init: ## Inicializa o módulo raiz e todos os exemplos (sem backend)
	@echo "==> Initializing root module..."
	terraform init -backend=false
	@for dir in examples/*; do \
	  [ -d "$$dir" ] || continue; \
	  echo "==> Initializing $$dir..."; \
	  (cd "$$dir" && terraform init -backend=false); \
	done

fmt: ## Formata todos os arquivos Terraform (.tf e .tftest.hcl)
	@echo "==> Formatting Terraform files..."
	terraform fmt -recursive

fmt-check: ## Verifica a formatação dos arquivos Terraform sem alterá-los
	@echo "==> Checking Terraform formatting..."
	terraform fmt -check -recursive

docs: ## Atualiza o README.md utilizando terraform-docs (.terraform-docs.yml)
	@echo "==> Generating documentation with terraform-docs..."
	terraform-docs .

validate: ## Valida o módulo raiz e todos os exemplos
	@echo "==> Validating root module..."
	terraform init -backend=false -input=false >/dev/null
	terraform validate
	@for dir in examples/*; do \
	  [ -d "$$dir" ] || continue; \
	  echo "==> Validating $$dir..."; \
	  (cd "$$dir" && terraform init -backend=false -input=false >/dev/null && terraform validate); \
	done

lint: ## Executa análise estática com tflint
	@echo "==> Running tflint..."
	tflint --init
	tflint --recursive

test: ## Executa os testes nativos do Terraform
	@echo "==> Running Terraform tests..."
	terraform test

test-verbose: ## Executa os testes nativos do Terraform com saída detalhada
	@echo "==> Running Terraform tests (verbose)..."
	terraform test -verbose

test-examples: ## Executa init -> apply em examples/* (use EXAMPLE=default|complete para filtrar)
	@set -euo pipefail; \
	if [ -n "$(EXAMPLE)" ]; then \
	  targets="examples/$(EXAMPLE)"; \
	else \
	  targets="examples/*"; \
	fi; \
	for dir in $$targets; do \
	  if [ ! -d "$$dir" ]; then \
	    echo "❌ Diretório não encontrado: $$dir"; \
	    exit 1; \
	  fi; \
	  if [ -z "$${MGC_API_KEY:-}" ] && [ -z "$${TF_VAR_api_key:-}" ] && [ ! -f "$$dir/terraform.tfvars" ]; then \
	    echo "❌ Defina MGC_API_KEY, TF_VAR_api_key ou crie $$dir/terraform.tfvars antes de rodar."; \
	    exit 1; \
	  fi; \
	  echo ""; \
	  echo "============================================================"; \
	  echo "==> E2E Apply: $$dir"; \
	  echo "============================================================"; \
	  ( \
	    cd "$$dir"; \
	    echo "==> [$$dir] Initializing..."; \
	    terraform init -input=false; \
	    echo "==> [$$dir] Applying..."; \
	    terraform apply -auto-approve -input=false; \
	  ); \
	  echo "✅ [$$dir] Apply concluído com sucesso! Use 'make destroy EXAMPLE=$${dir#examples/}' para destruir."; \
	done

test-example-default: ## Executa init -> apply em examples/default
	@$(MAKE) test-examples EXAMPLE=default

test-example-complete: ## Executa init -> apply em examples/complete
	@$(MAKE) test-examples EXAMPLE=complete

destroy: ## Destrói os recursos provisionados em examples/* (use EXAMPLE=default|complete para filtrar)
	@set -euo pipefail; \
	if [ -n "$(EXAMPLE)" ]; then \
	  targets="examples/$(EXAMPLE)"; \
	else \
	  targets="examples/*"; \
	fi; \
	for dir in $$targets; do \
	  if [ ! -d "$$dir" ]; then \
	    echo "❌ Diretório não encontrado: $$dir"; \
	    exit 1; \
	  fi; \
	  if [ ! -f "$$dir/terraform.tfstate" ]; then \
	    echo "ℹ️  [$$dir] Nenhum terraform.tfstate encontrado, pulando."; \
	    continue; \
	  fi; \
	  if [ -z "$${MGC_API_KEY:-}" ] && [ -z "$${TF_VAR_api_key:-}" ] && [ ! -f "$$dir/terraform.tfvars" ]; then \
	    echo "❌ Defina MGC_API_KEY, TF_VAR_api_key ou crie $$dir/terraform.tfvars antes de rodar."; \
	    exit 1; \
	  fi; \
	  echo ""; \
	  echo "============================================================"; \
	  echo "==> Destroying: $$dir"; \
	  echo "============================================================"; \
	  ( \
	    cd "$$dir"; \
	    max_attempts=6; \
	    for attempt in $$(seq 1 $$max_attempts); do \
	      echo "==> [$$dir] Destroying resources (attempt $$attempt/$$max_attempts)..."; \
	      if terraform destroy -auto-approve -input=false; then \
	        exit 0; \
	      fi; \
	      if [ "$$attempt" -lt "$$max_attempts" ]; then \
	        echo "⏳ [$$dir] Aguardando 30s para desalocação assíncrona na Magalu Cloud..."; \
	        sleep 30; \
	      fi; \
	    done; \
	    exit 1; \
	  ); \
	  echo "✅ [$$dir] Recursos destruídos com sucesso!"; \
	done

destroy-default: ## Destrói os recursos provisionados em examples/default
	@$(MAKE) destroy EXAMPLE=default

destroy-complete: ## Destrói os recursos provisionados em examples/complete
	@$(MAKE) destroy EXAMPLE=complete

pre-commit: ## Executa todos os hooks do pre-commit
	@echo "==> Running pre-commit hooks..."
	pre-commit run --all-files

clean: ## Remove caches .terraform e arquivos .terraform.lock.hcl locais
	@echo "==> Cleaning .terraform caches and lockfiles..."
	rm -rf .terraform .terraform.lock.hcl examples/*/.terraform examples/*/.terraform.lock.hcl

help: ## Mostra esta ajuda
	@echo "Usage: make [target]"
	@echo ""
	@echo "Targets:"
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  \033[36m%-22s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
