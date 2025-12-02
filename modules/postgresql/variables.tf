variable "environment" {
  description = "Environment name"
  type        = string
}

variable "region" {
  description = "Clever Cloud region"
  type        = string
}

variable "plan" {
  description = "PostgreSQL plan (dev, s, m, l, xl, xxl)"
  type        = string
  default     = "m"
}
