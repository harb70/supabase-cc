output "cellar_id" {
  description = "Cellar addon ID"
  value       = clevercloud_cellar.storage.id
}

output "cellar_host" {
  description = "Cellar S3 endpoint"
  value       = clevercloud_cellar.storage.host
}

output "cellar_bucket" {
  description = "Cellar bucket name"
  value       = clevercloud_cellar.storage.id
}

output "cellar_key_id" {
  description = "Cellar access key ID"
  value       = clevercloud_cellar.storage.key_id
  sensitive   = true
}

output "cellar_key_secret" {
  description = "Cellar secret access key"
  value       = clevercloud_cellar.storage.key_secret
  sensitive   = true
}
