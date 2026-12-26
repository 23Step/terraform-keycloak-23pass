variable "realm_id" {
  type        = string
  nullable    = false
  description = "Target Keycloak realm ID (name)."

  validation {
    condition     = length(trimspace(var.realm_id)) > 0
    error_message = "realm_id must not be empty."
  }
}

variable "keycloak_base_url" {
  type        = string
  default     = null
  description = "Optional public HTTPS base URL of your Keycloak server (for example, \"https://idp.acme.com.au\") used to compute keycloak_broker_redirect_uri."

  validation {
    condition     = var.keycloak_base_url == null || can(regex("^https://", var.keycloak_base_url))
    error_message = "keycloak_base_url must be a valid HTTPS URL when specified."
  }
}

variable "alias" {
  type        = string
  default     = "23pass"
  description = "Keycloak Identity Provider alias (appears in the broker callback URL /realms/<realm>/broker/<alias>/endpoint)."

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9_-]{0,63}$", var.alias))
    error_message = "alias must be lowercase alphanumeric with hyphens or underscores (1 to 64 characters)."
  }
}

variable "display_name" {
  type        = string
  default     = "23Pass Verified 3FA"
  description = "Display name shown on the Keycloak login page."
}

variable "enabled" {
  type        = bool
  default     = true
  description = "Enable the 23Pass OIDC Identity Provider in Keycloak."
}

variable "pass23_auth_origin" {
  type        = string
  default     = "https://auth.23pass.com"
  description = "Canonical HTTPS origin URL of the 23Pass OIDC Provider (no trailing slash)."

  validation {
    condition     = can(regex("^https://[^/]+$", var.pass23_auth_origin))
    error_message = "pass23_auth_origin must be an HTTPS origin without a trailing slash (for example, https://auth.23pass.com)."
  }
}

variable "pass23_client_id" {
  type        = string
  nullable    = false
  description = "23Pass OIDC Provider client_id (created in 23Pass Dashboard -> OIDC 3FA Provider -> Keycloak)."

  validation {
    condition     = length(trimspace(var.pass23_client_id)) > 0
    error_message = "pass23_client_id must not be empty."
  }
}

variable "pass23_client_secret" {
  type        = string
  nullable    = false
  sensitive   = true
  description = "23Pass OIDC Provider client_secret used by Keycloak for back-channel token exchange."

  validation {
    condition     = length(trimspace(var.pass23_client_secret)) > 0
    error_message = "pass23_client_secret must not be empty."
  }
}

variable "default_scopes" {
  type        = string
  default     = "openid profile pass23:assurance"
  description = "Space-delimited OIDC scopes requested from 23Pass (must include \"openid\")."

  validation {
    condition     = contains(split(" ", trimspace(var.default_scopes)), "openid")
    error_message = "default_scopes must include \"openid\"."
  }
}

variable "sync_mode" {
  type        = string
  default     = "FORCE"
  description = "Keycloak Identity Provider sync mode controlling when mappers update user attributes (\"IMPORT\", \"LEGACY\", or \"FORCE\")."

  validation {
    condition     = contains(["IMPORT", "LEGACY", "FORCE"], var.sync_mode)
    error_message = "sync_mode must be \"IMPORT\", \"LEGACY\", or \"FORCE\"."
  }
}

variable "store_token" {
  type        = bool
  default     = false
  description = "Store upstream 23Pass OIDC tokens inside Keycloak. Defaults to false for least-privilege token hygiene."
}

variable "trust_email" {
  type        = bool
  default     = false
  description = "Skip Keycloak email verification for accounts brokered via 23Pass."
}

variable "hide_on_login_page" {
  type        = bool
  default     = false
  description = "Hide the 23Pass Identity Provider button on the Keycloak login page (useful when invoked via kc_idp_hint or authenticator flows)."
}

variable "first_broker_login_flow_alias" {
  type        = string
  default     = null
  description = "Optional Keycloak authentication flow alias executed during first brokered login."
}

variable "post_broker_login_flow_alias" {
  type        = string
  default     = null
  description = "Optional Keycloak authentication flow alias executed after every brokered login."
}

variable "claim_attribute_mappings" {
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
  description = "23Pass OIDC claims imported onto Keycloak user profiles via keycloak_attribute_importer_identity_provider_mapper."
}

variable "extra_config" {
  type        = map(string)
  default     = {}
  description = "Optional additional Keycloak Identity Provider config keys merged on top of PKCE S256 defaults."
}
