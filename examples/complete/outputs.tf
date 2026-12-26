output "keycloak_sso" {
  description = "23Pass Dashboard SSO client ID, 9 RBAC group IDs, and configured endpoints."
  value       = module.pass23_keycloak.keycloak_sso
}

output "keycloak_sso_client_secret" {
  description = "OIDC client secret to configure in 23Pass Dashboard -> Enterprise SSO."
  sensitive   = true
  value       = module.pass23_keycloak.keycloak_sso_client_secret
}

output "keycloak_oidc_broker" {
  description = "Register keycloak_broker_redirect_uri on your 23Pass OIDC client."
  value       = module.pass23_keycloak.keycloak_oidc_broker
}
