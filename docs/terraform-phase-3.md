# Terraform Phase 3: Environment State

DEV and TEST are separate Terraform roots and use separate state blobs in one Azure Storage container. The AzureRM backend uses blob leases for state locking. The state storage account is created once by the local-state bootstrap root.

## Bootstrap the state backend

1. Sign in to Azure and select the subscription:

   ```sh
   az login
   az account set --subscription <subscription-id>
   ```

2. Set a globally unique storage account name in `terraform/bootstrap/state/terraform.tfvars`:

   ```hcl
   storage_account_name = "<globally-unique-name>"
   ```

   This bootstrap root uses local state. Keep its state file secure; it contains the storage account resource data. Do not commit `terraform.tfvars` or state files.

3. Create the backend resources:

   ```sh
   cd terraform/bootstrap/state
   terraform init
   terraform apply
   ```

4. Grant the identity used by Terraform the **Storage Blob Data Contributor** role on the storage account. Backend access uses Azure AD authentication; the storage account key is not placed in backend config.

## Initialize each environment

For each environment, copy `backend.hcl.example` to `backend.hcl`, then replace the resource group and storage account placeholders with the bootstrap output values. The files named `backend.hcl` are ignored by Git.

DEV has an existing local state file. Back it up before migration and confirm that the target blob key does not already contain state. From `terraform/environments/dev`, migrate it with:

```sh
terraform init -migrate-state -backend-config=backend.hcl
```

If Terraform reports existing state at the remote key, stop and inspect both states; do not overwrite or merge blindly.

TEST has no existing local state. From `terraform/environments/test`, initialize its independent state key with:

```sh
terraform init -backend-config=backend.hcl
```

After initialization, run `terraform validate` and review `terraform plan` separately for each environment before applying. The checked-in defaults are lab examples; reconcile existing Azure resources and state drift before any apply.