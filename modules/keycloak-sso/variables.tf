variable "realm_id" {
  type        = string
  nullable    = false
  description = "Target Keycloak realm ID (name)."

  validation {
    condition     = length(trimspace(var.realm_id)) > 0
    error_message = "realm_id must not be empty."
  }
}

variable "org_slug" {
  type        = string
  nullable    = false
  description = "Your 23Pass organisation slug (found in 23Pass Dashboard -> Enterprise SSO)."

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{0,62}[a-z0-9]$", var.org_slug))
    error_message = "org_slug must be lowercase alphanumeric with hyphens (2 to 64 characters)."
  }
}

variable "display_name" {
  type        = string
  default     = null
  description = "Display name of the Keycloak client for 23Pass. Defaults to \"23Pass (<org_slug>)\"."
}

variable "client_id" {
  type        = string
  default     = null
  description = "Optional OIDC client_id override (defaults to \"23pass-<org_slug>\"). Ignored when protocol = \"saml\", where Keycloak client_id must match the 23Pass SP Entity ID."
}

variable "protocol" {
  type        = string
  default     = "oidc"
  description = "Enterprise SSO protocol: \"oidc\" (CONFIDENTIAL + PKCE S256) or \"saml\" (signed SAML 2.0 assertions with RSA_SHA256)."

  validation {
    condition     = contains(["oidc", "saml"], var.protocol)
    error_message = "protocol must be either \"oidc\" or \"saml\"."
  }
}

variable "pass23_app_origin" {
  type        = string
  default     = "https://app.23pass.com.au"
  description = "Canonical origin URL of the 23Pass Dashboard (no trailing slash)."

  validation {
    condition     = can(regex("^https://[^/]+$", var.pass23_app_origin))
    error_message = "pass23_app_origin must be an HTTPS origin without a trailing slash (for example, https://app.23pass.com.au)."
  }
}

variable "oidc_groups_claim_name" {
  type        = string
  default     = "groups"
  description = "OIDC token claim name emitted by keycloak_openid_group_membership_protocol_mapper."
}

variable "saml_groups_attribute_name" {
  type        = string
  default     = "groups"
  description = "SAML assertion attribute name emitted by the Keycloak SAML group membership mapper."
}

variable "saml_client_signature_required" {
  type        = bool
  default     = false
  description = "Require signed SAML AuthnRequests from 23Pass. Leave false for standard SP-initiated 23Pass SAML SSO."
}

variable "create_rbac_groups" {
  type        = bool
  default     = true
  description = "Create all 15 canonical 23Pass, 23Verify, and 23Vault RBAC groups in the target Keycloak realm."
}

variable "rbac_group_parent_id" {
  type        = string
  default     = null
  description = "Optional parent Keycloak group ID under which the 15 RBAC groups are nested."
}
