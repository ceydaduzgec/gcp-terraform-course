# Part 2 – Variables

Start from your Part 1 code. Right now the project ID, region and names are written directly in the code.
Variables let you change them without touching the code.

## TODO

- [ ] Add variables: `project_id` (no default), `region`, `zone` and `app_name` (default `"terraform"`)
- [ ] Use them in the `provider` block: `project = var.project_id`
- [ ] Build resource names from `app_name`: `name = "${var.app_name}-network"`
- [ ] Put your project ID in a `terraform.tfvars` file

## Hints

- A variable without a `default` is **required**. Terraform asks for it, or reads it from `terraform.tfvars`.
- `terraform.tfvars` is loaded automatically. It is in `.gitignore`, because every student has their own project ID.
- Docs: [Input Variables](https://developer.hashicorp.com/terraform/language/values/variables)

## Check

```bash
cp terraform.tfvars.example terraform.tfvars   # then edit it
terraform plan
```

🎯 The plan must say **`No changes.`** The names are the same as before (`"${var.app_name}-network"` = `"terraform-network"`),
so nothing in GCP changes. You only cleaned up the code. This is called a *refactor*.

Try `terraform plan -var="app_name=demo"`. What would happen?

✅ Solution: [`main.tf`](main.tf), [`terraform.tfvars.example`](terraform.tfvars.example)

➡️ Next: [Part 3 – Your own network and firewall](../3/README.md)
