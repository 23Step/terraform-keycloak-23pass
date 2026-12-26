locals {
  discovery_url          = "${var.pass23_auth_origin}/.well-known/openid-configuration"
  authorization_url      = "${var.pass23_auth_origin}/oidc/authorize"
  token_url              = "${var.pass23_auth_origin}/oidc/token"
  user_info_url          = "${var.pass23_auth_origin}/oidc/userinfo"
  jwks_url               = "${var.pass23_auth_origin}/.well-known/oidc-jwks.json"
  broker_redirect_uri    = var.keycloak_base_url != null ? "${trimsuffix(var.keycloak_base_url, "/")}/realms/${var.realm_id}/broker/${var.alias}/endpoint" : null
  effective_extra_config = merge({ "pkceEnabled" = "true", "pkceMethod" = "S256" }, var.extra_config)
}

resource "keycloak_oidc_identity_provider" "pass23" {
  realm                         = var.realm_id
  alias                         = var.alias
  display_name                  = var.display_name
  enabled                       = var.enabled
  authorization_url             = local.authorization_url
  token_url                     = local.token_url
  user_info_url                 = local.user_info_url
  jwks_url                      = local.jwks_url
  issuer                        = var.pass23_auth_origin
  validate_signature            = true
  client_id                     = var.pass23_client_id
  client_secret                 = var.pass23_client_secret
  default_scopes                = var.default_scopes
  sync_mode                     = var.sync_mode
  store_token                   = var.store_token
  trust_email                   = var.trust_email
  hide_on_login_page            = var.hide_on_login_page
  first_broker_login_flow_alias = var.first_broker_login_flow_alias
  post_broker_login_flow_alias  = var.post_broker_login_flow_alias
  extra_config                  = local.effective_extra_config
}

resource "keycloak_attribute_importer_identity_provider_mapper" "claims" {
  for_each = var.claim_attribute_mappings

  realm                   = var.realm_id
  name                    = "23pass-${each.key}"
  identity_provider_alias = keycloak_oidc_identity_provider.pass23.alias
  claim_name              = each.value.claim_name
  user_attribute          = each.value.user_attribute

  extra_config = {
    syncMode = "INHERIT"
  }
}
