
output "vm_name" {
  description = "Atlantis VM name"
  value       = google_compute_instance.atlantis.name
}

output "internal_ip" {
  description = "Atlantis VM internal IP"
  value       = google_compute_instance.atlantis.network_interface[0].network_ip
}

output "external_ip" {
  description = "Atlantis VM external IP"
  value       = google_compute_instance.atlantis.network_interface[0].access_config[0].nat_ip
}
