# Exemplo Padrão (Simples) - Load Balancer Interno (Internal LBaaS)

Este exemplo demonstra como provisionar de forma simples e rápida um **Load Balancer interno** (Layer 7 Proxy) na Magalu Cloud utilizando a `vpc_default` da sua conta.

## Recursos Criados

- Lookup automático da `vpc_default` via `data "mgc_network_vpcs"` (caso não seja fornecido `vpc_id`)
- 1x Load Balancer interno (`visibility = "internal"`)
- 1x Backend pool com algoritmo `round_robin` e destino do tipo `raw` (endereço IP privado)
- 1x Listener TCP/HTTP na porta 80

## Como Usar

1. Copie o arquivo de variáveis de exemplo (ou exporte `export MGC_API_KEY="..."`):
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Inicialize e aplique o Terraform:
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```
