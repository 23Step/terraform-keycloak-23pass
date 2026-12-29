# Security Policy

## Reporting a Vulnerability

If you discover a security issue in `terraform-keycloak-23pass`, please report it privately rather than opening a public GitHub issue:

- **Email**: security@23step.com
- **Security Advisory**: Use GitHub's private vulnerability reporting on `23Step/terraform-keycloak-23pass`

Please include reproduction steps, affected module path/version, and potential impact. We aim to acknowledge reports within 2 business days.

## Security Design Principles

- **Official `keycloak/keycloak` v5 provider**: Targets the actively maintained official `keycloak/keycloak` (`>= 5.0.0, < 6.0.0`) provider — never the archived `mrparkers/keycloak` provider.
- **Hardened Dashboard SSO clients**: `modules/keycloak-sso` disables legacy implicit and Resource Owner Password Credentials (direct access) flows, enforces `access_type = "CONFIDENTIAL"` + PKCE `S256` for OIDC, and enforces signed SAML documents and assertions with `RSA_SHA256` for SAML 2.0.
- **Cryptographic JWKS verification on upstream brokering**: `modules/keycloak-oidc-broker` pins `validate_signature = true`, `jwks_url = "https://auth.23pass.com/.well-known/oidc-jwks.json"`, PKCE `S256`, and `store_token = false` by default so upstream 23Pass tokens are never unnecessarily persisted in Keycloak.
- **Sensitive secret handling**: OIDC client secrets are marked `sensitive = true` across variables and outputs; store Terraform state in an encrypted backend and rotate secrets regularly.
- **Least-privilege RBAC groups**: Creates all 15 canonical 23Pass, 23Verify, and 23Vault RBAC groups with `full_path = false` so role assignments remain scoped and auditable.

## Testing & CI Security

- **Fork-safe zero-secret CI (`.github/workflows/ci.yml`)**: Runs exclusively on `push` (`main` and `v*` tags) and `pull_request` (never `pull_request_target`) with `permissions: { contents: read }`, `persist-credentials: false`, and zero cloud credentials or secrets. Executes `terraform fmt`, `terraform validate`, `tflint`, `terraform test`, `tofu test`, and a live ephemeral **Keycloak 26** Docker container E2E test (`e2e-keycloak-docker`) that applies, verifies all resources via the Keycloak Admin REST API, checks zero drift, and tears down cleanly.
- **Supply-chain hardening**: Every GitHub Action in `.github/workflows/` is pinned to an immutable full-length commit SHA rather than floating version tags, and every job enforces explicit `timeout-minutes` and `concurrency` limits.
