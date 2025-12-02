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

variable "jwt_secret" {
  description = "JWT secret"
  type        = string
  sensitive   = true
}

variable "gotrue_url" {
  description = "GoTrue internal URL"
  type        = string
}

variable "postgrest_url" {
  description = "PostgREST internal URL"
  type        = string
}

variable "realtime_url" {
  description = "Realtime internal URL"
  type        = string
}

variable "storage_url" {
  description = "Storage internal URL"
  type        = string
  default     = ""
}

variable "enable_storage" {
  description = "Enable storage routing"
  type        = bool
  default     = true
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
