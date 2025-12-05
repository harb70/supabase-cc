terraform {
  required_providers {
    clevercloud = {
      source  = "CleverCloud/clevercloud"
      version = "~> 1.7"
    }
  }
}

resource "clevercloud_docker" "pg_meta" {
  name   = "${var.environment}-supabase-meta"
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
    CC_DOCKERFILE = "docker/pg-meta/Dockerfile"

    # PostgreSQL connection
    PG_META_PORT        = "8080"
    PG_META_DB_HOST     = var.db_host
    PG_META_DB_PORT     = var.db_port
    PG_META_DB_NAME     = var.db_name
    PG_META_DB_USER     = var.db_user
    PG_META_DB_PASSWORD = var.db_password
    PG_META_DB_SSL_MODE = "require"

    # Clever Cloud Docker configuration
    CC_DOCKER_EXPOSED_HTTP_PORT = "8080"
    CC_HEALTH_CHECK_PATH        = "/health"
  }

  lifecycle {
    ignore_changes = [
      deployment
    ]
  }
}
