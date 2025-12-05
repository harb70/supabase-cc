terraform {
  required_providers {
    clevercloud = {
      source  = "CleverCloud/clevercloud"
      version = "~> 1.7"
    }
  }
}

resource "clevercloud_docker" "studio" {
  name   = "${var.environment}-supabase-studio"
  region = var.region

  min_instance_count = 1
  max_instance_count = 1
  smallest_flavor    = var.flavor
  biggest_flavor     = var.flavor

  deployment {
    repository = var.git_repository
    commit     = "refs/heads/master"
  }

  environment = {
    CC_DOCKERFILE = "docker/studio/Dockerfile"

    # Network binding (IPv4 for Clever Cloud healthcheck)
    HOSTNAME = "0.0.0.0"

    # PostgreSQL connection
    POSTGRES_HOST     = var.db_host
    POSTGRES_PORT     = var.db_port
    POSTGRES_DB       = var.db_name
    POSTGRES_PASSWORD = var.db_password

    # Studio configuration
    STUDIO_PG_META_URL         = var.pg_meta_url
    SUPABASE_URL               = var.supabase_url
    SUPABASE_PUBLIC_URL        = var.supabase_url
    SUPABASE_ANON_KEY          = var.supabase_anon_key
    SUPABASE_SERVICE_KEY       = var.supabase_service_role_key
    AUTH_JWT_SECRET            = var.jwt_secret

    # Default organization/project
    DEFAULT_ORGANIZATION_NAME  = "Default Organization"
    DEFAULT_PROJECT_NAME       = "Default Project"

    # Clever Cloud Docker configuration
    # Studio uses PORT env var (set by Clever Cloud to 8080)
    CC_DOCKER_EXPOSED_HTTP_PORT = "8080"
    CC_HEALTH_CHECK_PATH        = "/api/platform/profile"
  }

  lifecycle {
    ignore_changes = [
      deployment
    ]
  }
}
