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

variable "pass23_org_slug" {
  type        = string
  description = "23Pass organisation slug."
}

variable "protocol" {
  type        = string
  default     = "oidc"
  description = "Enterprise SSO protocol: \"oidc\" or \"saml\"."
}

module "keycloak_sso" {
  source = "../../modules/keycloak-sso"

  realm_id           = var.realm_id
  org_slug           = var.pass23_org_slug
  protocol           = var.protocol
  create_rbac_groups = true
}

output "client_id" {
  description = "Keycloak client_id (or SAML SP Entity ID) to configure in 23Pass Enterprise SSO."
  value       = module.keycloak_sso.client_id
}

output "client_secret" {
  description = "OIDC client secret (null in SAML mode)."
  sensitive   = true
  value       = module.keycloak_sso.client_secret
}

output "rbac_group_ids" {
  description = "Created 23Pass, 23Verify, and 23Vault RBAC group IDs."
  value       = module.keycloak_sso.rbac_group_ids
}

output "pass23_sso_endpoints" {
  description = "Configured 23Pass SSO and SCIM 2.0 endpoints."
  value       = module.keycloak_sso.pass23_sso_endpoints
}
