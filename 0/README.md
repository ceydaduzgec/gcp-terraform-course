# Part 0 – Starting point

This is where the [Getting Started guide](https://registry.terraform.io/providers/hashicorp/google/latest/docs/guides/getting_started) ends.
The code creates:

- a VPC network (`terraform-network`) with automatic subnets
- a small Debian VM (`terraform-instance`) with a public IP

## Steps

1. Copy this folder to your own working folder. You will keep changing **the same code** in every part:
   ```bash
   cp -r 0 my-work && cd my-work
   ```
2. In `main.tf`, replace `YOUR_PROJECT_ID` with your own project ID. You can edit the file, or run:
   ```bash
   sed -i.bak "s/YOUR_PROJECT_ID/$PROJECT_ID/" main.tf && rm main.tf.bak
   ```
3. Create the resources:
   ```bash
   terraform init     # downloads the google provider
   terraform plan     # shows what will be created
   terraform apply    # creates the resources (type "yes")
   ```
4. Open **Compute Engine → VM instances** in the GCP Console and find your VM.

## Questions

- How does Terraform know the VM has to be created **after** the network?
- A new file appeared: `terraform.tfstate`. Open it. What do you think it is for?

➡️ Next: [Part 1 – Outputs, changes and state](../1/README.md)
