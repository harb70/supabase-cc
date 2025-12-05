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

    # Studio configuration
    STUDIO_PG_META_URL         = "${var.postgrest_url}/pg"
    SUPABASE_URL               = var.supabase_url
    SUPABASE_PUBLIC_URL        = var.supabase_url
    SUPABASE_ANON_KEY          = var.supabase_anon_key
    SUPABASE_SERVICE_KEY       = var.supabase_service_role_key

    # Database connection for pg-meta
    POSTGRES_PASSWORD          = regex("://[^:]+:([^@]+)@", var.database_url)[0]

    # Internal service URLs
    GOTRUE_URL                 = var.gotrue_url
    POSTGREST_URL              = var.postgrest_url
    REALTIME_URL               = var.realtime_url
    STORAGE_URL                = var.storage_url

    # Next.js configuration
    NEXT_PUBLIC_SUPABASE_URL   = var.supabase_url
    NEXT_PUBLIC_SUPABASE_ANON_KEY = var.supabase_anon_key
    NEXT_ANALYTICS_BACKEND_PROVIDER = "postgres"

    # Clever Cloud Docker configuration
    CC_DOCKER_EXPOSED_HTTP_PORT = "3000"
    CC_HEALTH_CHECK_PATH        = "/api/profile"
  }

  lifecycle {
    ignore_changes = [
      deployment
    ]
  }
}
