terraform {
  required_providers {
    clevercloud = {
      source  = "CleverCloud/clevercloud"
      version = "~> 1.7"
    }
  }
}

resource "clevercloud_docker" "storage" {
  name   = "${var.environment}-supabase-storage"
  region = var.region

  min_instance_count = 1
  max_instance_count = 2
  smallest_flavor    = var.flavor
  biggest_flavor     = var.flavor

  deployment {
    repository           = var.git_repository
    authentication_basic = var.git_auth
    commit               = "refs/heads/main"
    dockerfile           = "docker/storage/Dockerfile"
  }

  environment = {
    PORT                         = "8080"
    SERVER_PORT                  = "8080"
    ANON_KEY                     = var.anon_key
    SERVICE_KEY                  = var.service_role_key
    POSTGREST_URL                = var.postgrest_url
    DATABASE_URL                 = var.database_url
    PGRST_JWT_SECRET             = var.jwt_secret
    STORAGE_BACKEND              = "s3"
    GLOBAL_S3_BUCKET             = var.s3_bucket
    GLOBAL_S3_ENDPOINT           = var.s3_endpoint
    GLOBAL_S3_PROTOCOL           = "https"
    GLOBAL_S3_FORCE_PATH_STYLE   = "true"
    AWS_ACCESS_KEY_ID            = var.s3_access_key
    AWS_SECRET_ACCESS_KEY        = var.s3_secret_key
    REGION                       = "auto"
    FILE_SIZE_LIMIT              = tostring(var.file_size_limit)
    STORAGE_FILE_PATH            = "/var/lib/storage"
    TENANT_ID                    = "default"
    IS_MULTITENANT               = "false"
    ENABLE_IMAGE_TRANSFORMATION  = "true"
    IMGPROXY_URL                 = ""
    CC_DOCKER_EXPOSED_HTTP_PORT  = "8080"
    CC_HEALTH_CHECK_PATH         = "/status"
  }

  lifecycle {
    ignore_changes = [
      deployment
    ]
  }
}
