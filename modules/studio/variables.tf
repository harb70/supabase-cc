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

variable "supabase_url" {
  description = "Public Supabase API URL (Kong endpoint)"
  type        = string
}

variable "supabase_anon_key" {
  description = "Supabase anonymous key"
  type        = string
  sensitive   = true
}

variable "supabase_service_role_key" {
  description = "Supabase service role key"
  type        = string
  sensitive   = true
}

variable "gotrue_url" {
  description = "Internal GoTrue URL"
  type        = string
}

variable "postgrest_url" {
  description = "Internal PostgREST URL"
  type        = string
}

variable "realtime_url" {
  description = "Internal Realtime URL"
  type        = string
}

variable "storage_url" {
  description = "Internal Storage URL"
  type        = string
  default     = ""
}

variable "pg_meta_url" {
  description = "Internal pg-meta URL"
  type        = string
}

variable "db_host" {
  description = "PostgreSQL host"
  type        = string
}

variable "db_port" {
  description = "PostgreSQL port"
  type        = string
}

variable "db_name" {
  description = "PostgreSQL database name"
  type        = string
}

variable "db_password" {
  description = "PostgreSQL password"
  type        = string
  sensitive   = true
}

variable "jwt_secret" {
  description = "JWT secret"
  type        = string
  sensitive   = true
}

variable "git_repository" {
  description = "Git repository URL with embedded credentials"
  type        = string
  sensitive   = true
}
