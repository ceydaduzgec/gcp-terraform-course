# Part 7 – Organizing your code

Start from your Part 6 code. `main.tf` is now more than 140 lines long. Let's organize it.

## TODO

- [ ] Split the code into files:
  | File | Content |
  |---|---|
  | `main.tf` | `terraform` block and `provider` |
  | `variables.tf` | variables |
  | `network.tf` | network, subnet, firewall rules |
  | `instances.tf` | image data source and VM |
  | `outputs.tf` | outputs |

## Hints

- Terraform reads **all** `.tf` files in a folder as one configuration. File names are only for humans.
- The order of blocks does not matter either. Terraform builds the order from the references.

## Check

```bash
terraform plan
```

🎯 The plan must say **`No changes.`** Moving code between files does not change any resource.

✅ Solution: the `.tf` files in this folder

➡️ Next: [Part 8 – Modules](../8/README.md)
