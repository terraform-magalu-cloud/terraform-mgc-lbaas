# Exemplo Completo - Load Balancer Externo (External LBaaS com TLS, Health Check e ACL)

Este exemplo demonstra uma arquitetura completa pronta para produção na Magalu Cloud utilizando o módulo `terraform-mgc-lbaas`.

## Recursos Configurados

- **VPC Padrão (`vpc_default`)**: Busca automaticamente a `vpc_default` da sua conta via `data "mgc_network_vpcs"` caso você não forneça um `vpc_id` explícito.
- **External Load Balancer**: Visibilidade pública associada a um `public_ip_id` provisionado automaticamente na VPC.
- **Health Check**: Monitoramento ativo de saúde via protocolo HTTP no caminho `/healthz` na porta 8080.
- **Backend Pool**:
  - Algoritmo de balanceamento: `round_robin`
  - Targets do tipo `raw` (endereços IP privados das instâncias)
  - Limite de pânico configurado (`panic_threshold = 50`)
  - Associação com o health check
- **Terminação SSL/TLS Automática**:
  - Se você não fornecer certificados nas variáveis, o Terraform gera automaticamente um par de chaves RSA 2048-bit e certificado X.509 auto-assinado válido (`hashicorp/tls`).
  - O módulo converte automaticamente o PEM para Base64 conforme exigido pela API da Magalu Cloud.
- **Access Control List (ACL)**: Regra de bloqueio (`DENY`) com `ethertype = "IPv4"` para faixas de IP indesejadas.
- **Listeners**:
  - Porta 443 com protocolo `tls` e certificado SSL associado.
  - Porta 80 com protocolo `tcp`.

## Como Usar

1. Copie o arquivo de variáveis de exemplo (ou exporte `export MGC_API_KEY="..."`):
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Inicialize e aplique:
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```
