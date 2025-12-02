terraform {
  required_providers {
    clevercloud = {
      source  = "CleverCloud/clevercloud"
      version = "~> 1.7"
    }
  }
}

resource "clevercloud_docker" "gotrue" {
  name   = "${var.environment}-supabase-auth"
  region = var.region

  min_instance_count = 1
  max_instance_count = 2
  smallest_flavor    = var.flavor
  biggest_flavor     = var.flavor

  deployment {
    repository           = var.git_repository
    authentication_basic = var.git_auth
    commit               = "refs/heads/main"
    dockerfile           = "docker/gotrue/Dockerfile"
  }

  environment = {
    GOTRUE_API_HOST                    = "0.0.0.0"
    GOTRUE_API_PORT                    = "8080"
    API_EXTERNAL_URL                   = var.api_external_url
    GOTRUE_DB_DRIVER                   = "postgres"
    GOTRUE_DB_DATABASE_URL             = var.database_url
    GOTRUE_SITE_URL                    = var.site_url
    GOTRUE_URI_ALLOW_LIST              = "${var.site_url}/*"
    GOTRUE_JWT_SECRET                  = var.jwt_secret
    GOTRUE_JWT_EXP                     = "3600"
    GOTRUE_JWT_DEFAULT_GROUP_NAME      = "authenticated"
    GOTRUE_DISABLE_SIGNUP              = var.disable_signup ? "true" : "false"
    GOTRUE_EXTERNAL_EMAIL_ENABLED      = "true"
    GOTRUE_MAILER_AUTOCONFIRM          = var.mailer_autoconfirm ? "true" : "false"
    GOTRUE_SMTP_HOST                   = var.smtp_host
    GOTRUE_SMTP_PORT                   = tostring(var.smtp_port)
    GOTRUE_SMTP_USER                   = var.smtp_user
    GOTRUE_SMTP_PASS                   = var.smtp_pass
    GOTRUE_SMTP_ADMIN_EMAIL            = var.smtp_user
    GOTRUE_MAILER_URLPATHS_INVITE      = "/auth/v1/verify"
    GOTRUE_MAILER_URLPATHS_CONFIRMATION = "/auth/v1/verify"
    GOTRUE_MAILER_URLPATHS_RECOVERY    = "/auth/v1/verify"
    GOTRUE_MAILER_URLPATHS_EMAIL_CHANGE = "/auth/v1/verify"
    CC_DOCKER_EXPOSED_HTTP_PORT        = "8080"
    CC_HEALTH_CHECK_PATH               = "/health"
  }

  lifecycle {
    ignore_changes = [
      deployment
    ]
  }
}
