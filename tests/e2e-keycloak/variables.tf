variable "keycloak_url" {
  type        = string
  default     = "http://127.0.0.1:8080"
  description = "Base URL of the ephemeral local Keycloak 26 test container."
}

variable "keycloak_admin_username" {
  type        = string
  default     = "admin"
  description = "Bootstrap admin username for the ephemeral Keycloak container."
}

variable "keycloak_admin_password" {
  type        = string
  sensitive   = true
  description = "Bootstrap admin password for the ephemeral Keycloak container."
}

variable "test_realm_name" {
  type        = string
  default     = "pass23-e2e"
  description = "Ephemeral Keycloak realm name created for live E2E verification."
}

variable "oidc_org_slug" {
  type        = string
  default     = "e2e-oidc"
  description = "23Pass organisation slug tested for OIDC Dashboard SSO."
}

variable "saml_org_slug" {
  type        = string
  default     = "e2e-saml"
  description = "23Pass organisation slug tested for SAML 2.0 Dashboard SSO."
}

variable "pass23_broker_client_id" {
  type        = string
  default     = "e2e-pass23-broker-client"
  description = "Synthetic 23Pass OIDC client ID for testing the Keycloak upstream broker."
}

variable "pass23_broker_client_secret" {
  type        = string
  sensitive   = true
  description = "Synthetic 23Pass OIDC client secret for testing the Keycloak upstream broker."
}
