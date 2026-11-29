# NEW in Part 3: settings for Terraform itself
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
  name                    = "${var.app_name}-network" # = "terraform-network"
  auto_create_subnetworks = true
}

resource "google_compute_instance" "vm_instance" {
  name         = "${var.app_name}-instance" # = "terraform-instance"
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

  labels = {
    env = "test"
  }
}

output "instance_ip" {
  description = "External (public) IP address of the VM"
  value       = google_compute_instance.vm_instance.network_interface[0].access_config[0].nat_ip
}
