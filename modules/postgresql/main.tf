terraform {
  required_providers {
    clevercloud = {
      source  = "CleverCloud/clevercloud"
      version = "~> 1.7"
    }
  }
}

# Addon PostgreSQL Clever Cloud (certifié HDS)
# Créé manuellement dans la console, géré par Terraform via import
resource "clevercloud_postgresql" "database" {
  name   = "${var.environment}-supabase-db"
  region = var.region
  plan   = var.plan

  lifecycle {
    # Empêcher la recréation accidentelle
    prevent_destroy = true
    # Ignorer les changements qui forceraient une recréation
    ignore_changes = [plan, encryption]
  }
}
