output "identity_provider_alias" {
  description = "Alias of the 23Pass OIDC Identity Provider in Keycloak."
  value       = keycloak_oidc_identity_provider.pass23.alias
}

output "keycloak_broker_redirect_uri" {
  description = "Keycloak broker callback URI to register on your 23Pass OIDC client (null if keycloak_base_url was not supplied)."
  value       = local.broker_redirect_uri
}

output "pass23_setup_summary" {
  description = "Summary of the configured 23Pass upstream OIDC broker endpoints and imported assurance claim mappers."
  value = {
    realm_id                     = var.realm_id
    identity_provider_alias      = keycloak_oidc_identity_provider.pass23.alias
    keycloak_broker_redirect_uri = local.broker_redirect_uri
    pass23_client_id             = var.pass23_client_id
    pass23_auth_origin           = var.pass23_auth_origin
    discovery_url                = local.discovery_url
    authorization_url            = local.authorization_url
    token_url                    = local.token_url
    user_info_url                = local.user_info_url
    jwks_url                     = local.jwks_url
    default_scopes               = var.default_scopes
    sync_mode                    = var.sync_mode
    imported_claims              = { for k, v in var.claim_attribute_mappings : k => v.user_attribute }
  }
}
