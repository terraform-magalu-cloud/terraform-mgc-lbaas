<p align="center">
  <img src="https://raw.githubusercontent.com/terraform-magalu-cloud/.github/61d26ff88c3d74c97d46c0957afd36894b8bbed1/profile/img/magalu.png" width="90" height="90" alt="Magalu Cloud Logo" />
  &nbsp;&nbsp;&nbsp;&nbsp;
  <img src="https://raw.githubusercontent.com/terraform-magalu-cloud/.github/61d26ff88c3d74c97d46c0957afd36894b8bbed1/profile/img/terraform.png" width="90" height="90" alt="Terraform Logo" />
</p>

<h1 align="center">Terraform Magalu Cloud LBaaS Module</h1>

<p align="center">
  Módulo Terraform oficial da comunidade para provisionar e gerenciar <b>Load Balancer as a Service (LBaaS)</b> na <b>Magalu Cloud</b> de forma simples, padronizada e segura para ambientes de desenvolvimento até produção.
</p>

<p align="center">

[![GitHub release (latest SemVer)](https://img.shields.io/github/v/release/terraform-magalu-cloud/terraform-mgc-lbaas?style=for-the-badge&sort=semver)](https://github.com/terraform-magalu-cloud/terraform-mgc-lbaas/releases)
[![Terraform Tests](https://img.shields.io/github/actions/workflow/status/terraform-magalu-cloud/terraform-mgc-lbaas/test.yaml?branch=main&label=Terraform%20Tests&style=for-the-badge)](https://github.com/terraform-magalu-cloud/terraform-mgc-lbaas/actions/workflows/test.yaml)
[![Pre-commit](https://img.shields.io/github/actions/workflow/status/terraform-magalu-cloud/terraform-mgc-lbaas/pre-commit.yaml?branch=main&label=Pre-commit&style=for-the-badge)](https://github.com/terraform-magalu-cloud/terraform-mgc-lbaas/actions/workflows/pre-commit.yaml)
[![Terraform Registry](https://img.shields.io/badge/Terraform%20Registry-lbaas%2Fmgc-7B42BC?style=for-the-badge&logo=terraform)](https://registry.terraform.io/modules/terraform-magalu-cloud/lbaas/mgc/latest)
[![MGC Provider](https://img.shields.io/badge/MGC%20Provider-%3E%3D%200.56.0-blue?style=for-the-badge)](https://registry.terraform.io/providers/MagaluCloud/mgc/0.56.0)
[![License](https://img.shields.io/github/license/terraform-magalu-cloud/terraform-mgc-lbaas?style=for-the-badge)](./LICENSE)

</p>

---

## 📌 Visão Geral

O **`terraform-mgc-lbaas`** foi desenvolvido para permitir que qualquer engenheiro — do júnior ao sênior — consiga provisionar, modificar e destruir balanceadores de carga na Magalu Cloud sem atrito e sem riscos de *breaking changes*.

### ✨ Principais Benefícios

- **Simplicidade com Poder**: Valores padrão inteligentes para iniciar com poucas linhas de código, mantendo flexibilidade total para arquiteturas corporativas complexas.
- **Ciclo de Vida Seguro**: Variável `create = bool` e tratamento resiliente de outputs (`try(...)`) garantem que o recurso possa ser ativado, desativado ou destruído sem quebrar referências em módulos dependentes.
- **Suporte Completo ao LBaaS Layer 7 (Proxy)**:
  - Visibilidade interna (`internal`) ou externa (`external` com IP público).
  - Grupos de backends com balanceamento `round_robin` e destinos `raw` (IPs) ou `instance` (NIC IDs).
  - Health checks HTTP/TCP com caminhos, portas, intervalos, thresholds e timeouts configuráveis.
  - Terminação de criptografia SSL/TLS em portas seguras (protocolo `tls` na porta 443).
  - Regras de controle de acesso (ACL) com ações `ALLOW` e `DENY` por CIDR e ethertype (`IPv4`/`IPv6`).
- **Qualidade Garantida**: Integrado com pre-commit, validações tflint, framework de testes nativo do Terraform 1.6+ e automação de release com notificações no Telegram.

---

## 📐 Arquitetura

```mermaid
flowchart LR
    subgraph Internet / VPC
        Client[Tráfego de Clientes]
    end

    subgraph Magalu Cloud LBaaS
        VIP["Public IP / Internal VIP"]
        ACL{"ACL Filtering<br/>(IPv4 / ALLOW / DENY)"}
        L_TLS["Listener TLS (443)<br/>TLS Termination"]
        L_TCP["Listener TCP (80)<br/>HTTP Traffic"]
        HC["Health Check Probes<br/>(/healthz)"]
        Backend["Backend Pool<br/>(round_robin)"]
    end

    subgraph Targets / Instâncias
        VM1["Target 1 (10.0.1.10:8080)"]
        VM2["Target 2 (10.0.1.11:8080)"]
    end

    Client --> VIP
    VIP --> ACL
    ACL -->|Permitido| L_TLS & L_TCP
    L_TLS --> Backend
    L_TCP --> Backend
    HC -.->|Monitora Saúde| VM1 & VM2
    Backend -->|Distribui Carga| VM1 & VM2
```

---

## 🚀 Como Usar (Quickstart)

### 1. Exemplo Básico (Load Balancer Interno)

Ideal para comunicação privada entre microsserviços dentro da sua VPC:

```hcl
module "lbaas" {
  source = "terraform-magalu-cloud/lbaas/mgc"

  name        = "app-internal-lb"
  description = "Load balancer interno para microsserviços"
  visibility  = "internal"
  vpc_id      = "seu-vpc-id"

  backends = [
    {
      name              = "app-backend"
      balance_algorithm = "round_robin"
      targets_type      = "raw"
      targets = [
        {
          ip_address = "10.0.1.10"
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
      backend_name = "app-backend"
    }
  ]
}
```

### 2. Exemplos Disponíveis no Repositório

Para visualizar implementações completas com infraestrutura pronta para clonar e rodar:
- **[Exemplo Padrão (Simples)](examples/default/)**: Load Balancer interno HTTP direto.
- **[Exemplo Completo](examples/complete/)**: Load Balancer externo com IP público, Health Check HTTP `/healthz`, terminação SSL/TLS na porta 443 e regras de ACL.

---

## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_mgc"></a> [mgc](#requirement\_mgc) | >= 0.56.0, < 1.0.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_mgc"></a> [mgc](#provider\_mgc) | 0.56.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [mgc_lbaas_network.this](https://registry.terraform.io/providers/MagaluCloud/mgc/latest/docs/resources/lbaas_network) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_acls"></a> [acls](#input\_acls) | List of Access Control List (ACL) rules to filter traffic. Each ACL supports:<br>- name (string, required): Name of the ACL rule.<br>- action (string, required): 'ALLOW' or 'DENY'.<br>- ethertype (string, required): 'IPv4' or 'IPv6'.<br>- protocol (string, optional): 'tcp' or 'udp'.<br>- remote\_ip\_prefix (string, optional): Source IP CIDR notation (e.g. '192.0.2.0/24'). | `any` | `[]` | no |
| <a name="input_backends"></a> [backends](#input\_backends) | List of backend configuration blocks. Each backend supports:<br>- name (string, required): Unique identifier for the backend.<br>- description (string, optional): Description of the backend.<br>- balance\_algorithm (string, optional): Balancing algorithm (e.g. 'round\_robin').<br>- targets\_type (string, optional): Target type, either 'raw' (IP addresses) or 'instance' (nic\_id).<br>- panic\_threshold (number, optional): Percentage threshold to enter panic routing mode.<br>- close\_connections\_on\_host\_health\_failure (bool, optional): Close active connections when a target fails health checks.<br>- health\_check\_name (string, optional): Name of the health check to associate.<br>- targets (list(object), optional): List of targets with ip\_address (for 'raw') or nic\_id (for 'instance'), and port. | `any` | `[]` | no |
| <a name="input_create"></a> [create](#input\_create) | Controls whether the LBaaS network resource should be created. Useful for toggling creation or safely destroying without breaking references. | `bool` | `true` | no |
| <a name="input_description"></a> [description](#input\_description) | An optional description explaining the purpose of the load balancer. | `string` | `null` | no |
| <a name="input_health_checks"></a> [health\_checks](#input\_health\_checks) | List of health check configuration blocks. Each health check supports:<br>- name (string, required): Unique identifier for the health check.<br>- protocol (string, required): Protocol to test ('http', 'tcp').<br>- port (number, required): Port on the target to probe.<br>- path (string, optional): HTTP path for probe (e.g. '/healthz').<br>- interval\_seconds (number, optional): Probe interval in seconds.<br>- timeout\_seconds (number, optional): Probe timeout in seconds.<br>- initial\_delay\_seconds (number, optional): Initial delay in seconds before starting probes.<br>- healthy\_status\_code (number, optional): Expected HTTP status code (e.g. 200).<br>- healthy\_threshold\_count (number, optional): Consecutive successes before marking healthy.<br>- unhealthy\_threshold\_count (number, optional): Consecutive failures before marking unhealthy. | `any` | `[]` | no |
| <a name="input_listeners"></a> [listeners](#input\_listeners) | List of listener configuration blocks. Each listener supports:<br>- name (string, required): Unique identifier for the listener.<br>- protocol (string, required): Protocol used by the listener. Allowed values: 'tcp' (for HTTP/TCP) or 'tls' (for HTTPS/TLS).<br>- port (number, required): Port number on which the load balancer listens.<br>- backend\_name (string, required): Name of the associated backend pool.<br>- tls\_certificate\_name (string, optional): Name of the associated TLS certificate for SSL/TLS termination. | `any` | `[]` | no |
| <a name="input_name"></a> [name](#input\_name) | The name of the load balancer. Must be unique within the VPC. | `string` | `""` | no |
| <a name="input_public_ip_id"></a> [public\_ip\_id](#input\_public\_ip\_id) | The identifier of the public IP address to associate with the load balancer. Required when visibility is 'external'. | `string` | `null` | no |
| <a name="input_subnetpool_id"></a> [subnetpool\_id](#input\_subnetpool\_id) | The identifier of the Subnet Pool to allocate the load balancer VIP/interfaces. If null, the tenant's default subnet pool is used. | `string` | `null` | no |
| <a name="input_tls_certificates"></a> [tls\_certificates](#input\_tls\_certificates) | List of TLS certificate configuration blocks for SSL/TLS termination. Each item supports:<br>- name (string, required): Unique identifier for the TLS certificate.<br>- certificate (string, required): PEM-encoded certificate chain.<br>- private\_key (string, required): PEM-encoded private key. | `any` | `[]` | no |
| <a name="input_type"></a> [type](#input\_type) | The type of load balancer. Magalu Cloud currently supports 'proxy' (Layer 7). | `string` | `"proxy"` | no |
| <a name="input_visibility"></a> [visibility](#input\_visibility) | Visibility of the load balancer. Options are 'internal' (private within VPC) or 'external' (public internet-facing, requires public\_ip\_id). | `string` | `"internal"` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | The identifier of the VPC where the load balancer will be deployed. | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_acls"></a> [acls](#output\_acls) | The Access Control Lists (ACLs) configured on the load balancer. |
| <a name="output_backends"></a> [backends](#output\_backends) | The backend pool configurations defined for the load balancer. |
| <a name="output_description"></a> [description](#output\_description) | The description of the load balancer. |
| <a name="output_health_checks"></a> [health\_checks](#output\_health\_checks) | The health checks configured on the load balancer. |
| <a name="output_id"></a> [id](#output\_id) | The ID of the Load Balancer as a Service (LBaaS) network resource. |
| <a name="output_listeners"></a> [listeners](#output\_listeners) | The listener configurations defined for the load balancer. |
| <a name="output_name"></a> [name](#output\_name) | The name of the load balancer. |
| <a name="output_public_ip_id"></a> [public\_ip\_id](#output\_public\_ip\_id) | The identifier of the public IP attached to the load balancer, if external. |
| <a name="output_raw"></a> [raw](#output\_raw) | The full load balancer resource object, exposing all underlying provider attributes. |
| <a name="output_subnetpool_id"></a> [subnetpool\_id](#output\_subnetpool\_id) | The identifier of the Subnet Pool associated with the load balancer. |
| <a name="output_tls_certificates"></a> [tls\_certificates](#output\_tls\_certificates) | The TLS certificates associated with the load balancer. |
| <a name="output_type"></a> [type](#output\_type) | The type of the load balancer (e.g. proxy). |
| <a name="output_visibility"></a> [visibility](#output\_visibility) | The network visibility of the load balancer ('internal' or 'external'). |
| <a name="output_vpc_id"></a> [vpc\_id](#output\_vpc\_id) | The identifier of the VPC where the load balancer is deployed. |

---

## 🧪 Testes Automatizados

Este módulo inclui uma suíte completa de testes utilizando o **Terraform Test Framework Nativo** (Terraform 1.6+). Os testes verificam a consistência das variáveis, criação condicional (`create = false`) e planos sintéticos de execução sem a necessidade de gastar recursos na nuvem.

Para rodar os testes localmente:

```bash
# Executa os testes usando a fase de planejamento (mock)
terraform test
```

Consulte a pasta [`tests/`](tests/) para mais detalhes sobre os cenários cobertos.

---

## 🤖 CI/CD & Notificações via Telegram

O repositório está configurado com workflows automatizados no GitHub Actions:
- **Pre-commit**: Executa formatação, linters e validações de esquema em todos os Pull Requests.
- **Test**: Executa `terraform fmt`, `terraform validate` e `terraform test` em todas as alterações.
- **Release**: Publicação automática baseada em [Conventional Commits](https://www.conventionalcommits.org/) utilizando `@semantic-release`.
- **Telegram Notification**: Envia alertas formatados em HTML no Telegram com as notas de release e link do Terraform Registry (`.github/workflows/telegram.yaml`).
- **Gemini Code Assist Review**: Revisão automatizada de Pull Requests com Gemini Code Assist (`.github/workflows/gemini-code-assist.yaml`).

### Configuração das Secrets para Notificação Telegram
No GitHub (`Settings > Secrets and variables > Actions`):
- `TELEGRAM_TOKEN`: Token obtido via [@BotFather](https://t.me/BotFather).
- `TELEGRAM_TO`: ID do chat ou canal para recebimento das notificações.

---

## 🤝 Como Contribuir

Contribuições da comunidade são muito bem-vindas!
1. Crie uma branch com o padrão Conventional Commits (`feat:`, `fix:`, `chore:`).
2. Certifique-se de que o pre-commit esteja passando: `make pre-commit`.
3. Abra um Pull Request e acompanhe os checks automatizados.

Para saber mais, acesse o guia oficial:
[terraform-magalu-cloud/how-can-help](https://github.com/terraform-magalu-cloud/how-can-help)

---

## 📄 Licença

Distribuído sob a licença Apache 2.0. Consulte o arquivo [LICENSE](LICENSE) para obter mais informações.
