terraform {
  required_providers {
    clevercloud = {
      source  = "CleverCloud/clevercloud"
      version = "~> 1.7"
    }
  }
}

resource "clevercloud_cellar" "storage" {
  name   = "${var.environment}-supabase-storage"
  region = var.region
}
