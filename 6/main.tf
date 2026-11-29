terraform {
  # Pin the provider version so everyone uses the same one
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "8.12.0"
    }
  }

  # Store the state file in a GCS bucket instead of on your laptop.
  # Variables cannot be used in this block. The bucket name is given at init time:
  #   terraform init -backend-config="bucket=${PROJECT_ID}-tfstate"
  backend "gcs" {
    prefix = "terraform/state"
  }
}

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

resource "google_compute_network" "vpc_network" {
  name                    = "${var.app_name}-network"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnet" {
  name          = "${var.app_name}-subnet"
  ip_cidr_range = "10.0.1.0/24"
  region        = var.region
  network       = google_compute_network.vpc_network.id
}

resource "google_compute_firewall" "web" {
  name    = "${var.app_name}-allow-web"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }

  source_ranges = ["0.0.0.0/0"]
}

resource "google_compute_firewall" "ssh" {
  name    = "${var.app_name}-allow-ssh"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["0.0.0.0/0"]
}

# NEW in Part 6: look up the newest Debian 12 image instead of hardcoding it
data "google_compute_image" "debian" {
  family  = "debian-12"
  project = "debian-cloud"
}

resource "google_compute_instance" "vm_instance" {
  name         = "${var.app_name}-instance"
  machine_type = "e2-micro"

  boot_disk {
    initialize_params {
      image = data.google_compute_image.debian.self_link # CHANGED in Part 6
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.subnet.id

    access_config {
      # An empty block gives the VM an ephemeral public IP
    }
  }

  labels = {
    env = "test"
  }

  # Runs once when the VM boots for the first time
  metadata_startup_script = <<-SCRIPT
    #!/bin/bash
    apt-get update
    apt-get install -y apache2
    cat <<HTML > /var/www/html/index.html
    <html>
      <body>
        <h1>Hello from Terraform on GCP!</h1>
        <p>Hostname: $(hostname)</p>
      </body>
    </html>
    HTML
    systemctl enable --now apache2
  SCRIPT
}

# NEW in Part 6
output "image_name" {
  description = "The exact image the data source found"
  value       = data.google_compute_image.debian.name
}

output "instance_ip" {
  description = "External (public) IP address of the VM"
  value       = google_compute_instance.vm_instance.network_interface[0].access_config[0].nat_ip
}
