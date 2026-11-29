output "image_name" {
  description = "The exact image the data source found"
  value       = data.google_compute_image.debian.name
}

output "instance_ip" {
  description = "External (public) IP address of the VM"
  value       = google_compute_instance.vm_instance.network_interface[0].access_config[0].nat_ip
}
