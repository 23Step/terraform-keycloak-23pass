# Keycloak Enterprise Dashboard SSO — 23Pass, 23Verify & 23Vault

Provisions a **Keycloak** client (`keycloak/keycloak` `v5.x`) for **23Pass Enterprise Dashboard SSO** (automatically inherited by linked **23Verify** and **23Vault** workspaces) in either **OIDC** or **SAML 2.0** mode, complete with group membership claim mappers and optional creation of all **15 canonical RBAC Keycloak groups**.

## Highlights

- **OIDC mode (`protocol = "oidc"`)**: Creates a `CONFIDENTIAL` `keycloak_openid_client` with `standard_flow_enabled = true`, `pkce_code_challenge_method = "S256"`, legacy flows disabled, and `keycloak_openid_group_membership_protocol_mapper` emitting `groups` (`full_path = false`).
- **SAML 2.0 mode (`protocol = "saml"`)**: Creates a `keycloak_saml_client` with `sign_documents = true`, `sign_assertions = true`, `signature_algorithm = "RSA_SHA256"`, `name_id_format = "email"`, plus `saml-group-membership-mapper` and `email` attribute mappers.
- **All 15 Canonical RBAC Groups**: Optionally creates `23pass-owners`, `23pass-admins`, `23pass-sso-admins`, `23pass-billing-admins`, `23pass-members`, `23pass-verify-admins`, `23pass-verify-viewers`, `23pass-vault-admins`, and `23pass-vault-viewers`.

## Usage

```hcl
module "keycloak_sso" {
  source  = "23Step/23pass/keycloak//modules/keycloak-sso"
  version = "~> 1.0"

  realm_id           = "corporate"
  org_slug           = "acme-au"
  protocol           = "oidc"
  create_rbac_groups = true
}
```
