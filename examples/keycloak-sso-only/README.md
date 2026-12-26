# Keycloak Dashboard SSO Only Example

Provisions only **Enterprise Dashboard SSO** (`modules/keycloak-sso`) in either OIDC or SAML 2.0 mode plus all **9 standard RBAC Keycloak groups**.

## Usage

```bash
terraform init
terraform plan \
  -var="keycloak_url=https://idp.acme.com.au" \
  -var="keycloak_admin_client_id=terraform" \
  -var="keycloak_admin_client_secret=<ADMIN_CLIENT_SECRET>" \
  -var="realm_id=corporate" \
  -var="pass23_org_slug=acme-au" \
  -var="protocol=oidc"
```
