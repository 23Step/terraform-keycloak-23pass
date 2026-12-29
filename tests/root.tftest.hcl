mock_provider "keycloak" {}

run "root_disabled_defaults" {
  command = apply

  variables {
    realm_id                    = "corporate"
    enable_keycloak_sso         = false
    enable_keycloak_oidc_broker = false
  }

  assert {
    condition     = output.keycloak_sso == null
    error_message = "Expected keycloak_sso output to be null when enable_keycloak_sso = false."
  }

  assert {
    condition     = output.keycloak_sso_client_secret == null
    error_message = "Expected keycloak_sso_client_secret output to be null when enable_keycloak_sso = false."
  }

  assert {
    condition     = output.keycloak_oidc_broker == null
    error_message = "Expected keycloak_oidc_broker output to be null when enable_keycloak_oidc_broker = false."
  }
}

run "root_combined_oidc_sso_and_broker" {
  command = apply

  variables {
    realm_id                    = "corporate"
    keycloak_base_url           = "https://idp.acme.com.au"
    enable_keycloak_sso         = true
    sso_org_slug                = "acme-au"
    sso_protocol                = "oidc"
    sso_create_rbac_groups      = true
    enable_keycloak_oidc_broker = true
    broker_pass23_client_id     = "pass23-broker-client-id"
    broker_pass23_client_secret = "pass23-broker-client-secret"
  }

  assert {
    condition     = output.keycloak_sso != null
    error_message = "Expected keycloak_sso output to be populated when enable_keycloak_sso = true."
  }

  assert {
    condition     = output.keycloak_sso.client_id == "23pass-acme-au"
    error_message = "Expected default OIDC client_id to be 23pass-acme-au."
  }

  assert {
    condition     = length(output.keycloak_sso.rbac_group_ids) == 15
    error_message = "Expected all 15 RBAC groups to be created by default."
  }

  assert {
    condition     = output.keycloak_sso.pass23_sso_endpoints.oidc_redirect_uri == "https://app.23pass.com.au/api/auth/dashboard/sso/oidc/callback"
    error_message = "Expected exact 23Pass OIDC redirect URI."
  }

  assert {
    condition     = output.keycloak_oidc_broker != null
    error_message = "Expected keycloak_oidc_broker output to be populated when enable_keycloak_oidc_broker = true."
  }

  assert {
    condition     = output.keycloak_oidc_broker.identity_provider_alias == "23pass"
    error_message = "Expected default broker alias to be 23pass."
  }

  assert {
    condition     = output.keycloak_oidc_broker.keycloak_broker_redirect_uri == "https://idp.acme.com.au/realms/corporate/broker/23pass/endpoint"
    error_message = "Expected computed broker redirect URI to match Keycloak broker endpoint."
  }
}
