# 0003. Terraform state in Azure Blob Storage

- **Status:** accepted
- **Date:** 2026-12-12

## Context

HCP Terraform was suspended for days, with no restoration date, while HashiCorp investigated [unauthorized access to it](https://status.hashicorp.com/incidents/01M9DS6RZCX399J3JDHHHVJ65W). The state could not be read, so `plan` and `apply` could not run. This supersedes [0001](0001-terraform-state-in-hcp-terraform.md).

## Decision

Keep the state of every configuration in one Azure Storage account, in its own resource group, created with the Azure CLI outside Terraform (see [the runbook](../runbooks/create-state-storage.md)). Access is through Microsoft Entra ID, with account keys disabled.

## Consequences

- The state is not stored in a resource that Terraform itself manages.
- The state depends on Azure, including the state of future AWS resources.
- The storage account is created and maintained by hand.
- The existing resources are recreated instead of migrated, because their state was not accessible.
