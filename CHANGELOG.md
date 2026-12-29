# Changelog

All notable changes to `terraform-keycloak-23pass` will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0] - 2026-12-29

### Added

- Expanded `modules/keycloak-sso` from 9 to all **15 canonical 23Pass RBAC v2 Keycloak groups** (`23pass-developers`, `23pass-identity-operators`, `23pass-auditors`, `23pass-billing-viewers`, `23pass-aml-admins`, and `23pass-aml-viewers` alongside the existing 9 groups) and updated unit & live Docker Keycloak E2E assertions.

## [1.0.0] - 2026-12-26

### Added

- Root module composing `keycloak-sso` and `keycloak-oidc-broker` behind `enable_keycloak_sso` and `enable_keycloak_oidc_broker` feature toggles using the official `keycloak/keycloak` (`>= 5.0.0, < 6.0.0`) provider.
- `modules/keycloak-sso`: Provisions Enterprise Dashboard SSO for 23Pass, 23Verify, and 23Vault in either `oidc` mode (`keycloak_openid_client` with `CONFIDENTIAL` + PKCE `S256` + `keycloak_openid_group_membership_protocol_mapper`) or `saml` mode (`keycloak_saml_client` with `RSA_SHA256` signed documents & assertions + SAML group & email mappers), plus optional creation of all 9 standard RBAC Keycloak groups.
- `modules/keycloak-oidc-broker`: Provisions 23Pass as an upstream OIDC Identity Provider (`keycloak_oidc_identity_provider`) with JWKS signature validation, PKCE `S256`, `sync_mode = "FORCE"`, and `keycloak_attribute_importer_identity_provider_mapper` resources importing `kyc_strength`, `kyc_lane`, `country`, and `hardware_key_verified`.
- Standalone runnable examples under `examples/complete`, `examples/keycloak-sso-only`, and `examples/keycloak-oidc-broker-only`.
- GitHub Actions CI running `terraform fmt -check`, `terraform validate`, `tflint`, and OpenTofu validation.
