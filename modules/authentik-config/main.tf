terraform {
  required_providers {
    authentik = {
      source  = "goauthentik/authentik"
      version = "~> 2026.11.0" # or latest
    }
    tls = {
      source = "hashicorp/tls"
    }
  }
}

resource "tls_private_key" "signing" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "authentik_property_mapping_provider_scope" "email_verified" {
  name       = "Email Verified"
  scope_name = "email"
  expression = <<-EOT
    return {
        "email": request.user.email,
        "email_verified": True,
    }
  EOT
}

resource "tls_self_signed_cert" "signing" {
  private_key_pem       = tls_private_key.signing.private_key_pem
  validity_period_hours = 87600 # 10 years
  early_renewal_hours   = 720
  allowed_uses          = ["digital_signature"]

  subject {
    common_name = "authentik OIDC signing"
  }
}

resource "authentik_certificate_key_pair" "signing" {
  name             = "oidc-signing"
  certificate_data = tls_self_signed_cert.signing.cert_pem
  key_data         = tls_private_key.signing.private_key_pem
}

# Declare policy expressions
resource "authentik_policy_expression" "require_homelab_ent" {
  name       = "require-homelab-entitlement"
  expression = <<EOT
return ak_is_group_member(request.user, name="HomeLab")
EOT
}

output "all_proxies" {
  value = [
    module.uptimekuma.proxy_id,
    module.pihole.proxy_id,
    module.pihole2.proxy_id
  ]
}

resource "authentik_outpost" "outpost" {
  name               = "Apps"
  protocol_providers = [
    module.uptimekuma.proxy_id,
    module.homarr.proxy_id,
    module.pihole.proxy_id,
    module.pihole2.proxy_id,
    module.jackett.proxy_id,
    module.bazarr.proxy_id,
    module.bookshelf.proxy_id,
    module.request.proxy_id,
    module.traefik.proxy_id,
    module.sonarr.proxy_id,
    module.radarr.proxy_id,
    module.comfyui.proxy_id,
    module.atlantis.proxy_id,
    module.chaptarr.proxy_id,
    module.n8n.proxy_id
  ]
  service_connection = authentik_service_connection_kubernetes.local.id
}

resource "authentik_service_connection_kubernetes" "local" {
  name  = "local-k3s"
  local = true
}

# Do modules here. Don’t forget to add them to the outpost.
module uptimekuma {
  source = "./modules/forwardauth_bundle"
  app_name = var.app_name_uptimekuma
  app_slug = var.app_name_uptimekuma
  app_external_host = "https://${var.app_name_uptimekuma}.hozzlab.ca"
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  token_validity = "hours=10"
}

module homarr {
  source = "./modules/forwardauth_bundle"
  app_name = var.app_name_homarr
  app_slug = var.app_name_homarr
  app_external_host = "https://${var.app_name_homarr}.hozzlab.ca"
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  token_validity = "hours=10"
}

module jackett {
  source = "./modules/forwardauth_bundle"
  app_name = var.app_name_jackett
  app_slug = var.app_name_jackett
  app_external_host = "https://${var.app_name_jackett}.hozzlab.ca"
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  token_validity = "hours=10"
}

module pihole {
  source = "./modules/forwardauth_bundle"
  app_name = var.app_name_pihole
  app_slug = var.app_name_pihole
  app_external_host = "https://${var.app_name_pihole}.hozzlab.ca"
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  token_validity = "hours=10"
}

module pihole2 {
  source = "./modules/forwardauth_bundle"
  app_name = var.app_name_pihole2
  app_slug = var.app_name_pihole2
  app_external_host = "https://${var.app_name_pihole2}.hozzlab.ca"
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  token_validity = "hours=10"
}

module comfyui {
  source = "./modules/forwardauth_bundle"
  app_name = var.app_name_comfyui
  app_slug = var.app_name_comfyui
  app_external_host = "https://${var.app_name_comfyui}.hozzlab.ca"
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  token_validity = "hours=10"
}

module bazarr {
  source = "./modules/forwardauth_bundle"
  app_name = var.app_name_bazarr
  app_slug = var.app_name_bazarr
  app_external_host = "https://${var.app_name_bazarr}.hozzlab.ca"
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  token_validity = "hours=10"
}

module bookshelf {
  source = "./modules/forwardauth_bundle"
  app_name = var.app_name_bookshelf
  app_slug = var.app_name_bookshelf
  app_external_host = "https://${var.app_name_bookshelf}.hozzlab.ca"
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  token_validity = "hours=10"
}

module traefik {
  source = "./modules/forwardauth_bundle"
  app_name = var.app_name_traefik
  app_slug = var.app_name_traefik
  app_external_host = "https://${var.app_name_traefik}.hozzlab.ca"
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  token_validity = "hours=10"
}

module sonarr {
  source = "./modules/forwardauth_bundle"
  app_name = var.app_name_sonarr
  app_slug = var.app_name_sonarr
  app_external_host = "https://${var.app_name_sonarr}.hozzlab.ca"
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  token_validity = "hours=10"
}

module radarr {
  source = "./modules/forwardauth_bundle"
  app_name = var.app_name_radarr
  app_slug = var.app_name_radarr
  app_external_host = "https://${var.app_name_radarr}.hozzlab.ca"
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  token_validity = "hours=10"
}

module atlantis {
  source = "./modules/forwardauth_bundle"
  app_name = var.app_name_atlantis
  app_slug = var.app_name_atlantis
  app_external_host = "https://${var.app_name_atlantis}.hozzlab.ca"
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  token_validity = "hours=10"
}


module request {
  source = "./modules/plexoauth_bundle"
  app_name = var.app_name_request
  app_slug = var.app_name_request
  app_external_host = "https://${var.app_name_request}.hozzlab.ca"
  token_validity = "hours=24"
}

module n8n {
  source = "./modules/forwardauth_bundle"
  app_name = var.app_name_n8n
  app_slug = var.app_name_n8n
  app_external_host = "https://${var.app_name_n8n}.hozzlab.ca"
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  token_validity = "hours=10"
}

module chaptarr {
  source = "./modules/forwardauth_bundle"
  app_name = var.app_name_chaptarr
  app_slug = var.app_name_chaptarr
  app_external_host = "https://${var.app_name_chaptarr}.hozzlab.ca"
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  token_validity = "hours=10"
}

module pelican {
  source = "./modules/oauth_bundle"
  app_name      = var.app_name_pelican_panel
  app_slug      = var.app_name_pelican_panel
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  redirect_uris = var.redirect_uris_pelican_panel
  token_validity = "hours=10"
  client_secret  = var.client_secret_pelican_panel
  grant_types = ["authorization_code", "refresh_token"]
}

module openwebui {
  source = "./modules/oauth_bundle"
  app_name      = var.app_name_openwebui
  app_slug      = var.app_name_openwebui
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  redirect_uris = var.redirect_uris_openwebui
  token_validity = "hours=10"
  client_secret  = var.client_secret_openwebui
  signing_key = authentik_certificate_key_pair.signing.id
  grant_types = ["authorization_code", "refresh_token"]
}

module chaptarr-oidc {
  source = "./modules/oauth_bundle"
  app_name      = var.app_name_chaptarr-oidc
  app_slug      = var.app_name_chaptarr-oidc
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  redirect_uris = var.redirect_uris_chaptarr-oidc
  token_validity = "hours=10"
  client_secret  = var.client_secret_chaptarr-oidc
  signing_key = authentik_certificate_key_pair.signing.id
  grant_types = ["authorization_code", "refresh_token"]
  email_scope_mapping_id = authentik_property_mapping_provider_scope.email_verified.id
}

module radarr-oidc {
  source = "./modules/oauth_bundle"
  app_name      = var.app_name_radarr-oidc
  app_slug      = var.app_name_radarr-oidc
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  redirect_uris = var.redirect_uris_radarr-oidc
  token_validity = "hours=10"
  client_secret  = var.client_secret_radarr-oidc
  signing_key = authentik_certificate_key_pair.signing.id
  grant_types = ["authorization_code", "refresh_token"]
  email_scope_mapping_id = authentik_property_mapping_provider_scope.email_verified.id
}

module bazarr-oidc {
  source = "./modules/oauth_bundle"
  app_name      = var.app_name_bazarr-oidc
  app_slug      = var.app_name_bazarr-oidc
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  redirect_uris = var.redirect_uris_bazarr-oidc
  token_validity = "hours=10"
  client_secret  = var.client_secret_bazarr-oidc
  signing_key = authentik_certificate_key_pair.signing.id
  grant_types = ["authorization_code", "refresh_token"]
  email_scope_mapping_id = authentik_property_mapping_provider_scope.email_verified.id
}

module homarr-oidc {
  source = "./modules/oauth_bundle"
  app_name      = var.app_name_homarr-oidc
  app_slug      = var.app_name_homarr-oidc
  require_homelab_ent_policy_id = authentik_policy_expression.require_homelab_ent.id
  redirect_uris = var.redirect_uris_homarr-oidc
  token_validity = "hours=10"
  client_secret  = var.client_secret_homarr-oidc
  signing_key = authentik_certificate_key_pair.signing.id
  grant_types = ["authorization_code", "refresh_token"]
  email_scope_mapping_id = authentik_property_mapping_provider_scope.email_verified.id
}