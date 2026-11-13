
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

# VPC module
module "vpc" {
  source = "./modules/vpc"

  project_id   = var.project_id
  region       = var.region
  network_name = var.network_name
  subnet_name  = var.subnet_name
  subnet_cidr  = var.subnet_cidr
}

# Compute module
module "compute" {
  source = "./modules/compute"

  project_id      = var.project_id
  zone            = var.zone
  machine_type    = var.machine_type
  service_account = var.atlantis_service_account

  network_self_link = module.vpc.network_self_link
  subnet_self_link  = module.vpc.subnet_self_link
}
