output "realm_id" {
  description = "Created ephemeral Keycloak realm ID."
  value       = keycloak_realm.e2e.id
}

output "oidc_sso" {
  description = "Outputs from the root module OIDC Dashboard SSO deployment."
  value       = module.pass23_oidc_and_broker.keycloak_sso
}

output "oidc_broker" {
  description = "Outputs from the root module 23Pass upstream OIDC broker deployment."
  value       = module.pass23_oidc_and_broker.keycloak_oidc_broker
}

output "saml_sso" {
  description = "Outputs from the root module SAML 2.0 Dashboard SSO deployment."
  value       = module.pass23_saml.keycloak_sso
}
