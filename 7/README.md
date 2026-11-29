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
   gcloud storage buckets create gs://YOUR_PROJECT_ID-tfstate --location=us-central1 --uniform-bucket-level-access
   gcloud storage buckets update gs://YOUR_PROJECT_ID-tfstate --versioning   # keeps old versions of the state
   ```
2. Add a `backend "gcs"` block inside the `terraform { }` block in `main.tf`.
   Variables do **not** work here, so write the bucket name directly.
3. Move your local state into the bucket:
   ```bash
   terraform init -migrate-state   # answer "yes"
   ```

Docs: [gcs backend](https://developer.hashicorp.com/terraform/language/backend/gcs)

## Check

```bash
gcloud storage ls gs://YOUR_PROJECT_ID-tfstate/terraform/state/   # default.tfstate is here now
terraform plan                                                      # No changes.
```

Bonus: delete your local `terraform.tfstate` and run `terraform plan` again. It still works. Why?

✅ Solution: the `.tf` files in this folder

➡️ Next: [Part 8 – Modules](../8/README.md)
