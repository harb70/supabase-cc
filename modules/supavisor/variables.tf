variable "organisation" {
  description = "Clever Cloud organisation ID"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "region" {
  description = "Clever Cloud region"
  type        = string
}

variable "flavor" {
  description = "Instance flavor"
  type        = string
  default     = "XS"
}

variable "database_url" {
  description = "PostgreSQL connection URL"
  type        = string
  sensitive   = true
}

variable "jwt_secret" {
  description = "JWT secret"
  type        = string
  sensitive   = true
}

variable "secret_key_base" {
  description = "Elixir secret key base (64 chars)"
  type        = string
  sensitive   = true
}

variable "vault_enc_key" {
  description = "Vault encryption key (32 bytes base64)"
  type        = string
  sensitive   = true
}

variable "git_repository" {
  description = "Git repository URL containing the Dockerfile"
  type        = string
}

variable "git_auth" {
  description = "Git authentication (user:token)"
  type        = string
  sensitive   = true
}
