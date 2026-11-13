
terraform {
  backend "gcs" {
    bucket = "atlantis-terraform-state-796196176957"
    prefix = "terraform/state"
  }
}
