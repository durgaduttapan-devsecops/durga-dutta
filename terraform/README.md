# Production Azure Core Landing Zone (Parent & Child Terraform Modules)

A production-grade, modular Terraform architecture implementing an **Azure Core Landing Zone** with strict **Parent → Child** separation, **Microsoft Cloud Adoption Framework (CAF)** naming, **Zero-Trust network defaults**, **Azure RBAC** authorization, **variable validation rules**, and **Entra ID-authenticated remote state**.

## Architecture & Module Hierarchy

```text
terraform/
├── modules/                         # Reusable Child Modules
│   ├── resource-group/              # Resource Group + optional Management Lock
│   ├── network/                     # VNet, Subnets, NSGs, NSG Rules, Associations
│   ├── key-vault/                   # Key Vault (RBAC, soft-delete, purge protection, ACLs)
│   ├── storage-account/             # Storage Account (TLS 1.2, Entra ID auth, soft-delete, ACLs, containers)
│   └── landing-zone/                # Parent Composition Module orchestrating the 4 child modules
└── environments/                    # Isolated Environment Root Entrypoints
    ├── dev/                         # Non-prod defaults (LRS, no locks, 10.10.0.0/16)
    ├── staging/                     # Pre-prod parity (ZRS, CanNotDelete locks, 10.20.0.0/16)
    └── prod/                        # Hardened prod (GZRS, Premium KV, CanNotDelete locks, 10.30.0.0/16)
```

## Security & Production Guardrails

- **Entra ID (Azure AD) Authentication Everywhere**:
  - Remote state backend uses `use_azuread_auth = true` (no storage account access keys).
  - Provider configures `storage_use_azuread = true`.
  - Key Vault enforces `rbac_authorization_enabled = true`.
  - Storage Account disables `shared_access_key_enabled = false`, enforces `min_tls_version = "TLS1_2"`, `https_traffic_only_enabled = true`, and `allow_nested_items_to_be_public = false`.
- **Network Isolation**:
  - Key Vault and Storage Accounts default to `default_action = "Deny"`, permitting only explicitly approved subnets (`snet-app`, `snet-data` with Service Endpoints) and optional `allowed_ip_cidrs`.
  - Dedicated `snet-private-endpoints` subnet pre-provisioned with `private_endpoint_network_policies = "Disabled"`.
  - Every subnet creates an associated Network Security Group (`azurerm_network_security_group`) with explicit `azurerm_network_security_rule` resources.
- **Accidental Deletion Protection**:
  - `CanNotDelete` management locks enabled on `staging` and `prod` Resource Groups, Key Vaults, and Storage Accounts.
  - Key Vault `purge_protection_enabled = true` and 90-day soft delete retention in `staging`/`prod`.
  - Blob and container 30-day soft delete retention + blob versioning enabled.
- **Input Validation**:
  - All modules enforce `validation` blocks for UUIDs, CAF name constraints, CIDR blocks, SKU/tier enums, NSG rule ranges, and mandatory governance tags (`Environment`, `ManagedBy`).

## Usage

1. Navigate to an environment directory (e.g. `prod`):
   ```powershell
   cd terraform/environments/prod
   ```
2. Copy `backend.hcl.example` to `backend.hcl` and fill in your remote state Storage Account, subscription ID, and tenant ID:
   ```powershell
   Copy-Item backend.hcl.example backend.hcl
   ```
3. Update `subscription_id` (and any environment overrides) in `terraform.tfvars`.
4. Initialize, validate, plan, and apply:
   ```powershell
   terraform init -backend-config=backend.hcl
   terraform validate
   terraform plan -out=tfplan
   terraform apply tfplan
   ```
