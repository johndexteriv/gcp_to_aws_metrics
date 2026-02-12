variable "gcp_project_id" {
  description = "GCP project ID where the Service Account and Monitoring metrics live."
  type        = string
}

variable "service_account_id" {
  description = "Short ID for the Service Account (e.g. groundcover-integrations). Must be unique in the project."
  type        = string
  default     = "groundcover-integrations"
}

variable "service_account_display_name" {
  description = "Display name for the Service Account."
  type        = string
  default     = "groundcover GCP Monitoring integration"
}

# Principal provided by groundcover team (e.g. serviceAccount:groundcover-integrations@groundcover-prod.iam.gserviceaccount.com)
variable "groundcover_integrations_principal" {
  description = "Principal (e.g. serviceAccount:...) that groundcover uses to impersonate this SA. Get from groundcover team. Leave empty to skip IAM binding (e.g. do it manually)."
  type        = string
  default     = ""
}
