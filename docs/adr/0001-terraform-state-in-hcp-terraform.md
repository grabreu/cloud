# 0001. Terraform state in HCP Terraform with local execution

- **Status:** superseded by [0003](0003-terraform-state-in-azure-blob-storage.md)
- **Date:** 2026-12-05

## Context

This repository manages Azure, and will later manage AWS, so we need a place to keep Terraform state.

## Decision

Keep the state in HCP Terraform, using local execution mode, instead of Azure Blob Storage.

## Consequences

- The state is not stored in a resource that Terraform itself manages.
- The state backend stays neutral between clouds.
