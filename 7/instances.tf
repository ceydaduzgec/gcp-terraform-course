# Look up the newest Debian 12 image
data "google_compute_image" "debian" {
  family  = "debian-12"
  project = "debian-cloud"
}

resource "google_compute_instance" "vm_instance" {
  name         = "${var.app_name}-instance"
  machine_type = "e2-micro"

  boot_disk {
    initialize_params {
      image = data.google_compute_image.debian.self_link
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
