variable "project_id" {
  description = "Your GCP project ID (set it in terraform.tfvars)"
  type        = string
}

variable "region" {
  description = "The GCP region"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "The GCP zone"
  type        = string
  default     = "us-central1-a"
}

variable "app_name" {
  description = "Prefix for resource names"
  type        = string
  default     = "terraform"
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

# CHANGED in Part 3: we create our own subnet, so no automatic subnets
resource "google_compute_network" "vpc_network" {
  name                    = "${var.app_name}-network"
  auto_create_subnetworks = false
}

# NEW in Part 3
resource "google_compute_subnetwork" "subnet" {
  name          = "${var.app_name}-subnet"
  ip_cidr_range = "10.0.1.0/24"
  region        = var.region
  network       = google_compute_network.vpc_network.id
}

# NEW in Part 3: allow HTTP and HTTPS from anywhere
resource "google_compute_firewall" "web" {
  name    = "${var.app_name}-allow-web"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }

  source_ranges = ["0.0.0.0/0"]
}

# NEW in Part 3: allow SSH from anywhere
resource "google_compute_firewall" "ssh" {
  name    = "${var.app_name}-allow-ssh"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["0.0.0.0/0"]
}

resource "google_compute_instance" "vm_instance" {
  name         = "${var.app_name}-instance"
  machine_type = "e2-micro"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.subnet.id # CHANGED in Part 3

    access_config {
      # An empty block gives the VM an ephemeral public IP
    }
  }

  labels = {
    env = "test"
  }
}

output "instance_ip" {
  description = "External (public) IP address of the VM"
  value       = google_compute_instance.vm_instance.network_interface[0].access_config[0].nat_ip
}
