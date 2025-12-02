output "app_id" {
  description = "Application ID"
  value       = clevercloud_docker.gotrue.id
}

output "public_url" {
  description = "Public GoTrue URL"
  value       = "https://${clevercloud_docker.gotrue.id}.cleverapps.io"
}

output "internal_url" {
  description = "Internal URL for service discovery"
  value       = "http://${clevercloud_docker.gotrue.id}.cleverapps.io:8080"
}
