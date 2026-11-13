
resource "google_compute_network" "atlantis_vpc" {
  name                    = var.network_name
  project                 = var.project_id
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
}

resource "google_compute_subnetwork" "atlantis_subnet" {
  name          = var.subnet_name
  project       = var.project_id
  region        = var.region
  network       = google_compute_network.atlantis_vpc.id
  ip_cidr_range = var.subnet_cidr
}

resource "google_compute_firewall" "allow_iap_ssh" {
  name      = "atlantis-allow-iap-ssh"
  project   = var.project_id
  network   = google_compute_network.atlantis_vpc.name
  direction = "INGRESS"

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["35.235.240.0/20"]
  target_tags   = ["allow-iap-ssh"]
}
