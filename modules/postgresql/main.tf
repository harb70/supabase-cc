terraform {
  required_providers {
    clevercloud = {
      source  = "CleverCloud/clevercloud"
      version = "~> 1.7"
    }
  }
}

resource "clevercloud_docker" "postgresql" {
  name   = "${var.environment}-supabase-postgres"
  region = var.region

  min_instance_count = 1
  max_instance_count = 1
  smallest_flavor    = var.flavor
  biggest_flavor     = var.flavor

  deployment {
    repository           = var.git_repository
    authentication_basic = var.git_auth
    commit               = "refs/heads/main"
    dockerfile           = "docker/postgresql/Dockerfile"
  }

  environment = {
    POSTGRES_USER                = "postgres"
    POSTGRES_DB                  = "postgres"
    POSTGRES_PASSWORD            = var.postgres_password
    POSTGRES_HOST_AUTH_METHOD    = "scram-sha-256"
    JWT_SECRET                   = var.jwt_secret
    CC_DOCKER_EXPOSED_HTTP_PORT  = "5432"
    CC_HEALTH_CHECK_PATH         = "/"
  }

  lifecycle {
    ignore_changes = [
      deployment
    ]
  }
}
