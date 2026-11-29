output "instance_ip" {
  description = "External (public) IP address of the VM"
  # The module marks instances_details as sensitive (it includes the VM metadata).
  # A public IP is not a secret, so we tell Terraform it is OK to show it.
  value = nonsensitive(module.compute_instance.instances_details[0].network_interface[0].access_config[0].nat_ip)
}
