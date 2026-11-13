
variable "project_id" {
  description = "Google Cloud project ID"
  type        = string
}

variable "zone" {
  description = "Compute Engine zone"
  type        = string
}

variable "machine_type" {
  description = "Atlantis VM machine type"
  type        = string
}

variable "service_account" {
  description = "Atlantis VM service account email"
  type        = string
}

variable "network_self_link" {
  description = "VPC network self link"
  type        = string
}

variable "subnet_self_link" {
  description = "Subnet self link"
  type        = string
}
