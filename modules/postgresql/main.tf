terraform {
  required_providers {
    clevercloud = {
      source  = "CleverCloud/clevercloud"
      version = "~> 1.7"
    }
  }
}

# Addon PostgreSQL Clever Cloud (certifié HDS)
resource "clevercloud_postgresql" "database" {
  name   = "${var.environment}-supabase-db"
  region = var.region
  plan   = var.plan
}
