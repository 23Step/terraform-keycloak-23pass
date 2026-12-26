# Keycloak Upstream OIDC Identity Provider Broker — 23Pass Verified 3FA

Brokers **23Pass** (`https://auth.23pass.com`) as an upstream **OIDC Identity Provider** inside your **Keycloak** realm (`keycloak_oidc_identity_provider`) with RS256 JWKS signature validation, PKCE `S256`, `sync_mode = "FORCE"`, and automatic `keycloak_attribute_importer_identity_provider_mapper` mappers for verified assurance claims:

- `kyc_strength` -> `pass23_kyc_strength`
- `kyc_lane` -> `pass23_kyc_lane`
- `country` -> `pass23_country`
- `hardware_key_verified` -> `pass23_hardware_key_verified`

## Usage

```hcl
module "keycloak_oidc_broker" {
  source  = "23Step/23pass/keycloak//modules/keycloak-oidc-broker"
  version = "~> 1.0"

  realm_id             = "corporate"
  keycloak_base_url    = "https://idp.acme.com.au"
  pass23_client_id     = var.pass23_client_id
  pass23_client_secret = var.pass23_client_secret
}
```

Register `module.keycloak_oidc_broker.keycloak_broker_redirect_uri` (`https://<keycloak>/realms/<realm>/broker/23pass/endpoint`) as an allowed Redirect URI on your **23Pass OIDC 3FA Provider** client.
