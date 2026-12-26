terraform {
  required_version = ">= 1.6.0"

  required_providers {
    keycloak = {
      source  = "keycloak/keycloak"
      version = ">= 5.0.0, < 6.0.0"
    }
  }
}

provider "keycloak" {
  url           = var.keycloak_url
  client_id     = var.keycloak_admin_client_id
  client_secret = var.keycloak_admin_client_secret
  realm         = "master"
}

variable "keycloak_url" {
  type        = string
  description = "Base HTTPS URL of your Keycloak server."
}

variable "keycloak_admin_client_id" {
  type        = string
  description = "Keycloak admin service-account client_id."
}

variable "keycloak_admin_client_secret" {
  type        = string
  sensitive   = true
  description = "Keycloak admin service-account client_secret."
}

variable "realm_id" {
  type        = string
  description = "Target Keycloak realm ID."
}

variable "pass23_oidc_client_id" {
  type        = string
  description = "23Pass OIDC 3FA Provider client_id."
}

variable "pass23_oidc_client_secret" {
  type        = string
  sensitive   = true
  description = "23Pass OIDC 3FA Provider client_secret."
}

module "keycloak_oidc_broker" {
  source = "../../modules/keycloak-oidc-broker"

  realm_id             = var.realm_id
  keycloak_base_url    = var.keycloak_url
  pass23_client_id     = var.pass23_oidc_client_id
  pass23_client_secret = var.pass23_oidc_client_secret
}

output "pass23_setup_summary" {
  description = "Register keycloak_broker_redirect_uri in your 23Pass Dashboard OIDC client."
  value       = module.keycloak_oidc_broker.pass23_setup_summary
}
