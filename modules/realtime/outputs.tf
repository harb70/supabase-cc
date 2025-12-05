output "app_id" {
  description = "Application ID"
  value       = clevercloud_docker.realtime.id
}

output "public_url" {
  description = "Public Realtime URL"
  value       = "https://${replace(clevercloud_docker.realtime.id, "_", "-")}.cleverapps.io"
}

output "internal_url" {
  description = "Internal URL for service discovery"
  value       = "http://${replace(clevercloud_docker.realtime.id, "_", "-")}.cleverapps.io:8080"
}

output "websocket_url" {
  description = "WebSocket URL"
  value       = "wss://${replace(clevercloud_docker.realtime.id, "_", "-")}.cleverapps.io/socket"
}
