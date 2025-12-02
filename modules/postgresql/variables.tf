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
  default     = "M"
}

variable "postgres_password" {
  description = "PostgreSQL password"
  type        = string
  sensitive   = true
}

variable "jwt_secret" {
  description = "JWT secret for Supabase"
  type        = string
  sensitive   = true
}

variable "docker_repository" {
  description = "Git repository containing the Dockerfile"
  type        = string
  default     = ""
}
