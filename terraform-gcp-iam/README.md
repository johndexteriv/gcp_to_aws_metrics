# Terraform: GCP IAM for groundcover GCP Monitoring (BYOC on AWS)

Creates:

- A GCP Service Account with **Monitoring Viewer** (`roles/monitoring.viewer`)
- An IAM binding so groundcover’s integration principal can impersonate it (**Service Account Token Creator**)

## Prerequisites

- [Terraform](https://www.terraform.io/) >= 1.0
- [Google Cloud provider](https://registry.terraform.io/providers/hashicorp/google/latest) (~> 5.0)
- Authenticated `gcloud` or `GOOGLE_APPLICATION_CREDENTIALS` for the GCP project

## Usage

1. Get the **groundcover integration principal** (e.g. `serviceAccount:...@....iam.gserviceaccount.com`) from the groundcover team.
2. Create `terraform.tfvars` (or use `-var`):

   ```hcl
   gcp_project_id                      = "your-gcp-project-id"
   groundcover_integrations_principal   = "serviceAccount:integrations@groundcover-prod.iam.gserviceaccount.com"
   # optional:
   service_account_id                  = "groundcover-integrations"
   service_account_display_name         = "groundcover GCP Monitoring integration"
   ```

3. Apply:

   ```bash
   terraform init
   terraform plan
   terraform apply
   ```

4. Use the output `service_account_email` in the groundcover App (Settings → Integrations → Data Sources → Google Cloud Platform).

## Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `gcp_project_id` | GCP project ID | (required) |
| `service_account_id` | SA short ID | `groundcover-integrations` |
| `service_account_display_name` | SA display name | `groundcover GCP Monitoring integration` |
| `groundcover_integrations_principal` | Principal allowed to impersonate this SA | `""` (skip binding if empty) |

## Notes

- If you leave `groundcover_integrations_principal` empty, Terraform will not add the Token Creator binding; you can add it manually in GCP Console (see [GCP-METRICS-AWS-BYOC.md](../GCP-METRICS-AWS-BYOC.md)).
- Do not store Terraform state with secrets in version control. Use a remote backend (e.g. GCS) if needed.
