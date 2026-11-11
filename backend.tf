
terraform {
  backend "gcs" {
    bucket = "terraform-state-shivam-demo-2026-unique"
    prefix = "terraform/state"
  }
}
