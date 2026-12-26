output "keycloak_sso" {
  description = "Outputs from the keycloak-sso submodule (null when enable_keycloak_sso = false)."
  value = var.enable_keycloak_sso ? {
    client_uuid          = module.keycloak_sso[0].client_uuid
    client_id            = module.keycloak_sso[0].client_id
    rbac_group_ids       = module.keycloak_sso[0].rbac_group_ids
    pass23_sso_endpoints = module.keycloak_sso[0].pass23_sso_endpoints
  } : null
}

output "keycloak_sso_client_secret" {
  description = "OIDC client secret for the 23Pass Dashboard SSO client (sensitive; null when enable_keycloak_sso = false or protocol = \"saml\")."
  sensitive   = true
  value       = var.enable_keycloak_sso ? module.keycloak_sso[0].client_secret : null
}

output "keycloak_oidc_broker" {
  description = "Outputs from the keycloak-oidc-broker submodule (null when enable_keycloak_oidc_broker = false)."
  value = var.enable_keycloak_oidc_broker ? {
    identity_provider_alias      = module.keycloak_oidc_broker[0].identity_provider_alias
    keycloak_broker_redirect_uri = module.keycloak_oidc_broker[0].keycloak_broker_redirect_uri
    pass23_setup_summary         = module.keycloak_oidc_broker[0].pass23_setup_summary
  } : null
}
