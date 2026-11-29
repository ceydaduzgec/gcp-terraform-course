# Part 3 – The terraform block: provider version and remote state

Start from your Part 2 code.

In Part 1 you saw `terraform.tfstate`, Terraform's memory. Right now it lives only on your laptop:
if you lose it, Terraform forgets what it created. And if a teammate runs `terraform apply` from their own
computer, they have a different state, so they would try to create everything again.

In this part you add a `terraform { }` block. It holds settings for **Terraform itself**, not for GCP.

## TODO

- [ ] Pin the google provider version with `required_providers`
- [ ] Create a GCS bucket for the state
- [ ] Add a `backend "gcs"` block and move your state into the bucket

## 1. Pin the provider version

Without a version, `terraform init` downloads the newest provider. A new major version can break your code,
so teams pin an exact version:

```hcl
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "8.12.0"
    }
  }
}
```

Open `.terraform.lock.hcl`. It records the exact provider version you use. This file **is** committed to git.

Docs: [Provider Requirements](https://developer.hashicorp.com/terraform/language/providers/requirements)

## 2. Remote state

1. Create the bucket **with gcloud, not Terraform**. Terraform needs the bucket before it can even start.
   ```bash
   gcloud storage buckets create gs://${PROJECT_ID}-tfstate --location=us-central1 --uniform-bucket-level-access
   gcloud storage buckets update gs://${PROJECT_ID}-tfstate --versioning   # keeps old versions of the state
   ```
2. Add a `backend "gcs"` block inside the same `terraform { }` block, with only a `prefix`:
   ```hcl
   backend "gcs" {
     prefix = "terraform/state"
   }
   ```
   Variables do **not** work in a backend block. You could write the bucket name directly,
   but every student has a different bucket, so we pass it at init time instead (*partial configuration*).
3. Move your local state into the bucket and install the pinned provider:
   ```bash
   terraform init -migrate-state -upgrade -backend-config="bucket=${PROJECT_ID}-tfstate"   # answer "yes"
   ```
   Terraform remembers the bucket in `.terraform/`, so you only pass it once.

Docs: [gcs backend](https://developer.hashicorp.com/terraform/language/backend/gcs), [partial configuration](https://developer.hashicorp.com/terraform/language/backend#partial-configuration)

## Check

```bash
gcloud storage ls gs://${PROJECT_ID}-tfstate/terraform/state/   # default.tfstate is here now
terraform plan                                                      # No changes.
```

Look at your local `terraform.tfstate`: it is empty now (0 bytes). Delete it and run `terraform plan` again. It still works. Why?

✅ Solution: [`main.tf`](main.tf)

➡️ Next: [Part 4 – Your own network and firewall](../4/README.md)
