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

variable "postgrest_url" {
  description = "PostgREST internal URL"
  type        = string
}

variable "jwt_secret" {
  description = "JWT secret"
  type        = string
  sensitive   = true
}

variable "anon_key" {
  description = "Supabase anonymous key"
  type        = string
  sensitive   = true
}

variable "service_role_key" {
  description = "Supabase service role key"
  type        = string
  sensitive   = true
}

variable "s3_endpoint" {
  description = "S3 endpoint (Cellar)"
  type        = string
}

variable "s3_bucket" {
  description = "S3 bucket name"
  type        = string
}

variable "s3_access_key" {
  description = "S3 access key"
  type        = string
  sensitive   = true
}

variable "s3_secret_key" {
  description = "S3 secret key"
  type        = string
  sensitive   = true
}

variable "file_size_limit" {
  description = "Maximum file size in bytes"
  type        = number
  default     = 52428800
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
