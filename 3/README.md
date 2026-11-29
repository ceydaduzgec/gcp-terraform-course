# Part 3 – Your own network and firewall

Start from your Part 2 code. GCP's automatic subnets are fine for testing, but in real projects you plan your own IP ranges and firewall rules.

## TODO

- [ ] Change the network to `auto_create_subnetworks = false`
- [ ] Create a subnet `${var.app_name}-subnet` with the range `10.0.1.0/24`
- [ ] Put the VM in the subnet: use `subnetwork = ...` instead of `network = ...` in `network_interface`
- [ ] Add a firewall rule that allows ports **80** and **443** from `0.0.0.0/0`
- [ ] Add a firewall rule that allows port **22** (SSH) from `0.0.0.0/0`

## Hints

- [google_compute_subnetwork](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_subnetwork)
- [google_compute_firewall](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_firewall)
- `0.0.0.0/0` means "any IP address". It is fine for a demo, but in real life you limit SSH to your own IP.

## Check

```bash
terraform plan
```

This time you will see `must be replaced` (`-/+`) for the network. Some changes cannot be made to an existing
resource, so Terraform deletes it and creates it again. Find the line that says `# forces replacement`.
Which attribute causes it?

Also look at the VM: it will only be `updated in-place`. Can you see the problem?
Terraform deletes the old network **first**, but the VM is still attached to it, so GCP refuses:

```
Error: ... The network resource '.../terraform-network' is already being used by '.../terraform-instance'
```

The fix is to tell Terraform to replace the VM too. Then it deletes the VM first, then the network,
and creates everything again in the right order:

```bash
terraform apply -replace=google_compute_instance.vm_instance
```

> 💡 `-replace=<resource address>` forces Terraform to destroy and recreate one resource. It is also useful when
> a VM is broken and you want a fresh one. You can find resource addresses with `terraform state list`.

Then click **SSH** next to your VM in the GCP Console. It works because of the port 22 rule.

✅ Solution: [`main.tf`](main.tf)

➡️ Next: [Part 4 – A web server](../4/README.md)
