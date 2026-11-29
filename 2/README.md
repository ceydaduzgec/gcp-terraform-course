# Part 2 – Variables

Start from your Part 1 code. Right now the project ID, region and names are written directly in the code.
Variables let you change them without touching the code.

## TODO

- [ ] Add variables: `project_id` (no default), `region`, `zone` and `app_name` (default `"terraform"`)
- [ ] Use them in the `provider` block: `project = var.project_id`
- [ ] Build resource names from `app_name`: `name = "${var.app_name}-network"`
- [ ] Give `project_id` a value (see below)

## Giving a value to a variable

A variable without a `default` is **required**. There are several ways to give it a value:

| Way | Example | When to use |
|---|---|---|
| Environment variable | `export TF_VAR_project_id=$PROJECT_ID` | You already did this in the setup, so it just works |
| `terraform.tfvars` file | `project_id = "my-project"` | Values you want to keep in a file (loaded automatically) |
| Command line | `terraform plan -var="project_id=my-project"` | Quick one-time tests |
| Nothing | Terraform asks you interactively | Never in real life 🙂 |

An example file is in this folder: [`terraform.tfvars.example`](terraform.tfvars.example).
`terraform.tfvars` is in `.gitignore`, because every student has their own project ID.

Docs: [Input Variables](https://developer.hashicorp.com/terraform/language/values/variables)

## Check

```bash
echo $TF_VAR_project_id   # should print your project ID
terraform plan
```

🎯 The plan must say **`No changes.`** The names are the same as before (`"${var.app_name}-network"` = `"terraform-network"`),
so nothing in GCP changes. You only cleaned up the code. This is called a *refactor*.

Try `terraform plan -var="app_name=demo"`. What would happen?

✅ Solution: [`main.tf`](main.tf), [`terraform.tfvars.example`](terraform.tfvars.example)

➡️ Next: [Part 3 – Your own network and firewall](../3/README.md)
