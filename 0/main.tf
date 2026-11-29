provider "google" {
  project = "YOUR_PROJECT_ID" # Replace with your own GCP project ID
  region  = "us-central1"     # The region where resources will be created
  zone    = "us-central1-a"   # The zone where resources will be created
}

resource "google_compute_network" "vpc_network" {
  name                    = "terraform-network"
  auto_create_subnetworks = true # GCP creates one subnet per region automatically
}

resource "google_compute_instance" "vm_instance" {
  name         = "terraform-instance"
  machine_type = "e2-micro"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    network = google_compute_network.vpc_network.id

    access_config {
      # An empty block gives the VM an ephemeral public IP
    }
  }
}
