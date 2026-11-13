
output "network_self_link" {
  description = "VPC network self link"
  value       = google_compute_network.atlantis_vpc.self_link
}

output "subnet_self_link" {
  description = "Subnet self link"
  value       = google_compute_subnetwork.atlantis_subnet.self_link
}

output "network_name" {
  value = google_compute_network.atlantis_vpc.name
}

output "subnet_name" {
  value = google_compute_subnetwork.atlantis_subnet.name
}
