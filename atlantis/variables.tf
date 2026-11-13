
variable "project_id" {
  description = "Google Cloud project ID"
  type        = string
  default     = "project-3a0d2ee4-dd28-4423-ad1"
}

variable "region" {
  description = "Google Cloud region"
  type        = string
  default     = "asia-south1"
}

variable "zone" {
  description = "Google Cloud zone"
  type        = string
  default     = "asia-south1-a"
}

variable "machine_type" {
  description = "Atlantis VM machine type"
  type        = string
  default     = "e2-medium"
}

variable "atlantis_service_account" {
  description = "Atlantis Google service account"
  type        = string
  default     = "atlantis-sa@project-3a0d2ee4-dd28-4423-ad1.iam.gserviceaccount.com"
}

variable "network_name" {
  description = "Atlantis VPC network"
  type        = string
  default     = "atlantis-vpc"
}

variable "subnet_name" {
  description = "Atlantis subnet"
  type        = string
  default     = "atlantis-subnet"
}
variable "subnet_cidr" {
  description = "CIDR range for the Atlantis subnet"
  type        = string
  default     = "10.0.1.0/24"
}