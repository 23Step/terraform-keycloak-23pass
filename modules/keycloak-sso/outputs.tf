output "client_uuid" {
  description = "Internal Keycloak UUID of the created OIDC or SAML client."
  value       = var.protocol == "oidc" ? keycloak_openid_client.sso[0].id : keycloak_saml_client.sso[0].id
}

output "client_id" {
  description = "Client ID (OIDC client_id or SAML SP Entity ID) of the created Keycloak client."
  value       = var.protocol == "oidc" ? keycloak_openid_client.sso[0].client_id : keycloak_saml_client.sso[0].client_id
}

output "client_secret" {
  description = "OIDC client secret to paste into 23Pass Dashboard -> Enterprise SSO (null when protocol = \"saml\")."
  sensitive   = true
  value       = var.protocol == "oidc" ? keycloak_openid_client.sso[0].client_secret : null
}

output "rbac_group_ids" {
  description = "Map of standard 23Pass, 23Verify, and 23Vault RBAC group names to their Keycloak group IDs."
  value       = { for _, g in keycloak_group.rbac : g.name => g.id }
}

output "pass23_sso_endpoints" {
  description = "23Pass SSO and SCIM 2.0 endpoints configured for this organisation."
  value = {
    protocol              = var.protocol
    direct_sso_url        = local.direct_sso_url
    oidc_redirect_uri     = local.oidc_redirect_uri
    oidc_post_logout_uri  = local.logout_url
    oidc_initiate_uri     = local.oidc_initiate_uri
    saml_entity_id        = local.saml_entity_id
    saml_acs_url          = local.saml_acs_url
    saml_metadata_url     = local.saml_entity_id
    saml_start_url        = local.saml_start_url
    scim_base_url         = local.scim_base_url
    oidc_groups_claim     = var.oidc_groups_claim_name
    saml_groups_attribute = var.saml_groups_attribute_name
  }
}
