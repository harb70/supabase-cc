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

variable "git_repository" {
  description = "Git repository URL with embedded credentials"
  type        = string
  sensitive   = true
}

variable "jwt_secret" {
  description = "JWT secret for token validation"
  type        = string
  sensitive   = true
}

variable "verify_jwt" {
  description = "Whether to verify JWT on incoming requests"
  type        = bool
  default     = true
}

variable "supabase_url" {
  description = "Supabase API URL (Kong URL)"
  type        = string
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

variable "database_url" {
  description = "PostgreSQL connection URL"
  type        = string
  sensitive   = true
}
