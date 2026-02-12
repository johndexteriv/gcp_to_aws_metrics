# Terraform: GCP Service Account + IAM for groundcover Google Cloud Monitoring integration (BYOC on AWS)
# Creates a SA with Monitoring Viewer and grants groundcover's integration SA permission to impersonate it.
#
# Apply: terraform -chdir=dlthub/gcp_to_aws_metrics/terraform-gcp-iam init && terraform -chdir=dlthub/gcp_to_aws_metrics/terraform-gcp-iam apply
# Outputs: service_account_email. Use this email in groundcover App (Settings > Integrations > Data Sources > GCP).

terraform {
  required_version = ">= 1.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.gcp_project_id
}

# ---------------------------------------------------------------------------
# Service Account for groundcover to use (via impersonation) for Monitoring API
# ---------------------------------------------------------------------------

resource "google_service_account" "groundcover_integrations" {
  account_id   = var.service_account_id
  display_name = var.service_account_display_name
  description  = "Service account for groundcover GCP Monitoring integration (BYOC on AWS)."
}

# Grant Monitoring Viewer so the SA can read metrics
resource "google_project_iam_member" "monitoring_viewer" {
  project = var.gcp_project_id
  role    = "roles/monitoring.viewer"
  member  = "serviceAccount:${google_service_account.groundcover_integrations.email}"
}

# Allow groundcover's integration SA to impersonate this SA (Token Creator)
resource "google_service_account_iam_member" "token_creator" {
  count = var.groundcover_integrations_principal != "" ? 1 : 0

  service_account_id = google_service_account.groundcover_integrations.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = var.groundcover_integrations_principal
}
