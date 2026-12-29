locals {
  effective_display_name = coalesce(var.display_name, "23Pass (${var.org_slug})")
  effective_client_id    = coalesce(var.client_id, "23pass-${var.org_slug}")

  oidc_redirect_uri = "${var.pass23_app_origin}/api/auth/dashboard/sso/oidc/callback"
  oidc_initiate_uri = "${var.pass23_app_origin}/api/auth/dashboard/sso/oidc/start?org=${var.org_slug}"
  logout_url        = "${var.pass23_app_origin}/admin"
  direct_sso_url    = "${var.pass23_app_origin}/admin?org=${var.org_slug}"

  saml_entity_id = "${var.pass23_app_origin}/api/auth/dashboard/sso/saml/metadata/${var.org_slug}"
  saml_acs_url   = "${var.pass23_app_origin}/api/auth/dashboard/sso/saml/acs/${var.org_slug}"
  saml_start_url = "${var.pass23_app_origin}/api/auth/dashboard/sso/saml/start?org=${var.org_slug}"
  scim_base_url  = "${var.pass23_app_origin}/api/scim/v2"

  # Complete 15 canonical RBAC v2 groups for 23Pass, 23Verify, 23Vault, and 23AML.
  rbac_groups = {
    owner = {
      name        = "23pass-owners"
      description = "Full 23Pass, 23Verify, and 23Vault organisation owner access."
    }
    admin = {
      name        = "23pass-admins"
      description = "Full 23Pass product and team operations administrator access."
    }
    developer = {
      name        = "23pass-developers"
      description = "Configure projects, Site Guard routes, SDK/API keys, Identity, Login/OIDC, and Identity Lab."
    }
    identity_operator = {
      name        = "23pass-identity-operators"
      description = "Operate 23Pass Identity KYC verification sessions and webhook replays without secret key access."
    }
    auditor = {
      name        = "23pass-auditors"
      description = "Read-only compliance access to Audit Logs, Cyber Insurance packs, Monitor PDFs, and team roster."
    }
    sso_admin = {
      name        = "23pass-sso-admins"
      description = "Manage Enterprise SSO rollout, SAML certs, workspace login policy, OIDC apps, and non-privileged group mappings."
    }
    billing_admin = {
      name        = "23pass-billing-admins"
      description = "Manage subscriptions, payment methods, GST invoices, and ecosystem add-on tiers."
    }
    billing_viewer = {
      name        = "23pass-billing-viewers"
      description = "Read-only visibility into subscriptions, monthly usage, GST cost estimates, and Partner Fleet billing."
    }
    member = {
      name        = "23pass-members"
      description = "Standard read-only 23Pass workspace member access (secret keys and PII redacted)."
    }
    verify_admin = {
      name        = "23pass-verify-admins"
      description = "Administer 23Verify helpdesk caller verification and identity checks."
    }
    verify_viewer = {
      name        = "23pass-verify-viewers"
      description = "Read-only auditor access to 23Verify verification logs and reports."
    }
    vault_admin = {
      name        = "23pass-vault-admins"
      description = "Administer 23Vault zero-knowledge document rooms and access policies."
    }
    vault_viewer = {
      name        = "23pass-vault-viewers"
      description = "Read-only access to authorised 23Vault document rooms."
    }
    aml_admin = {
      name        = "23pass-aml-admins"
      description = "Administer 23AML compliance checks, DVS workflows, and AUSTRAC reporting."
    }
    aml_viewer = {
      name        = "23pass-aml-viewers"
      description = "Read-only auditor access to 23AML compliance cases and reports."
    }
  }
}

# ---------------------------------------------------------------------------
# OIDC Client (protocol = "oidc")
# ---------------------------------------------------------------------------

resource "keycloak_openid_client" "sso" {
  count = var.protocol == "oidc" ? 1 : 0

  realm_id                     = var.realm_id
  client_id                    = local.effective_client_id
  name                         = local.effective_display_name
  description                  = "23Pass, 23Verify, and 23Vault Enterprise Dashboard SSO (OIDC + PKCE S256)."
  enabled                      = true
  access_type                  = "CONFIDENTIAL"
  standard_flow_enabled        = true
  implicit_flow_enabled        = false
  direct_access_grants_enabled = false
  service_accounts_enabled     = false
  pkce_code_challenge_method   = "S256"

  root_url                        = var.pass23_app_origin
  base_url                        = local.oidc_initiate_uri
  valid_redirect_uris             = [local.oidc_redirect_uri]
  valid_post_logout_redirect_uris = [local.logout_url]
  web_origins                     = [var.pass23_app_origin]
}

resource "keycloak_openid_group_membership_protocol_mapper" "groups" {
  count = var.protocol == "oidc" ? 1 : 0

  realm_id            = var.realm_id
  client_id           = keycloak_openid_client.sso[0].id
  name                = "23pass-groups"
  claim_name          = var.oidc_groups_claim_name
  full_path           = false
  add_to_id_token     = true
  add_to_access_token = true
  add_to_userinfo     = true
}

# ---------------------------------------------------------------------------
# SAML 2.0 Client (protocol = "saml")
# ---------------------------------------------------------------------------

resource "keycloak_saml_client" "sso" {
  count = var.protocol == "saml" ? 1 : 0

  realm_id                  = var.realm_id
  client_id                 = local.saml_entity_id
  name                      = local.effective_display_name
  description               = "23Pass, 23Verify, and 23Vault Enterprise Dashboard SSO (SAML 2.0)."
  enabled                   = true
  sign_documents            = true
  sign_assertions           = true
  signature_algorithm       = "RSA_SHA256"
  name_id_format            = "email"
  force_name_id_format      = true
  force_post_binding        = true
  client_signature_required = var.saml_client_signature_required

  root_url                    = var.pass23_app_origin
  base_url                    = local.saml_start_url
  master_saml_processing_url  = local.saml_acs_url
  assertion_consumer_post_url = local.saml_acs_url
  valid_redirect_uris         = [local.saml_acs_url]
}

resource "keycloak_generic_protocol_mapper" "saml_groups" {
  count = var.protocol == "saml" ? 1 : 0

  realm_id        = var.realm_id
  client_id       = keycloak_saml_client.sso[0].id
  name            = "23pass-saml-groups"
  protocol        = "saml"
  protocol_mapper = "saml-group-membership-mapper"

  config = {
    "attribute.name"       = var.saml_groups_attribute_name
    "attribute.nameformat" = "Basic"
    "single"               = "true"
    "full.path"            = "false"
  }
}

resource "keycloak_saml_user_property_protocol_mapper" "saml_email" {
  count = var.protocol == "saml" ? 1 : 0

  realm_id                   = var.realm_id
  client_id                  = keycloak_saml_client.sso[0].id
  name                       = "23pass-saml-email"
  user_property              = "email"
  saml_attribute_name        = "email"
  saml_attribute_name_format = "Basic"
  friendly_name              = "email"
}

# ---------------------------------------------------------------------------
# Optional 9 Standard RBAC Keycloak Groups
# ---------------------------------------------------------------------------

resource "keycloak_group" "rbac" {
  for_each = var.create_rbac_groups ? local.rbac_groups : {}

  realm_id  = var.realm_id
  name      = each.value.name
  parent_id = var.rbac_group_parent_id

  # Store description as a group attribute for zero-drift compatibility across all Keycloak 24-26+ releases.
  attributes = {
    description = each.value.description
  }
}
