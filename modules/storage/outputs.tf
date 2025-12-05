output "app_id" {
  description = "Application ID"
  value       = clevercloud_docker.storage.id
}

output "public_url" {
  description = "Public Storage URL"
  value       = "https://${replace(clevercloud_docker.storage.id, "_", "-")}.cleverapps.io"
}

output "internal_url" {
  description = "Internal URL for service discovery"
  value       = "http://${replace(clevercloud_docker.storage.id, "_", "-")}.cleverapps.io:8080"
}
