# Part 7 – Remote state

Start from your Part 6 code.

Right now `terraform.tfstate` is on your laptop. If you lose your laptop, Terraform forgets what it created.
And if a teammate runs `terraform apply` from their own computer, they have a different state, so they
would try to create everything again. The fix is to keep the state in a shared place: a GCS bucket.

## TODO

- [ ] Create a bucket for the state
- [ ] Add a `backend "gcs"` block and move your state into the bucket

## Steps

1. Create the bucket **with gcloud, not Terraform**. Terraform needs the bucket before it can even start.
   ```bash
   gcloud storage buckets create gs://${PROJECT_ID}-tfstate --location=us-central1 --uniform-bucket-level-access
   gcloud storage buckets update gs://${PROJECT_ID}-tfstate --versioning   # keeps old versions of the state
   ```
2. Add a `backend "gcs"` block inside the `terraform { }` block in `main.tf`, with only a `prefix`:
   ```hcl
   backend "gcs" {
     prefix = "terraform/state"
   }
   ```
   Variables do **not** work in a backend block. You could write the bucket name directly,
   but every student has a different bucket, so we pass it at init time instead (*partial configuration*).
3. Move your local state into the bucket:
   ```bash
   terraform init -migrate-state -backend-config="bucket=${PROJECT_ID}-tfstate"   # answer "yes"
   ```
   Terraform remembers the bucket in `.terraform/`, so you only pass it once.

Docs: [gcs backend](https://developer.hashicorp.com/terraform/language/backend/gcs), [partial configuration](https://developer.hashicorp.com/terraform/language/backend#partial-configuration)

## Check

```bash
gcloud storage ls gs://${PROJECT_ID}-tfstate/terraform/state/   # default.tfstate is here now
terraform plan                                                      # No changes.
```

Look at your local `terraform.tfstate`: it is empty now (0 bytes). Delete it and run `terraform plan` again. It still works. Why?

✅ Solution: the `.tf` files in this folder

➡️ Next: [Part 8 – Modules](../8/README.md)
