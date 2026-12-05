# AGENTS.md

Guidelines for AI coding agents working in this repository.
Humans: see [README.md](README.md).

## Project context

Shared Azure resources for my projects, as code.

| Path            | What              |
| --------------- | ----------------- |
| `docs/adr`      | Decision records  |
| `docs/runbooks` | Manual procedures |

## Ground rules

- **Language:** all code, comments, docs, commit messages and PR descriptions in English.
- **Secrets:** never commit secrets, subscription IDs or tokens.
- **Decisions:** read `docs/adr` before changing an area, and add an ADR for a new pattern.

## Do not

- Push directly to `main`, force-push, or rewrite history.
- Edit accepted ADRs. Supersede them with a new ADR instead.

## Conventions

- Commits: [Conventional Commits](https://www.conventionalcommits.org), e.g. `docs: add new repository runbook`.
- Branches: `<type>/<short-description>`, e.g. `docs/repository-basics`.
