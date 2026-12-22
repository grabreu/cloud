# Set the alert e-mail

> **Status:** tested on 2026-12-22

To set or change the address that receives the alerts of every project. The address is kept in the Key Vault, so it stays out of the repository. PowerShell, with `az` logged in to the right subscription. The Key Vault must already exist.

## Steps

1. Store the address:

   ```powershell
   az keyvault secret set --vault-name kv-grabreu-prd-brs --name alert-email --value (Read-Host 'Alert e-mail') --output none
   ```

2. Apply Terraform (see Run in the [README](../../README.md)), which updates the action group.
