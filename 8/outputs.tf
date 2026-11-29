output "instance_ip" {
  description = "External (public) IP address of the VM"
  value       = module.compute_instance.instances_details[0].network_interface[0].access_config[0].nat_ip
}
