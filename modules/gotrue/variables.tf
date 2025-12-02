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

variable "site_url" {
  description = "Frontend site URL"
  type        = string
}

variable "api_external_url" {
  description = "External API URL"
  type        = string
}

variable "smtp_host" {
  description = "SMTP host"
  type        = string
  default     = ""
}

variable "smtp_port" {
  description = "SMTP port"
  type        = number
  default     = 587
}

variable "smtp_user" {
  description = "SMTP user"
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
  description = "Disable signup"
  type        = bool
  default     = false
}

variable "mailer_autoconfirm" {
  description = "Auto-confirm emails"
  type        = bool
  default     = false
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
