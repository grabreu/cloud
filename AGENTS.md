# AGENTS.md

Guidelines for AI coding agents working in this repository.
Humans: see [README.md](README.md).

## Project context

Shared Azure resources for my projects, as code.

| Path            | What                               |
| --------------- | ---------------------------------- |
| `envs/prd`      | Shared Azure resources (Terraform) |
| `docs/adr`      | Decision records                   |
| `docs/runbooks` | Manual procedures                  |

## Ground rules

- **Language:** all code, comments, docs, commit messages and PR descriptions in English.
- **Scope:** only shared resources belong in `envs/`. Project resources live in each project repository.
- **Names are a contract:** do not rename a shared resource; projects depend on the names.
- **Secrets:** never commit secrets, subscription IDs, tokens or `.tfstate` files.
- **Decisions:** read `docs/adr` before changing an area, and add an ADR for a new pattern.

## Do not

- Run `terraform apply`, `destroy` or `import`. Terraform is applied locally by a human.
- Push directly to `main`, force-push, or rewrite history.
- Edit accepted ADRs. Supersede them with a new ADR instead.

## Verifying changes

```bash
terraform fmt -check -recursive
terraform -chdir=envs/prd init -backend=false
terraform -chdir=envs/prd validate
```

## Conventions

- Commits: [Conventional Commits](https://www.conventionalcommits.org), e.g. `docs: update readme`.
- Branches: `<type>/<short-description>`, e.g. `docs/update-readme`.
