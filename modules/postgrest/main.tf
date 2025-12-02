terraform {
  required_providers {
    clevercloud = {
      source  = "CleverCloud/clevercloud"
      version = "~> 1.7"
    }
  }
}

resource "clevercloud_docker" "postgrest" {
  name   = "${var.environment}-supabase-rest"
  region = var.region

  min_instance_count = 1
  max_instance_count = 3
  smallest_flavor    = var.flavor
  biggest_flavor     = var.flavor

  deployment {
    repository           = var.git_repository
    authentication_basic = var.git_auth
    commit               = "refs/heads/main"
    dockerfile           = "docker/postgrest/Dockerfile"
  }

  environment = {
    PGRST_DB_URI                     = var.database_url
    PGRST_DB_SCHEMAS                 = "public,storage,graphql_public"
    PGRST_DB_ANON_ROLE               = "anon"
    PGRST_JWT_SECRET                 = var.jwt_secret
    PGRST_DB_USE_LEGACY_GUCS         = "false"
    PGRST_APP_SETTINGS_JWT_SECRET    = var.jwt_secret
    PGRST_APP_SETTINGS_JWT_EXP       = "3600"
    PGRST_SERVER_PORT                = "8080"
    PGRST_DB_EXTRA_SEARCH_PATH       = "public,extensions"
    PGRST_DB_MAX_ROWS                = "1000"
    CC_DOCKER_EXPOSED_HTTP_PORT      = "8080"
    CC_HEALTH_CHECK_PATH             = "/"
  }

  lifecycle {
    ignore_changes = [
      deployment
    ]
  }
}
