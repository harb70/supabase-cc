terraform {
  required_providers {
    clevercloud = {
      source  = "CleverCloud/clevercloud"
      version = "~> 1.7"
    }
  }
}

resource "clevercloud_docker" "kong" {
  name   = "${var.environment}-supabase-kong"
  region = var.region

  min_instance_count = 1
  max_instance_count = 3
  smallest_flavor    = var.flavor
  biggest_flavor     = var.flavor

  deployment {
    repository           = var.git_repository
    authentication_basic = var.git_auth
    commit               = "refs/heads/main"
    dockerfile           = "docker/kong/Dockerfile"
  }

  environment = {
    KONG_DATABASE                = "off"
    KONG_DECLARATIVE_CONFIG      = "/app/kong.yml"
    KONG_PROXY_LISTEN            = "0.0.0.0:8080"
    KONG_ADMIN_LISTEN            = "0.0.0.0:8001"
    KONG_LOG_LEVEL               = "info"
    KONG_PLUGINS                 = "bundled,cors,key-auth,request-transformer"
    SUPABASE_ANON_KEY            = var.anon_key
    SUPABASE_SERVICE_KEY         = var.service_role_key
    SUPABASE_JWT_SECRET          = var.jwt_secret
    GOTRUE_URL                   = var.gotrue_url
    POSTGREST_URL                = var.postgrest_url
    REALTIME_URL                 = var.realtime_url
    STORAGE_URL                  = var.enable_storage ? var.storage_url : ""
    CC_DOCKER_EXPOSED_HTTP_PORT  = "8080"
    CC_HEALTH_CHECK_PATH         = "/status"
  }

  lifecycle {
    ignore_changes = [
      deployment
    ]
  }
}
