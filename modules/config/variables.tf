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

variable "cellar_plan" {
  description = "Cellar (S3) plan"
  type        = string
  default     = "cellar-s"
}
