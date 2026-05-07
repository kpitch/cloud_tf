# Elekta DevOps Assessment — Azure Terraform + GitHub Actions

Terraform configuration that provisions the assessment environment on Azure:

| Requirement | Implementation |
|-------------|----------------|
| Resource group `elekta-devops-test` | `terraform/main.tf` |
| VNet + VM subnet | `terraform/network.tf` |
| NSG allowing RDP (Internet + VNet for VM↔VM) | `terraform/network.tf` |
| Two Windows Server 2022 VMs `vm-test-1`, `vm-test-2` | `terraform/compute.tf` |
| Admin user `Elekta` | Variable `vm_admin_username` (password via secret / `TF_VAR_`) |
| Public IPs | `terraform/compute.tf` (`azurerm_public_ip`) |
| Outputs (names, public/private IPs, RG) | `terraform/outputs.tf` |

CI/CD uses **GitHub Actions** (Azure DevOps equivalent): format check, validate, plan, and apply with a **`production` environment approval gate**. Terraform state is stored in an **Azure Storage** backend (encrypted at rest by Azure; access controlled with RBAC).

## Folder layout

```text
.
├── README.md                      # This file — setup & how to run Terraform locally
├── docs/
│   └── PIPELINE.md                # GitHub Actions jobs, secrets, approvals
├── terraform/
│   ├── versions.tf                # Terraform + provider versions; azurerm backend block
│   ├── providers.tf               # Azure provider + features
│   ├── variables.tf               # Inputs (location, passwords as sensitive vars, etc.)
│   ├── main.tf                    # Locals + resource group
│   ├── network.tf                 # VNet, subnet, NSG, association
│   ├── compute.tf                 # Public IPs, NICs, Windows VMs
│   ├── outputs.tf                 # Required outputs
│   ├── terraform.tfvars.example   # Copy to terraform.tfvars (gitignored)
│   └── backend.tf.example         # Snippet for backend settings reference
└── .github/workflows/terraform.yml
```

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) `>= 1.5`
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) (`az login`)
- Azure subscription with permission to create resource groups, networking, and VMs

## One-time: remote state (secure state storage)

Before CI or team use, create a dedicated storage account and container (manual or Azure Portal):

1. New resource group e.g. `rg-terraform-state`
2. Storage account (globally unique name, TLS 1.2, blob public access disabled)
3. Container e.g. `tfstate`
4. Grant your SP / user **Storage Blob Data Contributor** on the container or account

Enable backend locally by merging `backend.tf.example` into `versions.tf` **or** keeping `backend "azurerm" {}` and running:

```bash
cd terraform
terraform init \
  -backend-config="resource_group_name=rg-terraform-state" \
  -backend-config="storage_account_name=<your_storage_account>" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=elekta-devops-assessment.tfstate"
```

## Local deployment

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars — set vm_admin_password (assessment default shown in brief is only for labs; prefer a unique secret)

terraform init -backend=false   # first-time local try without remote state
terraform plan -out=tfplan
terraform apply tfplan
```

With remote state configured, omit `-backend=false` and use `terraform init` with `-backend-config` as above.

Outputs:

```bash
terraform output
```

## Git branch `terraform_az`

To create an **orphan** branch that starts without history (often called an “empty” branch), then add only this work:

```bash
git checkout --orphan terraform_az
git rm -rf . 2>/dev/null || true
# Copy or restore project files into the folder, then:
git add .
git commit -m "Add Azure Terraform assessment"
```

To keep normal history instead:

```bash
git checkout -b terraform_az
```

## Security notes

- **Do not commit** `terraform.tfvars` or real passwords. Use GitHub secret `TF_VAR_vm_admin_password`.
- Opening RDP (`3389`) to `*` satisfies the lab; for real use set `allowed_rdp_source_addresses` to your public IP/CIDR.
- Windows VMs use password authentication as required by the assessment; production systems often prefer Azure AD / Key Vault integration.

## Related docs

- [docs/PIPELINE.md](docs/PIPELINE.md) — workflow stages, GitHub Environment approvals, OIDC setup.
