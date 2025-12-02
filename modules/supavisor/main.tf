terraform {
  required_providers {
    clevercloud = {
      source  = "CleverCloud/clevercloud"
      version = "~> 1.7"
    }
  }
}

resource "clevercloud_docker" "supavisor" {
  name   = "${var.environment}-supabase-pooler"
  region = var.region

  min_instance_count = 1
  max_instance_count = 1
  smallest_flavor    = var.flavor
  biggest_flavor     = var.flavor

  deployment {
    repository           = var.git_repository
    authentication_basic = var.git_auth
    commit               = "refs/heads/main"
    dockerfile           = "docker/supavisor/Dockerfile"
  }

  environment = {
    PORT                        = "8080"
    DATABASE_URL                = var.database_url
    CLUSTER_POSTGRES            = "true"
    SECRET_KEY_BASE             = var.secret_key_base
    VAULT_ENC_KEY               = var.vault_enc_key
    API_JWT_SECRET              = var.jwt_secret
    METRICS_JWT_SECRET          = var.jwt_secret
    REGION                      = var.region
    FLY_ALLOC_ID                = "${var.environment}-supavisor-1"
    FLY_APP_NAME                = "${var.environment}-supabase-pooler"
    ERL_AFLAGS                  = "-proto_dist inet_tcp"
    CC_DOCKER_EXPOSED_HTTP_PORT = "8080"
    CC_HEALTH_CHECK_PATH        = "/api/health"
  }

  lifecycle {
    ignore_changes = [
      deployment
    ]
  }
}
