mock_provider "keycloak" {}

run "keycloak_sso_oidc_mode" {
  command = apply

  module {
    source = "./modules/keycloak-sso"
  }

  variables {
    realm_id           = "corporate"
    org_slug           = "acme-au"
    protocol           = "oidc"
    create_rbac_groups = true
  }

  assert {
    condition     = length(keycloak_openid_client.sso) == 1 && length(keycloak_saml_client.sso) == 0
    error_message = "OIDC mode must create exactly one keycloak_openid_client and zero SAML clients."
  }

  assert {
    condition     = keycloak_openid_client.sso[0].client_id == "23pass-acme-au"
    error_message = "Expected default OIDC client_id to be 23pass-acme-au."
  }

  assert {
    condition     = keycloak_openid_client.sso[0].access_type == "CONFIDENTIAL"
    error_message = "OIDC client must use access_type = CONFIDENTIAL."
  }

  assert {
    condition     = keycloak_openid_client.sso[0].pkce_code_challenge_method == "S256"
    error_message = "OIDC client must enforce PKCE S256."
  }

  assert {
    condition     = keycloak_openid_client.sso[0].standard_flow_enabled == true && keycloak_openid_client.sso[0].implicit_flow_enabled == false && keycloak_openid_client.sso[0].direct_access_grants_enabled == false && keycloak_openid_client.sso[0].service_accounts_enabled == false
    error_message = "OIDC client must enable standard flow only and disable implicit, direct access, and service account grants."
  }

  assert {
    condition     = contains(keycloak_openid_client.sso[0].valid_redirect_uris, "https://app.23pass.com.au/api/auth/dashboard/sso/oidc/callback")
    error_message = "OIDC client must include exact /api/auth/dashboard/sso/oidc/callback redirect URI."
  }

  assert {
    condition     = contains(keycloak_openid_client.sso[0].valid_post_logout_redirect_uris, "https://app.23pass.com.au/admin")
    error_message = "OIDC client must include exact /admin post-logout redirect URI."
  }

  assert {
    condition     = length(keycloak_openid_group_membership_protocol_mapper.groups) == 1
    error_message = "OIDC mode must create the groups protocol mapper."
  }

  assert {
    condition     = keycloak_openid_group_membership_protocol_mapper.groups[0].claim_name == "groups" && keycloak_openid_group_membership_protocol_mapper.groups[0].full_path == false && keycloak_openid_group_membership_protocol_mapper.groups[0].add_to_id_token == true && keycloak_openid_group_membership_protocol_mapper.groups[0].add_to_access_token == true && keycloak_openid_group_membership_protocol_mapper.groups[0].add_to_userinfo == true
    error_message = "OIDC groups protocol mapper must emit short group names in ID token, access token, and UserInfo."
  }

  assert {
    condition     = length(keycloak_group.rbac) == 15
    error_message = "Expected exactly 15 RBAC Keycloak groups."
  }

  assert {
    condition = toset([for _, g in keycloak_group.rbac : g.name]) == toset([
      "23pass-owners",
      "23pass-admins",
      "23pass-developers",
      "23pass-identity-operators",
      "23pass-auditors",
      "23pass-sso-admins",
      "23pass-billing-admins",
      "23pass-billing-viewers",
      "23pass-members",
      "23pass-verify-admins",
      "23pass-verify-viewers",
      "23pass-vault-admins",
      "23pass-vault-viewers",
      "23pass-aml-admins",
      "23pass-aml-viewers",
    ])
    error_message = "Created RBAC groups must exactly match the 15 canonical 23Pass, 23Verify, 23Vault, and 23AML group names."
  }
}

run "keycloak_sso_saml_mode" {
  command = apply

  module {
    source = "./modules/keycloak-sso"
  }

  variables {
    realm_id           = "corporate"
    org_slug           = "acme-au"
    protocol           = "saml"
    create_rbac_groups = false
  }

  assert {
    condition     = length(keycloak_saml_client.sso) == 1 && length(keycloak_openid_client.sso) == 0
    error_message = "SAML mode must create exactly one keycloak_saml_client and zero OIDC clients."
  }

  assert {
    condition     = keycloak_saml_client.sso[0].client_id == "https://app.23pass.com.au/api/auth/dashboard/sso/saml/metadata/acme-au"
    error_message = "SAML client_id must match exact 23Pass SP Entity ID."
  }

  assert {
    condition     = keycloak_saml_client.sso[0].sign_documents == true && keycloak_saml_client.sso[0].sign_assertions == true
    error_message = "SAML client must sign both documents and assertions."
  }

  assert {
    condition     = keycloak_saml_client.sso[0].signature_algorithm == "RSA_SHA256"
    error_message = "SAML client must use RSA_SHA256 signature algorithm."
  }

  assert {
    condition     = keycloak_saml_client.sso[0].master_saml_processing_url == "https://app.23pass.com.au/api/auth/dashboard/sso/saml/acs/acme-au" && keycloak_saml_client.sso[0].assertion_consumer_post_url == "https://app.23pass.com.au/api/auth/dashboard/sso/saml/acs/acme-au"
    error_message = "SAML client must wire exact 23Pass ACS URL."
  }

  assert {
    condition     = length(keycloak_generic_protocol_mapper.saml_groups) == 1 && keycloak_generic_protocol_mapper.saml_groups[0].protocol_mapper == "saml-group-membership-mapper" && keycloak_generic_protocol_mapper.saml_groups[0].config["attribute.name"] == "groups"
    error_message = "SAML mode must configure the saml-group-membership-mapper for groups."
  }

  assert {
    condition     = length(keycloak_saml_user_property_protocol_mapper.saml_email) == 1
    error_message = "SAML mode must configure the email user property mapper."
  }

  assert {
    condition     = length(keycloak_group.rbac) == 0
    error_message = "Expected zero RBAC groups when create_rbac_groups = false."
  }

  assert {
    condition     = output.client_secret == null
    error_message = "SAML mode must return null client_secret."
  }
}

run "keycloak_sso_rejects_invalid_protocol" {
  command = plan

  module {
    source = "./modules/keycloak-sso"
  }

  variables {
    realm_id = "corporate"
    org_slug = "acme-au"
    protocol = "wsfed"
  }

  expect_failures = [
    var.protocol,
  ]
}
