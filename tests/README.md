# Test Framework para o Módulo LBaaS Magalu Cloud

Este diretório contém a suíte de testes automatizados utilizando o **Terraform Test Framework nativo** (Terraform 1.6+ / 1.7+).

## Estrutura dos Testes

- **`simple.tftest.hcl`**: Valida o plano para um Load Balancer interno básico (1 backend, 1 listener, tipos e visibilidade).
- **`complete.tftest.hcl`**: Valida o plano para um Load Balancer externo completo (IP público, health check HTTP `/healthz`, ACL deny com ethertype `IPv4`, múltiplos listeners TCP/TLS e thresholds de pânico).
- **`validation.tftest.hcl`**:
  - Testa `create = false` para garantir que o módulo pode ser desativado/destruído sem quebrar outputs dependentes (`try(...)`).
  - Testa a validação da variável `visibility` com valor inválido (`expect_failures`).

> **Nota sobre `tls_certificates` e `mock_provider`:**
> No Terraform 1.7+, o motor de `mock_provider` possui uma limitação conhecida (Issue #36819 do Terraform Core) ao gerar valores sintetizados para atributos marcados como *write-only* (`certificate` e `private_key`). Em produção com o provider real da Magalu Cloud, esses campos funcionam normalmente (como exemplificado em [`examples/complete/`](../examples/complete/)).

## Como Executar os Testes

Para rodar os testes localmente sem provisionar recursos reais na nuvem (usando `command = plan` e `mock_provider`):

```bash
# Executar a suíte completa de testes
terraform test
# ou via Makefile:
make test
```
