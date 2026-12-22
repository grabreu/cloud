# New repository

> **Status:** tested on 2026-12-05.

Use it to create and configure a new repository. PowerShell, with `gh` logged in and git commit signing configured, in the folder that holds the repositories. Set the values once, then run the other blocks as they are:

```powershell
$name        = "<repo-name>"
$description = "<description>"
$topics      = "<topic>,<topic>"
$gitignore   = "<template>" # a template from https://github.com/github/gitignore, e.g. Terraform or VisualStudio
$repo        = "grabreu/$name"
```

## 1. Create

```powershell
gh repo create $repo --public --license mit --gitignore $gitignore --add-readme --description $description --clone
```

```powershell
gh repo edit $repo --add-topic $topics --enable-issues=false --enable-projects=false --enable-wiki=false
```

Add `.gitattributes` from the clone, so the commit is signed, before the ruleset blocks direct pushes to `main`:

```powershell
Set-Location $name
Set-Content -Path .gitattributes -Value "* text=auto eol=lf" -Encoding ascii
git add .gitattributes
git commit -m "chore: add .gitattributes"
git push
```

Every commit must show `true`:

```powershell
gh api "repos/$repo/commits" --jq '.[].commit.verification.verified'
```

## 2. Merge settings

```powershell
@'
{
  "allow_squash_merge": true,
  "allow_merge_commit": false,
  "allow_rebase_merge": false,
  "delete_branch_on_merge": true,
  "allow_auto_merge": true,
  "allow_update_branch": true,
  "squash_merge_commit_title": "PR_TITLE",
  "squash_merge_commit_message": "BLANK"
}
'@ | gh api -X PATCH "repos/$repo" --input - --silent
```

## 3. Security

```powershell
gh api -X PUT "repos/$repo/vulnerability-alerts"
gh api -X PUT "repos/$repo/automated-security-fixes"
gh api -X PUT "repos/$repo/actions/permissions" -F enabled=true -f allowed_actions=selected -F sha_pinning_required=true
gh api -X PUT "repos/$repo/actions/permissions/selected-actions" -F github_owned_allowed=true -F verified_allowed=true
gh api -X PUT "repos/$repo/actions/permissions/artifact-and-log-retention" -F days=7
```

If the repository uses pnpm, also allow its action, which is not from a verified creator (without it the workflow fails at startup):

```powershell
gh api -X PUT "repos/$repo/actions/permissions/selected-actions" -F github_owned_allowed=true -F verified_allowed=true -f "patterns_allowed[]=pnpm/action-setup@*"
```

## 4. Ruleset for `main`

```powershell
@'
{
  "name": "main",
  "target": "branch",
  "enforcement": "active",
  "conditions": { "ref_name": { "include": ["~DEFAULT_BRANCH"], "exclude": [] } },
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    { "type": "required_linear_history" },
    { "type": "required_signatures" },
    {
      "type": "pull_request",
      "parameters": {
        "allowed_merge_methods": ["squash"],
        "required_approving_review_count": 0,
        "dismiss_stale_reviews_on_push": false,
        "require_code_owner_review": false,
        "require_last_push_approval": false,
        "required_review_thread_resolution": false
      }
    }
  ]
}
'@ | gh api -X POST "repos/$repo/rulesets" --input -
```

## 5. Environment `prd` (only if the repo deploys)

```powershell
gh api -X PUT "repos/$repo/environments/prd" -F "deployment_branch_policy[protected_branches]=false" -F "deployment_branch_policy[custom_branch_policies]=true"
gh api -X POST "repos/$repo/environments/prd/deployment-branch-policies" -f name=main
```

## 6. SonarQube Cloud (only if the build analyzes the code)

The build fails without the token.

In [SonarQube Cloud](https://sonarcloud.io), in the `grabreu` organization, create the project from the repository:

- With one component, a normal project with the key `grabreu_<repo>`, such as `grabreu_tankobon`.
- With components, a monorepo project for each one that is analyzed, with the key `grabreu_<repo>_<component>`, such as `grabreu_welcome-mat_api`.

Under **Administration**, **Analysis Method**, turn **Automatic Analysis** off.

Under **My Account**, **Security**, generate a token named `<repo>-github-actions`, such as `tankobon-github-actions`, then set it for GitHub Actions and for Dependabot (each command asks for the value):

```powershell
gh secret set SONAR_TOKEN --repo $repo
gh secret set SONAR_TOKEN --repo $repo --app dependabot
```
