output "app_id" {
  description = "Application ID"
  value       = clevercloud_docker.kong.id
}

output "public_url" {
  description = "Public Kong URL"
  value       = "https://${clevercloud_docker.kong.id}.cleverapps.io"
}

output "admin_url" {
  description = "Kong admin URL (internal)"
  value       = "http://${clevercloud_docker.kong.id}.cleverapps.io:8001"
}

output "internal_url" {
  description = "Internal URL for service discovery"
  value       = "http://${clevercloud_docker.kong.id}.cleverapps.io:8080"
}
