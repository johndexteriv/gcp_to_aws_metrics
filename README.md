# GCP → AWS: Ingest Google Cloud Monitoring Metrics (BYOC on AWS)

This folder contains everything needed to **ingest Google Cloud Monitoring metrics** into groundcover when your **BYOC backend is hosted on AWS** (sensor runs on EKS). Metrics are pulled from GCP and sent into your groundcover deployment.


## Quick start

1. **Read the main guide:** [GCP-METRICS-AWS-BYOC.md](./GCP-METRICS-AWS-BYOC.md)
2. **Create GCP IAM:** Use [terraform-gcp-iam](./terraform-gcp-iam/) or follow the manual steps in the guide (Service Account + Monitoring Viewer + impersonation for groundcover).
3. **Configure in groundcover:** Settings → Integrations → Data Sources → Google Cloud Platform (provide project and Service Account).
4. **(Optional)** If you use Helm and/or a key file in-cluster: use [helm-values-gcp_monitoring.yaml](./helm-values-gcp_monitoring.yaml) and [secret-template.yaml](./secret-template.yaml).

## Contents

| File / folder | Purpose |
|---------------|---------|
| [GCP-METRICS-AWS-BYOC.md](./GCP-METRICS-AWS-BYOC.md) | Full step-by-step guide (GCP SA, impersonation, App config, optional K8s/Helm). |
| [terraform-gcp-iam/](./terraform-gcp-iam/) | Terraform to create GCP Service Account + Monitoring Viewer + Token Creator for groundcover. |
| [helm-values-gcp_monitoring.yaml](./helm-values-gcp_monitoring.yaml) | Helm values template for integrations agent + GCP Monitoring target. |
| [secret-template.yaml](./secret-template.yaml) | Optional Kubernetes secret template for GCP key file (if not using App-only impersonation). |

## Reference

- [Ingest Google Cloud Monitoring Metrics \| groundcover docs](https://docs.groundcover.com/integrations/data-sources/google-cloud-monitoring/ingest-google-cloud-monitoring-metrics)
- [GCP Monitoring API – Metrics](https://cloud.google.com/monitoring/api/metrics_gcp)
