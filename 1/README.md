# Part 1 – Outputs, changes and state

Start from your Part 0 code.

## TODO

- [ ] Add an `output` that prints the VM's **external IP address**
- [ ] Add a label to the VM: `env = "test"`
- [ ] Run `terraform plan` and read it **before** you apply
- [ ] Look at the state with `terraform state list` and `terraform state show`

## 1. Outputs

An `output` prints a value after `terraform apply`. The VM's public IP is inside
`network_interface` → `access_config` → `nat_ip`. Both blocks are lists, so you need an index: `[0]`.

- Find the attribute in the **Attributes Reference** of [google_compute_instance](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_instance)
- Help: [References to Values](https://developer.hashicorp.com/terraform/language/expressions/references)

## 2. Reading a plan

Add the label and run `terraform plan`. Look at the symbol in front of the VM:

| Symbol | Meaning |
|---|---|
| `+` | create |
| `~` | update **in place** (the VM keeps running) |
| `-/+` | destroy and create again (**replace**) |
| `-` | destroy |

Adding a label is a `~` change. In Part 4 you will see a `-/+`.

## 3. State

`terraform.tfstate` is Terraform's memory: it maps every resource in your code to a real object in GCP.

```bash
terraform state list                                      # what does Terraform manage?
terraform state show google_compute_instance.vm_instance  # all attributes of the VM
terraform output                                          # all outputs
```

> ⚠️ Never edit or delete `terraform.tfstate` by hand. If you lose it, Terraform forgets what it created. In Part 3 you will move it to a safer place.

## Check

```bash
terraform apply
terraform output instance_ip
```

The IP must match the **External IP** column in the GCP Console, and the VM must have the `env: test` label.

✅ Solution: [`main.tf`](main.tf)

➡️ Next: [Part 2 – Variables](../2/README.md)
