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
    repository = var.git_repository
    commit     = "refs/heads/master"
  }

  environment = {
    CC_DOCKERFILE                = "docker/kong/Dockerfile"
    KONG_DATABASE                = "off"
    KONG_DECLARATIVE_CONFIG      = "/usr/local/kong/declarative/kong.yml"
    KONG_PROXY_LISTEN            = "0.0.0.0:8080"
    KONG_ADMIN_LISTEN            = "0.0.0.0:8001"
    KONG_LOG_LEVEL               = "debug"
    KONG_PLUGINS                 = "bundled,cors,key-auth,basic-auth,acl,request-transformer"
    SUPABASE_ANON_KEY            = var.anon_key
    SUPABASE_SERVICE_KEY         = var.service_role_key
    SUPABASE_JWT_SECRET          = var.jwt_secret
    GOTRUE_URL                   = var.gotrue_url
    POSTGREST_URL                = var.postgrest_url
    REALTIME_URL                 = var.realtime_url
    STORAGE_URL                  = var.enable_storage ? var.storage_url : "http://localhost:5000"
    FUNCTIONS_URL                = var.enable_functions ? var.functions_url : "http://localhost:9000"
    PG_META_URL                  = var.enable_studio ? var.pg_meta_url : "http://localhost:8080"
    STUDIO_URL                   = var.enable_studio ? var.studio_url : "http://localhost:3000"
    DASHBOARD_USERNAME           = var.studio_username
    DASHBOARD_PASSWORD           = var.studio_password
    CC_DOCKER_EXPOSED_HTTP_PORT  = "8080"
    CC_HEALTH_CHECK_PATH         = "/health"
  }

  lifecycle {
    ignore_changes = [
      deployment
    ]
  }
}
