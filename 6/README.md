# Part 6 – Organizing your code

Start from your Part 5 code. `main.tf` is now more than 100 lines long. Let's organize it.

## TODO

- [ ] Split the code into files:
  | File | Content |
  |---|---|
  | `main.tf` | `terraform` block and `provider` |
  | `variables.tf` | variables |
  | `network.tf` | network, subnet, firewall rules |
  | `instances.tf` | image data source and VM |
  | `outputs.tf` | outputs |
- [ ] Pin the provider version with a `terraform { required_providers { ... } }` block

## Hints

- Terraform reads **all** `.tf` files in a folder as one configuration. File names are only for humans.
- Without a version, `terraform init` downloads the newest provider. A new major version can break your code,
  so teams pin an exact version.
- Open `.terraform.lock.hcl`. It records the provider version you are using. Commit it to git.
- If you change the version: `terraform init -upgrade`
- Docs: [Provider Requirements](https://developer.hashicorp.com/terraform/language/providers/requirements)

## Check

```bash
terraform init
terraform plan
```

🎯 The plan must say **`No changes.`** Moving code between files does not change any resource.

✅ Solution: the `.tf` files in this folder

➡️ Next: [Part 7 – Remote state](../7/README.md)
