output "app_id" {
  description = "Application ID"
  value       = clevercloud_docker.postgrest.id
}

output "public_url" {
  description = "Public PostgREST URL"
  value       = "https://${clevercloud_docker.postgrest.id}.cleverapps.io"
}

output "internal_url" {
  description = "Internal URL for service discovery"
  value       = "http://${clevercloud_docker.postgrest.id}.cleverapps.io:8080"
}
