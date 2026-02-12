output "service_account_email" {
  description = "Email of the Service Account to provide in groundcover App (Settings > Integrations > Data Sources > GCP)."
  value       = google_service_account.groundcover_integrations.email
}

output "service_account_name" {
  description = "Full resource name of the Service Account."
  value       = google_service_account.groundcover_integrations.name
}
