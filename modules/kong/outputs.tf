output "app_id" {
  description = "Application ID"
  value       = clevercloud_docker.kong.id
}

output "public_url" {
  description = "Public Kong URL"
  value       = "https://${replace(clevercloud_docker.kong.id, "_", "-")}.cleverapps.io"
}

output "admin_url" {
  description = "Kong admin URL (internal)"
  value       = "http://${replace(clevercloud_docker.kong.id, "_", "-")}.cleverapps.io:8001"
}

output "internal_url" {
  description = "Internal URL for service discovery"
  value       = "http://${replace(clevercloud_docker.kong.id, "_", "-")}.cleverapps.io:8080"
}
