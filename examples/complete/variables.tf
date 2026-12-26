variable "keycloak_url" {
  type        = string
  description = "Base HTTPS URL of your Keycloak server (for example, https://idp.acme.com.au)."
}

variable "keycloak_admin_realm" {
  type        = string
  default     = "master"
  description = "Realm used by the Terraform admin client."
}

variable "keycloak_admin_client_id" {
  type        = string
  description = "Keycloak admin service-account client_id used by the Terraform provider."
}

variable "keycloak_admin_client_secret" {
  type        = string
  sensitive   = true
  description = "Keycloak admin service-account client_secret used by the Terraform provider."
}

variable "realm_id" {
  type        = string
  description = "Target Keycloak realm where 23Pass SSO and the upstream OIDC broker will be provisioned."
}

variable "pass23_org_slug" {
  type        = string
  description = "23Pass organisation slug."
}

variable "pass23_oidc_client_id" {
  type        = string
  description = "23Pass OIDC 3FA Provider client_id (Keycloak preset)."
}

variable "pass23_oidc_client_secret" {
  type        = string
  sensitive   = true
  description = "23Pass OIDC 3FA Provider client_secret."
}
