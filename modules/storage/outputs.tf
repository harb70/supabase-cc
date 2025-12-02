output "app_id" {
  description = "Application ID"
  value       = clevercloud_docker.storage.id
}

output "public_url" {
  description = "Public Storage URL"
  value       = "https://${clevercloud_docker.storage.id}.cleverapps.io"
}

output "internal_url" {
  description = "Internal URL for service discovery"
  value       = "http://${clevercloud_docker.storage.id}.cleverapps.io:8080"
}
