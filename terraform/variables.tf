variable "project_id" {
  description = "GCP project ID"
  type        = string
  default     = "sre-task-beherabikash"
}

variable "region" {
  description = "Default region"
  type        = string
  default     = "us-central1"
}

variable "bucket_name" {
  description = "Globally unique bucket name for the website"
  type        = string
  default     = "beherabikash-sre-task-1-site"
}
