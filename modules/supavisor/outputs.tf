output "app_id" {
  description = "Application ID"
  value       = clevercloud_docker.supavisor.id
}

output "public_url" {
  description = "Public Supavisor URL"
  value       = "https://${clevercloud_docker.supavisor.id}.cleverapps.io"
}

output "internal_url" {
  description = "Internal URL for service discovery"
  value       = "http://${clevercloud_docker.supavisor.id}.cleverapps.io:8080"
}

output "pooled_connection_string" {
  description = "Pooled PostgreSQL connection string"
  value       = "postgresql://postgres@${clevercloud_docker.supavisor.id}.cleverapps.io:6543/postgres?pgbouncer=true"
  sensitive   = true
}
