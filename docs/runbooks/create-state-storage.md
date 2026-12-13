# Create the Terraform state storage

> **Status:** tested on 2026-12-13

Once, before the first `terraform init` of any repository. The storage holds the state of every Terraform configuration, so it is created with the Azure CLI, outside Terraform. PowerShell, with `az` logged in to the right subscription.

## Steps

1. Create the resource group:

   ```powershell
   az group create --name rg-grabreu-tfstate-prd-brs --location brazilsouth
   ```

2. Create the storage account, with account keys and public blob access disabled:

   ```powershell
   az storage account create --name stgrabreutfstateprdbrs --resource-group rg-grabreu-tfstate-prd-brs --location brazilsouth --sku Standard_LRS --kind StorageV2 --min-tls-version TLS1_2 --allow-blob-public-access false --allow-shared-key-access false
   ```

3. Enable blob versioning and soft delete:

   ```powershell
   az storage account blob-service-properties update --account-name stgrabreutfstateprdbrs --resource-group rg-grabreu-tfstate-prd-brs --enable-versioning true --enable-delete-retention true --delete-retention-days 7
   ```

4. Create the container:

   ```powershell
   az storage container-rm create --storage-account stgrabreutfstateprdbrs --resource-group rg-grabreu-tfstate-prd-brs --name tfstate
   ```

5. Give your user access to the state. The role can take a few minutes to apply:

   ```powershell
   az role assignment create --role "Storage Blob Data Contributor" --assignee-object-id (az ad signed-in-user show --query id --output tsv) --assignee-principal-type User --scope (az storage account show --name stgrabreutfstateprdbrs --resource-group rg-grabreu-tfstate-prd-brs --query id --output tsv)
   ```
