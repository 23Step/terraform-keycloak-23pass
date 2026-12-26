mock_provider "keycloak" {}

run "keycloak_oidc_broker_defaults" {
  command = apply

  module {
    source = "./modules/keycloak-oidc-broker"
  }

  variables {
    realm_id             = "corporate"
    keycloak_base_url    = "https://idp.acme.com.au"
    pass23_client_id     = "pass23-client-test"
    pass23_client_secret = "pass23-secret-test"
  }

  assert {
    condition     = keycloak_oidc_identity_provider.pass23.alias == "23pass"
    error_message = "Expected default broker alias to be 23pass."
  }

  assert {
    condition     = keycloak_oidc_identity_provider.pass23.issuer == "https://auth.23pass.com"
    error_message = "Expected broker issuer to be https://auth.23pass.com."
  }

  assert {
    condition     = keycloak_oidc_identity_provider.pass23.authorization_url == "https://auth.23pass.com/oidc/authorize" && keycloak_oidc_identity_provider.pass23.token_url == "https://auth.23pass.com/oidc/token" && keycloak_oidc_identity_provider.pass23.user_info_url == "https://auth.23pass.com/oidc/userinfo" && keycloak_oidc_identity_provider.pass23.jwks_url == "https://auth.23pass.com/.well-known/oidc-jwks.json"
    error_message = "Expected all 23Pass OIDC endpoints to target https://auth.23pass.com."
  }

  assert {
    condition     = keycloak_oidc_identity_provider.pass23.validate_signature == true
    error_message = "Broker must enforce validate_signature = true."
  }

  assert {
    condition     = keycloak_oidc_identity_provider.pass23.store_token == false
    error_message = "Broker must default to store_token = false."
  }

  assert {
    condition     = keycloak_oidc_identity_provider.pass23.extra_config["pkceEnabled"] == "true" && keycloak_oidc_identity_provider.pass23.extra_config["pkceMethod"] == "S256"
    error_message = "Broker must enforce PKCE S256 in extra_config."
  }

  assert {
    condition     = keycloak_oidc_identity_provider.pass23.default_scopes == "openid profile pass23:assurance"
    error_message = "Broker must request openid profile pass23:assurance scopes."
  }

  assert {
    condition     = length(keycloak_attribute_importer_identity_provider_mapper.claims) == 4
    error_message = "Expected 4 default assurance attribute importer mappers."
  }

  assert {
    condition     = keycloak_attribute_importer_identity_provider_mapper.claims["kyc_strength"].claim_name == "kyc_strength" && keycloak_attribute_importer_identity_provider_mapper.claims["kyc_strength"].user_attribute == "pass23_kyc_strength"
    error_message = "Expected kyc_strength attribute importer mapper."
  }

  assert {
    condition     = keycloak_attribute_importer_identity_provider_mapper.claims["kyc_lane"].claim_name == "kyc_lane" && keycloak_attribute_importer_identity_provider_mapper.claims["kyc_lane"].user_attribute == "pass23_kyc_lane"
    error_message = "Expected kyc_lane attribute importer mapper."
  }

  assert {
    condition     = keycloak_attribute_importer_identity_provider_mapper.claims["country"].claim_name == "country" && keycloak_attribute_importer_identity_provider_mapper.claims["country"].user_attribute == "pass23_country"
    error_message = "Expected country attribute importer mapper."
  }

  assert {
    condition     = keycloak_attribute_importer_identity_provider_mapper.claims["hardware_key_verified"].claim_name == "hardware_key_verified" && keycloak_attribute_importer_identity_provider_mapper.claims["hardware_key_verified"].user_attribute == "pass23_hardware_key_verified"
    error_message = "Expected hardware_key_verified attribute importer mapper."
  }

  assert {
    condition     = output.keycloak_broker_redirect_uri == "https://idp.acme.com.au/realms/corporate/broker/23pass/endpoint"
    error_message = "Expected exact Keycloak broker redirect URI."
  }
}

run "keycloak_oidc_broker_rejects_missing_openid_scope" {
  command = plan

  module {
    source = "./modules/keycloak-oidc-broker"
  }

  variables {
    realm_id             = "corporate"
    pass23_client_id     = "pass23-client-test"
    pass23_client_secret = "pass23-secret-test"
    default_scopes       = "profile pass23:assurance"
  }

  expect_failures = [
    var.default_scopes,
  ]
}
