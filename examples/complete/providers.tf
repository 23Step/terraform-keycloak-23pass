terraform {
  required_version = ">= 1.6.0"

  required_providers {
    keycloak = {
      source  = "keycloak/keycloak"
      version = ">= 5.0.0, < 6.0.0"
    }
  }
}

provider "keycloak" {
  url           = var.keycloak_url
  client_id     = var.keycloak_admin_client_id
  client_secret = var.keycloak_admin_client_secret
  realm         = var.keycloak_admin_realm
}
