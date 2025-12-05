output "app_id" {
  description = "Clever Cloud application ID"
  value       = clevercloud_docker.pg_meta.id
}

output "domain" {
  description = "Default domain"
  value       = "${clevercloud_docker.pg_meta.id}.cleverapps.io"
}

output "internal_url" {
  description = "Internal URL for pg-meta"
  value       = "http://${clevercloud_docker.pg_meta.id}.cleverapps.io"
}
