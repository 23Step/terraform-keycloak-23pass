module "pass23_keycloak" {
  source = "../.."

  realm_id          = var.realm_id
  keycloak_base_url = var.keycloak_url

  # 1. Enterprise Dashboard SSO (OIDC + PKCE S256) + all 9 RBAC groups
  enable_keycloak_sso    = true
  sso_org_slug           = var.pass23_org_slug
  sso_protocol           = "oidc"
  sso_create_rbac_groups = true

  # 2. Upstream 23Pass OIDC 3FA Broker + assurance claim mappers
  enable_keycloak_oidc_broker = true
  broker_alias                = "23pass"
  broker_display_name         = "23Pass Verified 3FA"
  broker_pass23_client_id     = var.pass23_oidc_client_id
  broker_pass23_client_secret = var.pass23_oidc_client_secret
}
