
variable "project_id" {
  description = "Google Cloud project ID"
  type        = string
  default     = "project-3a0d2ee4-dd28-4423-ad1"
}

variable "region" {
  description = "Google Cloud deployment region"
  type        = string
  default     = "asia-south1"
}

variable "bucket_name" {
  description = "Name of the demo storage bucket"
  type        = string
  default     = "shivam-terraform-demo-unique-2026"
}

variable "bucket_location" {
  description = "Location of the demo storage bucket"
  type        = string
  default     = "ASIA-SOUTH1"
}
