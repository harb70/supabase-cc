output "app_id" {
  description = "Application ID"
  value       = clevercloud_docker.edge_functions.id
}

output "public_url" {
  description = "Public Edge Functions URL"
  value       = "https://${replace(clevercloud_docker.edge_functions.id, "_", "-")}.cleverapps.io"
}

output "internal_url" {
  description = "Internal URL for service discovery"
  value       = "https://${replace(clevercloud_docker.edge_functions.id, "_", "-")}.cleverapps.io"
}
