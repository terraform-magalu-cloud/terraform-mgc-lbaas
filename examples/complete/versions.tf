terraform {
  required_version = ">= 1.5.0"

  required_providers {
    mgc = {
      source  = "MagaluCloud/mgc"
      version = ">= 0.56.0, < 1.0.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = ">= 4.0.0"
    }
  }
}

provider "mgc" {
  region  = var.region
  api_key = var.api_key
}
