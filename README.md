# Terraform & OpenTofu Module: Keycloak for 23Pass, 23Verify & 23Vault

[![CI](https://github.com/23Step/terraform-keycloak-23pass/actions/workflows/ci.yml/badge.svg)](https://github.com/23Step/terraform-keycloak-23pass/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Official **Terraform** and **OpenTofu** module for integrating **Keycloak** with the **23Step** identity & trust suite — **23Pass**, **23Verify**, and **23Vault**.

> **Official `keycloak/keycloak` v5 Provider:** This module targets the official **`keycloak/keycloak`** provider (`>= 5.0.0, < 6.0.0`) — **not** the archived `mrparkers/keycloak` provider.
>
> **Scope — Enterprise Dashboard SSO & Upstream 3FA Brokering:** Supports both signing your workforce **into** 23Pass / 23Verify / 23Vault via Keycloak (OIDC or SAML 2.0 + 15 RBAC groups) and brokering **23Pass** as an upstream verified Australian 3FA OIDC Identity Provider inside your Keycloak realm. For Route Guard / edge protection modules, see the [Companion 23Step Terraform Modules](#companion-23step-terraform-modules) table below.

## Submodules

| Module | Registry Source | What It Provisions |
| --- | --- | --- |
| **Root (all-in-one)** | `23Step/23pass/keycloak` | Composes `keycloak-sso` and `keycloak-oidc-broker` behind `enable_keycloak_sso` and `enable_keycloak_oidc_broker` toggles |
| **Keycloak Dashboard SSO** | `23Step/23pass/keycloak//modules/keycloak-sso` | Confidential OIDC client (PKCE `S256` + `groups` mapper) **or** signed SAML 2.0 client (`RSA_SHA256` + group & email mappers) for 23Pass, 23Verify & 23Vault, plus optional creation of all **15 canonical RBAC Keycloak groups** |
| **Keycloak OIDC 3FA Broker** | `23Step/23pass/keycloak//modules/keycloak-oidc-broker` | Upstream `keycloak_oidc_identity_provider` pointing to `https://auth.23pass.com` with JWKS validation, PKCE `S256`, `sync_mode = "FORCE"`, and `keycloak_attribute_importer_identity_provider_mapper` resources for `kyc_strength`, `kyc_lane`, `country`, and `hardware_key_verified` |

## Quick Start

### 1. Enterprise Dashboard SSO (OIDC or SAML 2.0) + 15 RBAC Groups

```hcl
module "keycloak_sso" {
  source  = "23Step/23pass/keycloak//modules/keycloak-sso"
  version = "~> 1.0"

  realm_id           = "corporate"
  org_slug           = "acme-au"
  protocol           = "oidc" # or "saml"
  create_rbac_groups = true
}
```

After applying in OIDC mode, copy `https://<your-keycloak>/realms/<realm_id>`, `module.keycloak_sso.client_id`, and `module.keycloak_sso.client_secret` into **23Pass Dashboard -> Enterprise SSO -> Keycloak**. In SAML mode, import your realm's SAML IdP descriptor XML (`https://<your-keycloak>/realms/<realm_id>/protocol/saml/descriptor`).

### 2. 23Pass as Upstream OIDC 3FA Identity Provider Broker

```hcl
module "keycloak_oidc_broker" {
  source  = "23Step/23pass/keycloak//modules/keycloak-oidc-broker"
  version = "~> 1.0"

  realm_id             = "corporate"
  keycloak_base_url    = "https://idp.acme.com.au"
  pass23_client_id     = var.pass23_oidc_client_id
  pass23_client_secret = var.pass23_oidc_client_secret
}
```

Register `module.keycloak_oidc_broker.keycloak_broker_redirect_uri` (`https://<your-keycloak>/realms/<realm_id>/broker/23pass/endpoint`) as an allowed Redirect URI on your **23Pass OIDC 3FA Provider** client.

## Published RBAC Groups (`modules/keycloak-sso`)

| Keycloak Group Name | Product Scope | Description |
| --- | --- | --- |
| `23pass-owners` | 23Pass + 23Verify + 23Vault | Full organisation owner access across linked workspaces |
| `23pass-admins` | 23Pass | Organisation administrator |
| `23pass-sso-admins` | 23Pass | Enterprise SSO & SCIM administration |
| `23pass-billing-admins` | 23Pass | Subscriptions, billing & add-on tier management |
| `23pass-members` | 23Pass | Standard workspace member |
| `23pass-verify-admins` | 23Verify | Helpdesk caller verification & identity checks admin |
| `23pass-verify-viewers` | 23Verify | Read-only 23Verify auditor |
| `23pass-vault-admins` | 23Vault | Zero-knowledge document vault admin |
| `23pass-vault-viewers` | 23Vault | Read-only 23Vault room access |

## Security Highlights

- **Hardened OIDC & SAML Clients**: Disables implicit and direct-access password grants on OIDC (`CONFIDENTIAL` + PKCE `S256`) and enforces `sign_documents = true`, `sign_assertions = true`, and `RSA_SHA256` on SAML 2.0 (aligned with Australian ISM / Essential Eight).
- **RS256 JWKS Validation & PKCE `S256`**: Upstream 23Pass brokering verifies signatures against `https://auth.23pass.com/.well-known/oidc-jwks.json`, enables PKCE `S256`, and leaves `store_token = false` by default.
- **Exact 23Pass Callback & Metadata URIs**: Automatically wires `/api/auth/dashboard/sso/oidc/callback`, `/api/auth/dashboard/sso/oidc/start?org=<slug>`, `/api/auth/dashboard/sso/saml/metadata/<slug>`, and `/api/auth/dashboard/sso/saml/acs/<slug>`.

## Requirements

| Name | Version |
| --- | --- |
| `terraform` / `tofu` | `>= 1.6.0` |
| `keycloak/keycloak` | `>= 5.0.0, < 6.0.0` |

## Examples

- [`examples/complete`](examples/complete) — Complete Keycloak realm setup (Enterprise Dashboard SSO + 15 RBAC groups + Upstream 23Pass OIDC 3FA Broker)
- [`examples/keycloak-sso-only`](examples/keycloak-sso-only) — Enterprise Dashboard SSO (OIDC or SAML 2.0) + 15 RBAC groups
- [`examples/keycloak-oidc-broker-only`](examples/keycloak-oidc-broker-only) — Upstream 23Pass OIDC Identity Provider broker + assurance claim mappers

## Testing & CI Security

- **Unit & contract tests (`tests/*.tftest.hcl`)**: Run `terraform test` or `tofu test` locally with zero credentials using inline `mock_provider "keycloak" {}` blocks covering disabled defaults, OIDC SSO (`CONFIDENTIAL`, PKCE `S256`, `groups` mapper, 15 RBAC groups), SAML 2.0 SSO (`RSA_SHA256`, signed documents/assertions), and the upstream 23Pass OIDC broker (4 assurance claim mappers).
- **Live Keycloak 26 Docker E2E (`tests/e2e-keycloak/`)**: Runs automatically on every PR and `main` push in `.github/workflows/ci.yml` (`e2e-keycloak-docker`) against an ephemeral `quay.io/keycloak/keycloak:26.0` container — applying the root module, verifying all 15 RBAC groups, OIDC/SAML clients, and OIDC broker mappers over the live Keycloak Admin REST API, checking zero drift (`terraform plan -detailed-exitcode`), and destroying cleanly.
- **Fork-safe & SHA-pinned CI**: `.github/workflows/ci.yml` uses zero secrets, never uses `pull_request_target`, restricts `permissions: { contents: read }` with `persist-credentials: false`, and pins every GitHub Action to an immutable commit SHA.

## Companion 23Step Terraform Modules

| Repository | Registry Source | Site Guard (Route Guard) | 3FA Login & Enterprise SSO |
| --- | --- | --- | --- |
| [`23Step/terraform-azuread-23pass`](https://github.com/23Step/terraform-azuread-23pass) | `23Step/23pass/azuread` | — *(see `azurerm`)* | Entra ID EAM 3FA/4FA, secretless WIF/SAML SSO, 15 App Roles, My Apps tiles, Conditional Access |
| [`23Step/terraform-cloudflare-23pass`](https://github.com/23Step/terraform-cloudflare-23pass) | `23Step/23pass/cloudflare` | Customer-owned Edge Worker (`@23pass/node`) + custom domains / routes | Cloudflare Zero Trust Access OIDC IdP (`pkce_enabled = true`) + policies & apps |
| [`23Step/terraform-aws-23pass`](https://github.com/23Step/terraform-aws-23pass) | `23Step/23pass/aws` | ECS Fargate `23pass-authd` proxy sidecar + Secrets Manager | AWS Cognito User Pool OIDC IdP + app client |
| [`23Step/terraform-google-23pass`](https://github.com/23Step/terraform-google-23pass) | `23Step/23pass/google` | Sydney Cloud Run v2 `23pass-authd` sidecar/service + Secret Manager | GCP Identity Platform / Firebase Auth OIDC IdP |
| [`23Step/terraform-azurerm-23pass`](https://github.com/23Step/terraform-azurerm-23pass) | `23Step/23pass/azurerm` | Azure Container Apps `23pass-authd` sidecar + Key Vault | — *(see `azuread`)* |
| [`23Step/terraform-kubernetes-23pass`](https://github.com/23Step/terraform-kubernetes-23pass) | `23Step/23pass/kubernetes` | Hardened `23pass-authd` Deployment, Service, PDB, NetworkPolicy + NGINX/Traefik/Envoy-Istio wiring | — |
| [`23Step/terraform-okta-23pass`](https://github.com/23Step/terraform-okta-23pass) | `23Step/23pass/okta` | — | Okta OIDC/SAML Dashboard SSO, 15 RBAC groups, bookmark tiles + upstream OIDC 3FA IdP & discovery routing |
| [`23Step/terraform-auth0-23pass`](https://github.com/23Step/terraform-auth0-23pass) | `23Step/23pass/auth0` | — | Auth0 Enterprise OIDC connection + Node 22 Post-Login Action enforcing `kyc_strength`, country & FIDO2 hardware keys |
| [`23Step/terraform-keycloak-23pass`](https://github.com/23Step/terraform-keycloak-23pass) | `23Step/23pass/keycloak` | — | Keycloak (`keycloak/keycloak`) OIDC/SAML Dashboard SSO, 15 RBAC groups + upstream OIDC broker with claim mappers |
| [`23Step/terraform-pingone-23pass`](https://github.com/23Step/terraform-pingone-23pass) | `23Step/23pass/pingone` | — | PingOne OIDC/SAML Dashboard SSO, 15 RBAC groups + upstream external OIDC 3FA IdP |

## Security & License

- See [SECURITY.md](SECURITY.md) for responsible disclosure.
- Licensed under the [MIT License](LICENSE).
