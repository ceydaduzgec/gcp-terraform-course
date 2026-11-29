# NEW in Part 8: the hand-written google_compute_instance (and the image data source)
# is replaced by two modules from https://github.com/terraform-google-modules/terraform-google-vm

# 1) An instance template: the "recipe" for a VM
module "instance_template" {
  source  = "terraform-google-modules/vm/google//modules/instance_template"
  version = "~> 15.4"

  project_id   = var.project_id
  region       = var.region
  name_prefix  = "${var.app_name}-template"
  machine_type = "e2-micro"

  # The module looks up the newest image of this family by itself
  source_image_family  = "debian-12"
  source_image_project = "debian-cloud"
  disk_size_gb         = 10

  subnetwork         = google_compute_subnetwork.subnet.id
  subnetwork_project = var.project_id

  # By default the module creates a new service account (needs extra IAM permissions).
  # We don't need one for this demo.
  create_service_account = false
  service_account        = null

  labels = {
    env = "test"
  }

  startup_script = <<-SCRIPT
    #!/bin/bash
    apt-get update
    apt-get install -y apache2
    cat <<HTML > /var/www/html/index.html
    <html>
      <body>
        <h1>Hello from a Terraform module!</h1>
        <p>Hostname: $(hostname)</p>
      </body>
    </html>
    HTML
    systemctl enable --now apache2
  SCRIPT
}

# 2) VM(s) created from that template
module "compute_instance" {
  source  = "terraform-google-modules/vm/google//modules/compute_instance"
  version = "~> 15.4"

  project_id          = var.project_id
  region              = var.region
  zone                = var.zone
  subnetwork          = google_compute_subnetwork.subnet.id
  subnetwork_project  = var.project_id
  hostname            = "${var.app_name}-instance"
  num_instances       = 1
  instance_template   = module.instance_template.self_link
  deletion_protection = false

  # nat_ip = null gives the VM an ephemeral public IP
  access_config = [{
    nat_ip       = null
    network_tier = "PREMIUM"
  }]

  # Explicit dependency: nothing above references the firewall rules,
  # so without this Terraform could create the VM before the rules exist.
  depends_on = [
    google_compute_firewall.web,
    google_compute_firewall.ssh,
  ]
}
