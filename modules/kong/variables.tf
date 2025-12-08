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

variable "enable_functions" {
  description = "Enable edge functions routing"
  type        = bool
  default     = false
}

variable "functions_url" {
  description = "Edge Functions internal URL"
  type        = string
  default     = ""
}

variable "enable_studio" {
  description = "Enable studio routing with basic auth"
  type        = bool
  default     = false
}

variable "studio_url" {
  description = "Studio internal URL"
  type        = string
  default     = ""
}

variable "pg_meta_url" {
  description = "pg-meta internal URL"
  type        = string
  default     = ""
}

variable "studio_username" {
  description = "Basic auth username for Studio"
  type        = string
  default     = "admin"
}

variable "studio_password" {
  description = "Basic auth password for Studio"
  type        = string
  sensitive   = true
  default     = ""
}

variable "git_repository" {
  description = "Git repository URL with embedded credentials"
  type        = string
  sensitive   = true
}
