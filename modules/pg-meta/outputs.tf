output "app_id" {
  description = "Clever Cloud application ID"
  value       = clevercloud_docker.pg_meta.id
}

output "domain" {
  description = "Default domain"
  value       = "${replace(clevercloud_docker.pg_meta.id, "_", "-")}.cleverapps.io"
}

output "internal_url" {
  description = "Internal URL for pg-meta"
  value       = "https://${replace(clevercloud_docker.pg_meta.id, "_", "-")}.cleverapps.io"
}
