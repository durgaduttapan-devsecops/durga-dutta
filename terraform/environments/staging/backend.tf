# Partial remote state backend configuration.
# Initialize with: terraform init -backend-config=backend.hcl
terraform {
  backend "azurerm" {
    use_azuread_auth = true
  }
}
