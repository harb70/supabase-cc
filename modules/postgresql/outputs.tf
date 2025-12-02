output "app_id" {
  description = "Application ID"
  value       = clevercloud_docker.postgresql.id
}

output "host" {
  description = "PostgreSQL host"
  value       = "${clevercloud_docker.postgresql.id}.cleverapps.io"
}

output "port" {
  description = "PostgreSQL port"
  value       = 5432
}

output "database" {
  description = "Database name"
  value       = "postgres"
}

output "user" {
  description = "Database user"
  value       = "postgres"
}

output "connection_string" {
  description = "PostgreSQL connection string"
  value       = "postgresql://postgres:${var.postgres_password}@${clevercloud_docker.postgresql.id}.cleverapps.io:5432/postgres"
  sensitive   = true
}

output "internal_url" {
  description = "Internal URL for service discovery"
  value       = "http://${clevercloud_docker.postgresql.id}.cleverapps.io:5432"
}
