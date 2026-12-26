# Keycloak Upstream OIDC Broker Only Example

Minimal example brokering **23Pass** (`https://auth.23pass.com`) as an upstream OIDC Identity Provider in Keycloak (`modules/keycloak-oidc-broker`) with automatic attribute mappers for `kyc_strength`, `kyc_lane`, `country`, and `hardware_key_verified`.

## Usage

```bash
terraform init
terraform plan \
  -var="keycloak_url=https://idp.acme.com.au" \
  -var="keycloak_admin_client_id=terraform" \
  -var="keycloak_admin_client_secret=<ADMIN_CLIENT_SECRET>" \
  -var="realm_id=corporate" \
  -var="pass23_oidc_client_id=<23PASS_CLIENT_ID>" \
  -var="pass23_oidc_client_secret=<23PASS_CLIENT_SECRET>"
```
