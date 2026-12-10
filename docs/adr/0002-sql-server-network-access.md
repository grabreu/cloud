# 0002. SQL Server reachable by Azure services

- **Status:** accepted
- **Date:** 2026-12-10

## Context

Container Apps without a virtual network has no fixed outbound IP. A private network would require recreating the Container Apps environment and adds a monthly cost.

## Decision

Allow connections from Azure services and accept only Microsoft Entra authentication.

## Consequences

- No networking cost.
- Any Azure resource, including other tenants', can open a connection, but cannot sign in without an authorized identity.
- Access from a local machine needs a temporary firewall rule for its IP.
