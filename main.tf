module "keycloak_sso" {
  source = "./modules/keycloak-sso"
  count  = var.enable_keycloak_sso ? 1 : 0

  realm_id                       = var.realm_id
  org_slug                       = var.sso_org_slug
  display_name                   = var.sso_display_name
  client_id                      = var.sso_client_id
  protocol                       = var.sso_protocol
  pass23_app_origin              = var.sso_pass23_app_origin
  oidc_groups_claim_name         = var.sso_oidc_groups_claim_name
  saml_groups_attribute_name     = var.sso_saml_groups_attribute_name
  saml_client_signature_required = var.sso_saml_client_signature_required
  create_rbac_groups             = var.sso_create_rbac_groups
  rbac_group_parent_id           = var.sso_rbac_group_parent_id
}

module "keycloak_oidc_broker" {
  source = "./modules/keycloak-oidc-broker"
  count  = var.enable_keycloak_oidc_broker ? 1 : 0

  realm_id                      = var.realm_id
  keycloak_base_url             = var.keycloak_base_url
  alias                         = var.broker_alias
  display_name                  = var.broker_display_name
  enabled                       = var.broker_enabled
  pass23_auth_origin            = var.broker_pass23_auth_origin
  pass23_client_id              = var.broker_pass23_client_id
  pass23_client_secret          = var.broker_pass23_client_secret
  default_scopes                = var.broker_default_scopes
  sync_mode                     = var.broker_sync_mode
  store_token                   = var.broker_store_token
  trust_email                   = var.broker_trust_email
  hide_on_login_page            = var.broker_hide_on_login_page
  first_broker_login_flow_alias = var.broker_first_broker_login_flow_alias
  post_broker_login_flow_alias  = var.broker_post_broker_login_flow_alias
  claim_attribute_mappings      = var.broker_claim_attribute_mappings
  extra_config                  = var.broker_extra_config
}
