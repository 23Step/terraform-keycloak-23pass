# ---------------------------------------------------------------------------
# Feature Toggles
# ---------------------------------------------------------------------------

variable "enable_keycloak_sso" {
  type        = bool
  default     = true
  description = "Provision a Keycloak OIDC or SAML 2.0 client and optional 15 RBAC groups for 23Pass, 23Verify, and 23Vault Dashboard SSO."
}

variable "enable_keycloak_oidc_broker" {
  type        = bool
  default     = false
  description = "Provision 23Pass as an upstream OIDC Identity Provider broker in Keycloak with assurance claim attribute mappers."
}

# ---------------------------------------------------------------------------
# Shared Realm Inputs
# ---------------------------------------------------------------------------

variable "realm_id" {
  type        = string
  nullable    = false
  description = "Target Keycloak realm ID (name)."
}

variable "keycloak_base_url" {
  type        = string
  default     = null
  description = "Optional public HTTPS base URL of your Keycloak server (for example, \"https://idp.acme.com.au\") used to compute broker redirect URIs."
}

# ---------------------------------------------------------------------------
# Keycloak Dashboard SSO Inputs (used when enable_keycloak_sso = true)
# ---------------------------------------------------------------------------

variable "sso_org_slug" {
  type        = string
  default     = null
  description = "23Pass organisation slug (required when enable_keycloak_sso = true)."
}

variable "sso_display_name" {
  type        = string
  default     = null
  description = "Optional display name for the 23Pass Keycloak client. Defaults to \"23Pass (<sso_org_slug>)\"."
}

variable "sso_client_id" {
  type        = string
  default     = null
  description = "Optional OIDC client_id override (defaults to \"23pass-<sso_org_slug>\"). Ignored in SAML mode where client_id must equal the 23Pass SP Entity ID."
}

variable "sso_protocol" {
  type        = string
  default     = "oidc"
  description = "Enterprise SSO protocol: \"oidc\" (recommended) or \"saml\"."
}

variable "sso_pass23_app_origin" {
  type        = string
  default     = "https://app.23pass.com.au"
  description = "Canonical origin URL of the 23Pass Dashboard."
}

variable "sso_oidc_groups_claim_name" {
  type        = string
  default     = "groups"
  description = "OIDC token claim name for Keycloak group memberships."
}

variable "sso_saml_groups_attribute_name" {
  type        = string
  default     = "groups"
  description = "SAML assertion attribute name for Keycloak group memberships."
}

variable "sso_saml_client_signature_required" {
  type        = bool
  default     = false
  description = "Require signed SAML AuthnRequests from 23Pass (leave false unless SP request signing is configured)."
}

variable "sso_create_rbac_groups" {
  type        = bool
  default     = true
  description = "Create all 15 canonical 23Pass, 23Verify, and 23Vault RBAC groups in the Keycloak realm."
}

variable "sso_rbac_group_parent_id" {
  type        = string
  default     = null
  description = "Optional parent Keycloak group ID under which the 15 RBAC groups are nested."
}

# ---------------------------------------------------------------------------
# Keycloak Upstream OIDC Broker Inputs (used when enable_keycloak_oidc_broker = true)
# ---------------------------------------------------------------------------

variable "broker_alias" {
  type        = string
  default     = "23pass"
  description = "Keycloak Identity Provider alias for 23Pass."
}

variable "broker_display_name" {
  type        = string
  default     = "23Pass Verified 3FA"
  description = "Display name shown on the Keycloak login screen for the 23Pass broker."
}

variable "broker_enabled" {
  type        = bool
  default     = true
  description = "Enable the 23Pass Identity Provider in Keycloak."
}

variable "broker_pass23_auth_origin" {
  type        = string
  default     = "https://auth.23pass.com"
  description = "Canonical origin URL of the 23Pass OIDC Provider."
}

variable "broker_pass23_client_id" {
  type        = string
  default     = null
  description = "23Pass OIDC Provider client_id (required when enable_keycloak_oidc_broker = true)."
}

variable "broker_pass23_client_secret" {
  type        = string
  default     = null
  sensitive   = true
  description = "23Pass OIDC Provider client_secret (required when enable_keycloak_oidc_broker = true)."
}

variable "broker_default_scopes" {
  type        = string
  default     = "openid profile pass23:assurance"
  description = "Space-delimited OIDC scopes requested by Keycloak from 23Pass."
}

variable "broker_sync_mode" {
  type        = string
  default     = "FORCE"
  description = "Keycloak Identity Provider sync mode (\"IMPORT\", \"LEGACY\", or \"FORCE\")."
}

variable "broker_store_token" {
  type        = bool
  default     = false
  description = "Store upstream 23Pass tokens in Keycloak (defaults to false for minimal token retention)."
}

variable "broker_trust_email" {
  type        = bool
  default     = false
  description = "Skip Keycloak email verification for brokered 23Pass users."
}

variable "broker_hide_on_login_page" {
  type        = bool
  default     = false
  description = "Hide the 23Pass Identity Provider button on the Keycloak login page."
}

variable "broker_first_broker_login_flow_alias" {
  type        = string
  default     = null
  description = "Optional custom Keycloak authentication flow alias executed on first brokered login."
}

variable "broker_post_broker_login_flow_alias" {
  type        = string
  default     = null
  description = "Optional custom Keycloak authentication flow alias executed after every brokered login."
}

variable "broker_claim_attribute_mappings" {
  type = map(object({
    claim_name     = string
    user_attribute = string
  }))
  default = {
    kyc_strength = {
      claim_name     = "kyc_strength"
      user_attribute = "pass23_kyc_strength"
    }
    kyc_lane = {
      claim_name     = "kyc_lane"
      user_attribute = "pass23_kyc_lane"
    }
    country = {
      claim_name     = "country"
      user_attribute = "pass23_country"
    }
    hardware_key_verified = {
      claim_name     = "hardware_key_verified"
      user_attribute = "pass23_hardware_key_verified"
    }
  }
  description = "Map of 23Pass OIDC claims imported into Keycloak user attributes via keycloak_attribute_importer_identity_provider_mapper."
}

variable "broker_extra_config" {
  type        = map(string)
  default     = {}
  description = "Optional extra Keycloak Identity Provider configuration entries merged with PKCE S256 defaults."
}
