output "addon_id" {
  description = "PostgreSQL Addon ID"
  value       = clevercloud_postgresql.database.id
}

output "host" {
  description = "PostgreSQL host"
  value       = clevercloud_postgresql.database.host
}

output "port" {
  description = "PostgreSQL port"
  value       = clevercloud_postgresql.database.port
}

output "database" {
  description = "Database name"
  value       = clevercloud_postgresql.database.database
}

output "user" {
  description = "Database user"
  value       = clevercloud_postgresql.database.user
}

output "password" {
  description = "Database password"
  value       = clevercloud_postgresql.database.password
  sensitive   = true
}

output "connection_string" {
  description = "PostgreSQL connection string"
  value       = "postgresql://${clevercloud_postgresql.database.user}:${clevercloud_postgresql.database.password}@${clevercloud_postgresql.database.host}:${clevercloud_postgresql.database.port}/${clevercloud_postgresql.database.database}"
  sensitive   = true
}
