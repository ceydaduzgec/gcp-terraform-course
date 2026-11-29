# Part 5 – Data sources

Start from your Part 4 code.

A `resource` **creates** something. A `data` source only **reads** something that already exists:
an image, a network, project details, available zones...

## TODO

- [ ] Add a `data "google_compute_image"` that finds the newest image of the `debian-12` family in the `debian-cloud` project
- [ ] Use it in `boot_disk` instead of the hardcoded `"debian-cloud/debian-12"`
- [ ] Add an output that prints the image name the data source found

## Hints

- Docs: [google_compute_image (data source)](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/compute_image)
- You reference a data source with the `data.` prefix: `data.google_compute_image.debian.self_link`

## Check

```bash
terraform plan
```

Read the plan carefully. Does Terraform want to replace the VM?

<details><summary>Answer</summary>

No. Only the new output appears in the plan. The data source returns the same Debian 12 image the VM already uses,
so the provider sees no real difference. But next month, when Google publishes a newer image, new VMs will use it automatically.
</details>

```bash
terraform apply
terraform output image_name    # something like debian-12-bookworm-v2026...
```

## Bonus

Try other data sources and print them as outputs:
- `data "google_project" "current" {}`: your project's number
- `data "google_compute_zones" "available" {}`: the zones in your region

✅ Solution: [`main.tf`](main.tf)

➡️ Next: [Part 6 – Organizing your code](../6/README.md)
