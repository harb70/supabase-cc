output "app_id" {
  description = "Application ID"
  value       = clevercloud_docker.gotrue.id
}

output "public_url" {
  description = "Public GoTrue URL"
  value       = "https://${replace(clevercloud_docker.gotrue.id, "_", "-")}.cleverapps.io"
}

output "internal_url" {
  description = "Internal URL for service discovery"
  value       = "http://${replace(clevercloud_docker.gotrue.id, "_", "-")}.cleverapps.io:8080"
}
