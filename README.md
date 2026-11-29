# GCP Terraform Hands-on

A step-by-step hands-on course: you build a web server on Google Cloud with Terraform, one small step at a time.

## How this course works

- Every folder is one **part**. Each part has a `README.md` with the TODOs and hints.
- The `.tf` files in each folder are the **solution** of that part.
- You start from [`0/`](0/README.md) and keep changing **the same code** in your own working folder.
  Try to do the TODOs yourself first, then compare your code with the solution folder.

| Part | Topic | You learn |
|---|---|---|
| [0](0/README.md) | Starting point (end of the Getting Started guide) | `init`, `plan`, `apply` |
| [1](1/README.md) | Outputs, changes and state | `output`, labels, reading a plan (`~`), `terraform state` |
| [2](2/README.md) | Variables | `variable`, `terraform.tfvars`, refactoring with `No changes.` |
| [3](3/README.md) | The terraform block | Provider version pinning, lock file, remote state in a `gcs` bucket |
| [4](4/README.md) | Your own network and firewall | Subnet, firewall rules, replacement (`-/+`), `-replace` |
| [5](5/README.md) | A web server | `metadata_startup_script`, heredoc |
| [6](6/README.md) | Data sources | `data` blocks |
| [7](7/README.md) | Organizing your code | Multiple files |
| [8](8/README.md) | Modules | Terraform Registry modules, `depends_on` |

## Before you start

### Prerequisites (homework)

- A GCP project with billing enabled
- [Terraform](https://developer.hashicorp.com/terraform/install) and the [gcloud CLI](https://cloud.google.com/sdk/docs/install) installed
- **Complete** the [Getting Started with the Google provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs/guides/getting_started) guide. Part 0 starts where it ends.
- Read: [Types and Values](https://developer.hashicorp.com/terraform/language/expressions/types) and
  [References to Values](https://developer.hashicorp.com/terraform/language/expressions/references)

### Set up your project

```bash
gcloud auth login
gcloud auth application-default login     # lets Terraform use your credentials
```

Set your project ID **once** per terminal session. The commands in every part use `$PROJECT_ID`, so you can copy and paste them:

```bash
export PROJECT_ID=your-project-id          # <- change this
export TF_VAR_project_id=$PROJECT_ID       # Terraform reads TF_VAR_* as variables (used from Part 2)
gcloud config set project $PROJECT_ID
gcloud services enable compute.googleapis.com storage.googleapis.com
```

> 💡 Opened a new terminal? Run the two `export` lines again. You can also add them to your `~/.zshrc`.

### Start

```bash
cp -r 0 my-work
cd my-work
```

Then follow [Part 0](0/README.md).

## Useful commands

```bash
terraform fmt        # format your code
terraform validate   # check syntax
terraform plan       # preview changes
terraform apply      # apply changes
terraform output     # show outputs
terraform state list # list resources Terraform manages
```

To reset a folder (for example after changing the provider version), delete only the downloaded files:

```bash
rm -rf .terraform .terraform.lock.hcl
```

> ⚠️ Do **not** delete `terraform.tfstate`. It is the only record of what Terraform created.

## 🧹 Do not forget to delete your resources

The VM costs money while it exists. When you finish (or take a break):

```bash
terraform destroy
gcloud storage rm -r gs://${PROJECT_ID}-tfstate   # from Part 3 on: the state bucket
```
