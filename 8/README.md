# Part 8 – Modules

Start from your Part 7 code. A **module** is reusable Terraform code, often written by someone else.
Google keeps official modules here: https://github.com/orgs/terraform-google-modules/repositories

## TODO

- [ ] Replace your `google_compute_instance` with the [terraform-google-vm](https://registry.terraform.io/modules/terraform-google-modules/vm/google/latest) modules:
  - `modules/instance_template`: the "recipe" for the VM (machine type, image, startup script)
  - `modules/compute_instance`: creates VMs from that template
- [ ] Keep the same result: `e2-micro`, Debian 12, the apache2 startup script, a public IP
- [ ] Update the `instance_ip` output to read from the module
- [ ] Add `depends_on` so the VM is created after the firewall rules

## Hints

- Every module call needs a `source` and a `version`.
- Read the module's **Inputs** and **Outputs** tabs on the Terraform Registry.
- The module's defaults are not what we want: `n1-standard-1`, a 100 GB disk, Rocky Linux, and it creates a new
  service account. Set `machine_type`, `disk_size_gb`, `source_image_family`, `source_image_project` and `create_service_account = false`.
- The template module finds the image by itself, so you don't need your image data source any more.
- After you add a module, run `terraform init` again. It downloads the module code into `.terraform/modules/`.
- The module's `instances_details` output is marked **sensitive**, so Terraform refuses to print anything taken from it
  (`Error: Output refers to sensitive values`). A public IP is not a secret, so wrap it with
  [`nonsensitive()`](https://developer.hashicorp.com/terraform/language/functions/nonsensitive).

### About depends_on

Terraform usually finds the right order by itself: if B references A, A is created first (*implicit* dependency, Part 0).
The VM never references the firewall rules, so Terraform may create them in parallel. `depends_on` adds an
*explicit* dependency. Use it only when there is no reference to rely on.

## Check

```bash
terraform init
terraform plan    # the old VM is destroyed, a template and a new VM (terraform-instance-001) are created
terraform apply
curl http://$(terraform output -raw instance_ip)
```

✅ Solution: the `.tf` files in this folder

## 🧹 Clean up

```bash
terraform destroy
gcloud storage rm -r gs://${PROJECT_ID}-tfstate   # you created the state bucket by hand, so delete it by hand
```

🎓 Done! You built a web server on GCP from scratch with Terraform.
