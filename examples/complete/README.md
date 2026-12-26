# Complete Example — Keycloak Dashboard SSO + Upstream 23Pass OIDC Broker

Deploys both Keycloak integrations in a single Terraform configuration using the official `keycloak/keycloak` (`v5.x`) provider:

1. **Enterprise Dashboard SSO (`modules/keycloak-sso`)**: Confidential OIDC client with PKCE `S256`, `groups` claim mapper (`full_path = false`), and all **9 standard RBAC Keycloak groups** for **23Pass**, **23Verify**, and **23Vault**.
2. **Upstream OIDC 3FA Broker (`modules/keycloak-oidc-broker`)**: `keycloak_oidc_identity_provider` pointing to `https://auth.23pass.com` with JWKS signature verification, PKCE `S256`, and claim attribute mappers for `kyc_strength`, `kyc_lane`, `country`, and `hardware_key_verified`.

## Usage

```bash
terraform init
terraform plan \
  -var="keycloak_url=https://idp.acme.com.au" \
  -var="keycloak_admin_client_id=terraform" \
  -var="keycloak_admin_client_secret=<ADMIN_CLIENT_SECRET>" \
  -var="realm_id=corporate" \
  -var="pass23_org_slug=acme-au" \
  -var="pass23_oidc_client_id=<23PASS_CLIENT_ID>" \
  -var="pass23_oidc_client_secret=<23PASS_CLIENT_SECRET>"
```
