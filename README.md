# cloud

[![infra](https://github.com/grabreu/cloud/actions/workflows/infra.yml/badge.svg?branch=main)](https://github.com/grabreu/cloud/actions/workflows/infra.yml)
[![License](https://img.shields.io/github/license/grabreu/cloud)](LICENSE)

Shared Azure resources for my projects, as code.

## Resources

| Resource                   | Name                     |
| -------------------------- | ------------------------ |
| Resource group             | `rg-grabreu-prd-brs`     |
| Log Analytics workspace    | `log-grabreu-prd-brs`    |
| Container Apps environment | `cae-grabreu-prd-brs`    |
| Key Vault                  | `kv-grabreu-prd-brs`     |
| Cosmos DB account          | `cosmos-grabreu-prd-brs` |
| Azure OpenAI               | `oai-grabreu-prd-brs`    |
| SQL Server                 | `sql-grabreu-prd-brs`    |

Decisions are recorded in [`docs/adr`](docs/adr) and manual procedures in [`docs/runbooks`](docs/runbooks).

## Usage

State is in the HCP Terraform workspace `cloud-prd` (execution mode **Local**); CI only runs fmt and validate.

```powershell
terraform login
az login
$env:ARM_SUBSCRIPTION_ID = az account show --query id --output tsv
terraform -chdir=envs/prd init
terraform -chdir=envs/prd plan
terraform -chdir=envs/prd apply
```

## Checks

```bash
terraform fmt -check -recursive
terraform -chdir=envs/prd init -backend=false
terraform -chdir=envs/prd validate
```

## License

Licensed under the [MIT License](LICENSE).
