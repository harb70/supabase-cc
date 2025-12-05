output "app_id" {
  description = "Application ID"
  value       = clevercloud_docker.supavisor.id
}

output "public_url" {
  description = "Public Supavisor URL"
  value       = "https://${replace(clevercloud_docker.supavisor.id, "_", "-")}.cleverapps.io"
}

output "internal_url" {
  description = "Internal URL for service discovery"
  value       = "http://${replace(clevercloud_docker.supavisor.id, "_", "-")}.cleverapps.io:8080"
}

output "pooled_connection_string" {
  description = "Pooled PostgreSQL connection string"
  value       = "postgresql://postgres@${replace(clevercloud_docker.supavisor.id, "_", "-")}.cleverapps.io:6543/postgres?pgbouncer=true"
  sensitive   = true
}
