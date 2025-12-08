terraform {
  required_providers {
    clevercloud = {
      source  = "CleverCloud/clevercloud"
      version = "~> 1.7"
    }
  }
}

resource "clevercloud_docker" "edge_functions" {
  name   = "${var.environment}-supabase-functions"
  region = var.region

  min_instance_count = 1
  max_instance_count = 2
  smallest_flavor    = var.flavor
  biggest_flavor     = var.flavor

  deployment {
    repository = var.git_repository
    commit     = "refs/heads/master"
  }

  environment = {
    CC_DOCKERFILE              = "docker/edge-functions/Dockerfile"
    CC_DOCKER_EXPOSED_HTTP_PORT = "9000"

    # JWT Configuration
    JWT_SECRET                 = var.jwt_secret
    VERIFY_JWT                 = var.verify_jwt ? "true" : "false"

    # Supabase URLs and Keys
    SUPABASE_URL               = var.supabase_url
    SUPABASE_ANON_KEY          = var.anon_key
    SUPABASE_SERVICE_ROLE_KEY  = var.service_role_key
    SUPABASE_DB_URL            = var.database_url
  }

  lifecycle {
    ignore_changes = [
      deployment
    ]
  }
}
