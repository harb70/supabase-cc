variable "organisation" {
  description = "Clever Cloud organisation ID"
  type        = string
}

variable "clever_token" {
  description = "Clever Cloud OAuth1 token"
  type        = string
  sensitive   = true
}

variable "clever_secret" {
  description = "Clever Cloud OAuth1 secret"
  type        = string
  sensitive   = true
}

variable "environment" {
  description = "Environment name (production, staging, development)"
  type        = string
  default     = "production"
}

variable "region" {
  description = "Clever Cloud region"
  type        = string
  default     = "par"
}

variable "postgres_password" {
  description = "PostgreSQL password. If not provided, will be auto-generated"
  type        = string
  sensitive   = true
  default     = ""
}

variable "jwt_secret" {
  description = "JWT secret (40+ characters). If not provided, will be auto-generated"
  type        = string
  sensitive   = true
  default     = ""
}

variable "anon_key" {
  description = "Supabase anonymous JWT key (generate with scripts/generate-secrets.sh)"
  type        = string
  sensitive   = true
}

variable "service_role_key" {
  description = "Supabase service role JWT key (generate with scripts/generate-secrets.sh)"
  type        = string
  sensitive   = true
}

variable "site_url" {
  description = "Frontend application URL"
  type        = string
}

variable "api_external_url" {
  description = "Public Supabase API URL (Kong endpoint)"
  type        = string
}

variable "smtp_host" {
  description = "SMTP server hostname"
  type        = string
  default     = ""
}

variable "smtp_port" {
  description = "SMTP server port"
  type        = number
  default     = 587
}

variable "smtp_user" {
  description = "SMTP username"
  type        = string
  default     = ""
}

variable "smtp_pass" {
  description = "SMTP password"
  type        = string
  sensitive   = true
  default     = ""
}

variable "disable_signup" {
  description = "Disable new user signups"
  type        = bool
  default     = false
}

variable "mailer_autoconfirm" {
  description = "Auto-confirm email addresses (skip verification)"
  type        = bool
  default     = false
}

variable "enable_storage" {
  description = "Enable Supabase Storage API"
  type        = bool
  default     = true
}

variable "enable_studio" {
  description = "Enable Supabase Studio Dashboard"
  type        = bool
  default     = false
}

variable "enable_functions" {
  description = "Enable Supabase Edge Functions"
  type        = bool
  default     = false
}

variable "dashboard_username" {
  description = "Username for Studio dashboard Basic Auth"
  type        = string
  default     = "admin"
}

variable "dashboard_password" {
  description = "Password for Studio dashboard Basic Auth"
  type        = string
  sensitive   = true
  default     = ""
}

variable "file_size_limit" {
  description = "Maximum file upload size in bytes"
  type        = number
  default     = 52428800 # 50MB
}

variable "cellar_plan" {
  description = "Cellar (S3) plan"
  type        = string
  default     = "cellar-s"
}

variable "postgresql_plan" {
  description = "PostgreSQL addon plan (dev, xs_sml, s_sml, m_sml, l_sml, xl_sml, xxl_sml, etc.)"
  type        = string
  default     = "m_sml"
}

variable "flavors" {
  description = "Instance flavors for Docker services"
  type = object({
    kong      = string
    gotrue    = string
    postgrest = string
    realtime  = string
    supavisor = string
    storage   = string
    functions = string
  })
  default = {
    kong      = "XS"
    gotrue    = "XS"
    postgrest = "XS"
    realtime  = "S"
    supavisor = "XS"
    storage   = "XS"
    functions = "XS"
  }
}

variable "git_repository" {
  description = "Git repository URL containing Dockerfiles"
  type        = string
  default     = "https://gitlab.com/gks-conseil/supabase-infrastructure.git"
}

variable "git_deploy_user" {
  description = "Git deploy token username"
  type        = string
  default     = "gitlab+deploy-token"
}

variable "git_deploy_token" {
  description = "Git deploy token for private repository access"
  type        = string
  sensitive   = true
}
