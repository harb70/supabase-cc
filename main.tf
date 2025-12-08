terraform {
  required_version = ">= 1.6.0"

  required_providers {
    clevercloud = {
      source  = "CleverCloud/clevercloud"
      version = "~> 1.7"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "clevercloud" {
  organisation = var.organisation
  token        = var.clever_token
  secret       = var.clever_secret
}

locals {
  # Build authenticated repository URL for Clever Cloud
  # Format: https://user:token@gitlab.com/path/repo.git
  git_repo_parts      = regex("https://(.+)", var.git_repository)
  git_repository_auth = "https://${var.git_deploy_user}:${var.git_deploy_token}@${local.git_repo_parts[0]}"
}

module "config" {
  source = "./modules/config"

  organisation = var.organisation
  environment  = var.environment
  region       = var.region
  cellar_plan  = var.cellar_plan
}

module "postgresql" {
  source = "./modules/postgresql"

  environment = var.environment
  region      = var.region
  plan        = var.postgresql_plan

  depends_on = [module.config]
}

module "supavisor" {
  source = "./modules/supavisor"

  organisation    = var.organisation
  environment     = var.environment
  region          = var.region
  flavor          = var.flavors.supavisor
  database_url    = module.postgresql.connection_string
  jwt_secret      = local.jwt_secret
  secret_key_base = local.secret_key_base
  vault_enc_key   = local.vault_enc_key
  git_repository  = local.git_repository_auth

  depends_on = [module.postgresql]
}

module "gotrue" {
  source = "./modules/gotrue"

  organisation         = var.organisation
  environment          = var.environment
  region               = var.region
  flavor               = var.flavors.gotrue
  database_url         = module.postgresql.connection_string
  jwt_secret           = local.jwt_secret
  site_url             = var.site_url
  api_external_url     = var.api_external_url
  smtp_host            = var.smtp_host
  smtp_port            = var.smtp_port
  smtp_user            = var.smtp_user
  smtp_pass            = var.smtp_pass
  disable_signup       = var.disable_signup
  mailer_autoconfirm   = var.mailer_autoconfirm
  git_repository       = local.git_repository_auth

  depends_on = [module.postgresql]
}

module "postgrest" {
  source = "./modules/postgrest"

  organisation   = var.organisation
  environment    = var.environment
  region         = var.region
  flavor         = var.flavors.postgrest
  database_url   = module.postgresql.connection_string
  jwt_secret     = local.jwt_secret
  git_repository = local.git_repository_auth

  depends_on = [module.postgresql]
}

module "realtime" {
  source = "./modules/realtime"

  organisation    = var.organisation
  environment     = var.environment
  region          = var.region
  flavor          = var.flavors.realtime
  db_host         = module.postgresql.host
  db_port         = module.postgresql.port
  db_name         = module.postgresql.database
  db_user         = module.postgresql.user
  db_password     = module.postgresql.password
  jwt_secret      = local.jwt_secret
  secret_key_base = local.secret_key_base
  git_repository  = local.git_repository_auth

  depends_on = [module.postgresql]
}

module "storage" {
  count  = var.enable_storage ? 1 : 0
  source = "./modules/storage"

  organisation        = var.organisation
  environment         = var.environment
  region              = var.region
  flavor              = var.flavors.storage
  database_url        = module.postgresql.connection_string
  postgrest_url       = module.postgrest.internal_url
  jwt_secret          = local.jwt_secret
  anon_key            = var.anon_key
  service_role_key    = var.service_role_key
  s3_endpoint         = module.config.cellar_host
  s3_bucket           = module.config.cellar_bucket
  s3_access_key       = module.config.cellar_key_id
  s3_secret_key       = module.config.cellar_key_secret
  file_size_limit     = var.file_size_limit
  git_repository      = local.git_repository_auth

  depends_on = [module.postgrest, module.config]
}

module "pg_meta" {
  count  = var.enable_studio ? 1 : 0
  source = "./modules/pg-meta"

  organisation   = var.organisation
  environment    = var.environment
  region         = var.region
  flavor         = "XS"
  db_host        = module.postgresql.host
  db_port        = module.postgresql.port
  db_name        = module.postgresql.database
  db_user        = module.postgresql.user
  db_password    = module.postgresql.password
  git_repository = local.git_repository_auth

  depends_on = [module.postgresql]
}

module "studio" {
  count  = var.enable_studio ? 1 : 0
  source = "./modules/studio"

  organisation              = var.organisation
  environment               = var.environment
  region                    = var.region
  flavor                    = "XS"
  supabase_url              = var.api_external_url
  supabase_anon_key         = var.anon_key
  supabase_service_role_key = var.service_role_key
  gotrue_url                = module.gotrue.internal_url
  postgrest_url             = module.postgrest.internal_url
  realtime_url              = module.realtime.internal_url
  storage_url               = var.enable_storage ? module.storage[0].internal_url : ""
  pg_meta_url               = module.pg_meta[0].internal_url
  db_host                   = module.postgresql.host
  db_port                   = module.postgresql.port
  db_name                   = module.postgresql.database
  db_password               = module.postgresql.password
  jwt_secret                = local.jwt_secret
  git_repository            = local.git_repository_auth

  depends_on = [
    module.pg_meta,
    module.gotrue,
    module.postgrest,
    module.realtime,
    module.storage
  ]
}

module "edge_functions" {
  count  = var.enable_functions ? 1 : 0
  source = "./modules/edge-functions"

  organisation     = var.organisation
  environment      = var.environment
  region           = var.region
  flavor           = var.flavors.functions
  jwt_secret       = local.jwt_secret
  verify_jwt       = true
  supabase_url     = var.api_external_url
  anon_key         = var.anon_key
  service_role_key = var.service_role_key
  database_url     = module.postgresql.connection_string
  git_repository   = local.git_repository_auth

  depends_on = [module.postgresql]
}

module "kong" {
  source = "./modules/kong"

  organisation       = var.organisation
  environment        = var.environment
  region             = var.region
  flavor             = var.flavors.kong
  anon_key           = var.anon_key
  service_role_key   = var.service_role_key
  jwt_secret         = local.jwt_secret
  gotrue_url         = module.gotrue.internal_url
  postgrest_url      = module.postgrest.internal_url
  realtime_url       = module.realtime.internal_url
  storage_url        = var.enable_storage ? module.storage[0].internal_url : ""
  enable_storage     = var.enable_storage
  enable_functions   = var.enable_functions
  functions_url      = var.enable_functions ? module.edge_functions[0].internal_url : ""
  enable_studio      = var.enable_studio
  studio_url         = var.enable_studio ? module.studio[0].internal_url : ""
  pg_meta_url        = var.enable_studio ? module.pg_meta[0].internal_url : ""
  studio_username    = var.dashboard_username
  studio_password    = var.dashboard_password
  git_repository     = local.git_repository_auth

  depends_on = [
    module.gotrue,
    module.postgrest,
    module.realtime,
    module.storage,
    module.edge_functions,
    module.pg_meta,
    module.studio
  ]
}
