# Cloud

[![Pipeline](https://github.com/grabreu/cloud/actions/workflows/pipeline.yml/badge.svg?branch=main)](https://github.com/grabreu/cloud/actions/workflows/pipeline.yml)
[![License](https://img.shields.io/github/license/grabreu/cloud)](LICENSE)

Shared Azure resources for my projects, as code.

Docs: [`adr`](docs/adr), [`runbooks`](docs/runbooks).

## Resources

| Resource                   | Name                     |
| -------------------------- | ------------------------ |
| Resource group             | `rg-grabreu-prd-brs`     |
| Log Analytics workspace    | `log-grabreu-prd-brs`    |
| Alert action group         | `ag-grabreu-prd-brs`     |
| Container Apps environment | `cae-grabreu-prd-brs`    |
| Key Vault                  | `kv-grabreu-prd-brs`     |
| Cosmos DB account          | `cosmos-grabreu-prd-brs` |
| Azure OpenAI               | `oai-grabreu-prd-brs`    |
| SQL Server                 | `sql-grabreu-prd-brs`    |

## Run

Requires Terraform `~> 1.17`, the Azure CLI, a Cloudflare API token with `DNS: Edit` and `Zone: Read` on `grabreu.dev`, access to the [state storage](docs/runbooks/create-state-storage.md) and the [alert e-mail secret](docs/runbooks/set-alert-email.md). Run the commands from the repository root.

Once:

```powershell
az login
$env:ARM_SUBSCRIPTION_ID = az account show --query id --output tsv
$env:CLOUDFLARE_API_TOKEN = Read-Host "Cloudflare token"
terraform -chdir=envs/prd init
```

Then:

```powershell
terraform -chdir=envs/prd plan
terraform -chdir=envs/prd apply
```

## Commands

```powershell
# checks
terraform fmt -check -recursive
terraform -chdir=envs/prd init -backend=false
terraform -chdir=envs/prd validate
```

## Deploy

Terraform is applied locally by a human; the state is in Azure Blob Storage (`cloud-prd.tfstate` in the `tfstate` container of `stgrabreutfstateprdbrs`) and CI only runs fmt and validate.

## License

Licensed under the [MIT License](LICENSE).
