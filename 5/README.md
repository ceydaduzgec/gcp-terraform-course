# Part 5 – A web server

Start from your Part 4 code. The firewall already allows port 80. Now let's put a web server on the VM.

## TODO

- [ ] Use `metadata_startup_script` to install `apache2` and serve a simple HTML page

## Hints

- The startup script runs **once**, when the VM boots for the first time.
- Write a multi-line script with a heredoc:
  ```hcl
  metadata_startup_script = <<-SCRIPT
    #!/bin/bash
    apt-get update
    apt-get install -y apache2
  SCRIPT
  ```
- Read the plan. Is the VM updated in place (`~`) or replaced (`-/+`)? Why do you think so?
  <details><summary>Answer</summary>

  It is **replaced**: `metadata_startup_script ... # forces replacement`. The script only runs on the first boot,
  so a new VM is the only way to run a new script. (The public IP may change too.)
  </details>

## Check

```bash
terraform apply
curl http://$(terraform output -raw instance_ip)
```

Give the VM 1–2 minutes to install apache2, then open the IP in your browser. 🎉

If the page doesn't open, SSH into the VM and check the script log:
```bash
sudo journalctl -u google-startup-scripts.service
```

✅ Solution: [`main.tf`](main.tf)

➡️ Next: [Part 6 – Data sources](../6/README.md)
