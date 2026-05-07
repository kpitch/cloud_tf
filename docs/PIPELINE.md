# GitHub Actions pipeline (Terraform on Azure)

Workflow file: [`.github/workflows/terraform.yml`](../.github/workflows/terraform.yml).

## What each job does

| Job | When | Purpose |
|-----|------|---------|
| **validate** | PR + push to `main`/`master` | `terraform fmt -check`, `init -backend=false`, `validate` — no Azure credentials required |
| **plan** | PR + push | Logs into Azure, runs `init` with **Azure Storage** backend, runs `terraform plan`, uploads plan artifact |
| **apply** | Push to `main`/`master` only | Uses GitHub **Environment** `production` (configure required reviewers), downloads plan, `terraform apply` |

Using a saved plan file ensures what was reviewed is what gets applied.

## GitHub configuration checklist

### 1. Repository secrets

Create these under **Settings → Secrets and variables → Actions**:

| Secret | Meaning |
|--------|---------|
| `AZURE_CLIENT_ID` | App registration client ID used for OIDC |
| `AZURE_TENANT_ID` | Directory (tenant) ID |
| `AZURE_SUBSCRIPTION_ID` | Target subscription |
| `TF_STATE_RG` | Resource group of the storage account holding state |
| `TF_STATE_STORAGE_ACCOUNT` | Storage account name (no HTTPS prefix) |
| `TF_STATE_CONTAINER` | Blob container name (e.g. `tfstate`) |
| `TF_STATE_KEY` | Blob key/path (e.g. `elekta-devops-assessment.tfstate`) |
| `TF_VAR_vm_admin_password` | Same value as Terraform variable `vm_admin_password` |

### 2. Azure OIDC federated credential

Register an app in Entra ID, then add a **Federated credential** (GitHub):

- Issuer: `https://token.actions.githubusercontent.com`
- Subject: `repo:<ORG>/<REPO>:environment:production` for apply, and `repo:<ORG>/<REPO>:ref:refs/heads/main` (or pull_request) for plan — follow Microsoft’s guide for the exact pattern you choose.

Grant the app **Contributor** (or narrower custom roles) on the subscription or resource group.

Microsoft reference: [Use GitHub Actions with Azure Login](https://learn.microsoft.com/azure/developer/github/connect-from-azure).

### 3. Environment approval (“production”)

Under **Settings → Environments → New environment** named `production`:

- Enable **Required reviewers** so apply waits for a human (maps to “approvals for production” in the assessment).

## Assumptions

- GitHub replaces Azure DevOps Pipelines; behavior mirrors validate → plan → apply with gated promotion.
- Pull requests from forks will not receive repository secrets; restrict contributors or use `pull_request_target` with caution if you need fork builds.
