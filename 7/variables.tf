variable "project_id" {
  description = "Your GCP project ID (set it in terraform.tfvars)"
  type        = string
}

variable "region" {
  description = "The GCP region"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "The GCP zone"
  type        = string
  default     = "us-central1-a"
}

variable "app_name" {
  description = "Prefix for resource names"
  type        = string
  default     = "terraform"
}
