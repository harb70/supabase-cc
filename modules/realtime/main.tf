terraform {
  required_providers {
    clevercloud = {
      source  = "CleverCloud/clevercloud"
      version = "~> 1.7"
    }
  }
}

resource "clevercloud_docker" "realtime" {
  name   = "${var.environment}-supabase-realtime"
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
    CC_DOCKERFILE              = "docker/realtime/Dockerfile"
    PORT                       = "8080"
    DB_HOST                    = var.db_host
    DB_PORT                    = tostring(var.db_port)
    DB_USER                    = var.db_user
    DB_PASSWORD                = var.db_password
    DB_NAME                    = var.db_name
    DB_SSL                     = "false"
    DB_AFTER_CONNECT_QUERY     = "SET search_path TO _realtime"
    DB_ENC_KEY                 = "supabaserealtime"
    SECRET_KEY_BASE            = var.secret_key_base
    API_JWT_SECRET             = var.jwt_secret
    APP_NAME                   = "realtime"
    FLY_ALLOC_ID               = "${var.environment}-realtime-1"
    FLY_APP_NAME               = "${var.environment}-supabase-realtime"
    REPLICATION_MODE           = "RLS"
    REPLICATION_POLL_INTERVAL  = "100"
    SECURE_CHANNELS            = "true"
    SLOT_NAME                  = "supabase_realtime_rls"
    TEMPORARY_SLOT             = "true"
    SEED_SELF_HOST             = "true"
    RUN_JANITOR                = "true"
    DNS_NODES                  = ""
    RLIMIT_NOFILE              = ""
    ERL_AFLAGS                 = "-proto_dist inet_tcp"
    ENABLE_TAILSCALE           = "false"
    CC_DOCKER_EXPOSED_HTTP_PORT = "8080"
    CC_HEALTH_CHECK_PATH       = "/"
  }

  lifecycle {
    ignore_changes = [
      deployment
    ]
  }
}
