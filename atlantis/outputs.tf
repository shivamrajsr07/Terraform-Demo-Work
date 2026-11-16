
output "atlantis_vm_name" {
  description = "Atlantis virtual machine name"
  value       = module.compute.vm_name
}

output "atlantis_vm_internal_ip" {
  description = "Atlantis VM internal IP"
  value       = module.compute.internal_ip
}

output "atlantis_vm_external_ip" {
  description = "Atlantis VM external IP"
  value       = module.compute.external_ip
}

output "atlantis_vpc_name" {
  description = "Atlantis VPC name"
  value       = module.vpc.network_name
}

output "atlantis_subnet_name" {
  description = "Atlantis subnet name"
  value       = module.vpc.subnet_name
}

output "atlantis_subnet_cidr" {
  description = "CIDR range of the Atlantis subnet"
  value       = var.subnet_cidr
}
