resource "keycloak_realm" "e2e" {
  realm   = var.test_realm_name
  enabled = true
}

module "pass23_oidc_and_broker" {
  source = "../.."

  realm_id                    = keycloak_realm.e2e.id
  keycloak_base_url           = "https://idp.e2e.23pass.test"
  enable_keycloak_sso         = true
  sso_org_slug                = var.oidc_org_slug
  sso_protocol                = "oidc"
  sso_create_rbac_groups      = true
  enable_keycloak_oidc_broker = true
  broker_pass23_client_id     = var.pass23_broker_client_id
  broker_pass23_client_secret = var.pass23_broker_client_secret
}

module "pass23_saml" {
  source = "../.."

  realm_id                    = keycloak_realm.e2e.id
  enable_keycloak_sso         = true
  sso_org_slug                = var.saml_org_slug
  sso_protocol                = "saml"
  sso_create_rbac_groups      = false
  enable_keycloak_oidc_broker = false
}
