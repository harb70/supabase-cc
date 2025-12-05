output "app_id" {
  description = "Clever Cloud application ID"
  value       = clevercloud_docker.studio.id
}

output "domain" {
  description = "Default domain"
  value       = "${clevercloud_docker.studio.id}.cleverapps.io"
}

output "internal_url" {
  description = "Internal URL for Studio"
  value       = "https://${clevercloud_docker.studio.id}.cleverapps.io"
}
