# Ingest Google Cloud Monitoring Metrics with groundcover (BYOC on AWS)

This guide describes how to ingest **Google Cloud Monitoring metrics** into groundcover when your **BYOC backend is hosted on AWS**. The groundcover sensor runs in an **EKS cluster** and uses a GCP Service Account (with impersonation by groundcover's integration service account) to read metrics from the Google Cloud Monitoring API.

Reference: [Ingest Google Cloud Monitoring Metrics | groundcover docs](https://docs.groundcover.com/integrations/data-sources/google-cloud-monitoring/ingest-google-cloud-monitoring-metrics).

---

## Overview

**Required (steps 1–3):** GCP Service Account, impersonation for groundcover, and App configuration. These are enough for the integration to work when groundcover uses impersonation from its backend.

**Optional (steps 4–5):** Only needed if the sensor in your EKS cluster must use a GCP key file or Helm-defined GCP target (e.g. for a key-based or chart-driven setup).

1. **Create a GCP Service Account** with **Monitoring Viewer** (`roles/monitoring.viewer`) so it can read metrics.
2. **Grant service account impersonation** to groundcover's integration service account (**\<integrations-sa\>**) by assigning **Service Account Token Creator** on your new Service Account.
3. **Configure the groundcover integration** in the App (Settings → Integrations → Data Sources → Google Cloud Platform) and provide your GCP project and Service Account.
4. *(Optional)* If the sensor pulls GCP metrics from the cluster using a key file, create a **Kubernetes secret** in EKS with GCP credentials (Step 4) and/or configure **Helm values** for the GCP Monitoring target (Step 5).

You can add multiple GCP projects or metric prefixes to support different services.

---

## Things to know

- **Integration interval:** The integration pulls data from GCP according to a configurable interval. Lower intervals increase polling and cost.
- **Data storage:** Data is stored in the Victoria Metrics database; the Google Cloud Monitoring API is queried once per data point.
- **Supported services:** groundcover supports every GCP service listed in [GCP metrics](https://cloud.google.com/monitoring/api/metrics_gcp). You provide a **prefix** (e.g. `cloudsql.googleapis.com`) or a specific metric path. See [Supported GCP services](#supported-gcp-services) below.

---

## Do I need steps 4 and 5? (Key file or Helm in EKS)

Steps 4 and 5 are optional because the integration can run in two different ways. Only one of them requires credentials or Helm config in your EKS cluster.

### How the integration can work: two paths

**Path A — Backend impersonation (steps 1–3 only; no 4 or 5)**  
- **Who calls GCP:** groundcover’s **managed backend** (outside your cluster), not the sensor in EKS.  
- **How it works:** You register your GCP project and Service Account in the App (step 3). groundcover’s integration service account (**\<integrations-sa\>**) has **Service Account Token Creator** on your SA (step 2). The backend uses that to **impersonate** your SA: it requests short-lived tokens as your SA and calls the Google Cloud Monitoring API from groundcover’s infrastructure. The metrics are then delivered into your BYOC stack (e.g. Victoria Metrics in AWS).  
- **Your sensor’s role:** The sensor in EKS runs the rest of groundcover (e.g. eBPF, logs, other targets). It **does not** call GCP and does **not** need any GCP credentials or Helm GCP target.  
- **Why steps 4 and 5 are optional here:** No key file or Helm GCP config is needed in the cluster; the backend holds no long-lived key of yours, only the ability to impersonate your SA.

**Path B — In-cluster polling (steps 4 and 5)**  
- **Who calls GCP:** The **integrations agent** running inside your EKS cluster (as part of the sensor).  
- **How it works:** The agent in the cluster needs to authenticate to GCP and know what to scrape. You give it either (1) a **key file** (step 4: Kubernetes secret with a Service Account JSON key) so it can call the Monitoring API as your SA, and/or (2) **Helm values** (step 5) that define the GCP Monitoring target (project, metric prefixes, interval). The agent then polls GCP from your cluster and sends metrics into your BYOC pipeline.  
- **When this path is used:** When groundcover support or the App wizard instructs you to use a “key-based” integration, when your BYOC or network design requires polling from inside your VPC, or when you already manage the integrations agent entirely via Helm and want GCP defined there too.  
- **Why steps 4 and 5 exist:** Step 4 supplies the credentials the in-cluster agent needs; step 5 supplies the target configuration (project, prefixes) if that configuration is not already pushed to the sensor from the App.

**How to confirm:** After finishing steps 1–3, check in the groundcover App whether the GCP integration shows as connected and whether GCP metrics appear. If they do, you are on **Path A** and do **not** need steps 4 or 5. If support or the wizard instructs you to add a secret or Helm values for GCP, you are on **Path B**—then follow steps 4 and 5.

---

## Step 1: Create a GCP Service Account with Monitoring Viewer

Create a dedicated Service Account that groundcover will use (via impersonation) to read metrics.

1. In **Google Cloud Console**, go to **IAM & Admin** → **Service Accounts**.
2. Click **Create Service Account**.
3. Provide a **name** (e.g. `groundcover-integrations`) and **description** (e.g. "groundcover GCP Monitoring integration").
4. Click **Create and Continue**.
5. In **Grant this service account access to the project**, add the role **Monitoring Viewer** (`roles/monitoring.viewer`).
6. Click **Continue** → **Done**.

Note the **Service Account email** (e.g. `groundcover-integrations@your-project-id.iam.gserviceaccount.com`); you will use it in the App wizard and (if applicable) in Helm.

---

## Step 2: Grant groundcover permission to impersonate the Service Account

groundcover's backend uses a dedicated integration service account (**\<integrations-sa\>**) that must be able to impersonate your Service Account to call the Monitoring API.

1. In GCP Console, open the Service Account you created in Step 1.
2. Go to the **Permissions** tab → **View by Principals** (or **Grant access**).
3. Click **Grant Access** (or **Add principal**).
4. In **New principals**, enter the **\<integrations-sa\>** principal provided by the groundcover team (e.g. a service account email from groundcover's GCP project).
5. In **Role**, select **Service Account Token Creator** (`roles/iam.serviceAccountTokenCreator`).
6. Save.

Replace the principal with the exact value provided by groundcover. You can add multiple principals if you have more than one integration identity.

---

## Step 3: Configure the integration in the groundcover App

The GCP integration is configured in the groundcover UI; your BYOC sensor (on EKS) will receive the configuration.

1. In groundcover, go to **Settings** → **Integrations** → **Data Sources** ([direct link](https://app.groundcover.com/settings/integrations/data-sources)). Only users with Admin permissions can access this.
2. Select **Google Cloud Platform** and follow the **3 steps** in the wizard.
3. In **Step 1**, provide:
   - Your **GCP project ID** (and optionally additional projects).
   - The **Service Account** email from Step 1 (the one with Monitoring Viewer).
4. Complete the wizard: set the **polling interval** and which **metric prefixes** (services) to ingest (e.g. `compute.googleapis.com`, `cloudsql.googleapis.com`).

No AWS IAM or Kubernetes changes are required for this step; the integration is managed in the App.

---

## Step 4 (Optional): Kubernetes secret in EKS for GCP credentials

**Why this is optional:** In the default setup (Path A), groundcover’s backend calls GCP using impersonation; the sensor in EKS never needs your GCP credentials. This step is only required when the **integrations agent in your cluster** (Path B) is the one calling the Monitoring API and must authenticate with a key file.

**How it functions when used:** You create a Kubernetes secret that holds your GCP Service Account JSON key (e.g. from IAM → Service Accounts → Keys). The integrations agent pod is configured (via Helm or the chart) to mount this secret or set `GOOGLE_APPLICATION_CREDENTIALS` to point at it. At runtime, the agent reads the key, authenticates to GCP as that Service Account, and pulls metrics from the Monitoring API. The key never leaves your cluster; rotation is your responsibility (recreate the secret and restart the agent).

If you use a **key file** for the integrations agent (e.g. for testing or a non-impersonation path), create the secret in the **same EKS cluster and namespace** where the groundcover sensor runs.

Example (replace placeholders and secret name):

```bash
# Option A: Secret from a JSON key file
kubectl create secret generic gcp-groundcover-integrations \
  --namespace <groundcover> \
  --from-file=credentials.json=/path/to/your-service-account-key.json
```

Or use the [secret template](secret-template.yaml) and fill in the base64-encoded key or use `kubectl create secret ... --from-literal=...` for key content. Use the **secret name** and **key** (e.g. `credentials.json`) in Helm values if you reference them (Step 5).

---

## Step 5 (Optional): Configure groundcover sensor Helm values for GCP

**Why this is optional:** When the integration runs from groundcover’s backend (Path A), the project, metric prefixes, and interval are configured in the App wizard (step 3); the sensor receives that configuration from the backend and does not need a Helm-defined GCP target. This step is only needed when the **integrations agent in your cluster** (Path B) is responsible for GCP polling and its target list is defined via Helm (or when you explicitly manage all integration targets in the chart).

**How it functions when used:** You add a `googlecloudmonitoring` (or equivalent) target under `integrationsAgent.targets` in your Helm values, with `projectId`, `metricPrefixes`, and `interval`. On deploy, the chart passes this to the integrations agent. The agent then polls the Google Cloud Monitoring API for those projects and prefixes at the given interval and sends the metrics into your BYOC pipeline. If you also use step 4, the agent uses the credentials from the secret to authenticate; otherwise it may rely on another mechanism (e.g. workload identity) if configured.

If your deployment uses Helm to enable the integrations agent and GCP Monitoring target, add the following. Replace placeholders with your GCP project ID, metric prefixes, and (if used) secret name.

### 5.1 Enable integrations agent and GCP Monitoring target

```yaml
global:
  integrations:
    agent:
      enabled: true

integrationsAgent:
  targets:
    googlecloudmonitoring:   # or gcp / gcm depending on chart
      - projectId: <GCP_PROJECT_ID>
        interval: 5m
        metricPrefixes:
          - compute.googleapis.com
          - cloudsql.googleapis.com
          # Add prefixes from: https://cloud.google.com/monitoring/api/metrics_gcp
        extraLabels:
          environment: "gcp"
```

Use the **metric prefix** list that matches the services you want (see [Supported GCP services](#supported-gcp-services)).

### 5.2 (Optional) Inject GCP credentials from secret

If the sensor runs with a key file in the cluster (instead of or in addition to App-configured impersonation):

```yaml
integrationsAgent:
  env:
    - name: GOOGLE_APPLICATION_CREDENTIALS
      value: /path/to/credentials.json
    # If credentials are mounted from a secret, e.g.:
  volumeMounts:
    - name: gcp-credentials
      mountPath: /path/to
      readOnly: true
  volumes:
    - name: gcp-credentials
      secret:
        secretName: gcp-groundcover-integrations
        items:
          - key: credentials.json
            path: credentials.json
```

Adjust `volumeMounts` / `volumes` to match your chart's structure (e.g. under `integrationsAgent` or a shared agent pod spec). Use the same secret name as in Step 4.

---

## Multiple GCP projects

You can add more GCP Monitoring targets with different `projectId` and (if applicable) different Service Accounts or metric prefixes. Repeat the Service Account and impersonation setup per project as needed, and reference each project in the App wizard or in Helm targets.

---

## Supported GCP services

groundcover supports every GCP service in [GCP metrics](https://cloud.google.com/monitoring/api/metrics_gcp). Specify a **prefix** to pull all metrics for a service (e.g. `cloudsql.googleapis.com`) or a full metric path for a single metric.

<details>
<summary>List of supported service prefixes (examples)</summary>

```
actions
aiplatform
alloydb
apigateway
apigee
appengine
apphub
artifactregistry
autoscaler
backupdr
baremetalsolution
bigquery
bigquerybiengine
bigquerydatatransfer
bigquerystorage
bigtable
billingbudgets
blockchainnodeengine
certificatemanager
chronicle
cloudaicompanion
cloudbuild
clouddeploy
cloudfunctions
cloudkms
cloudsql
cloudtasks
cloudtrace
composer
compute
connectors
contactcenterinsights
container
dataflow
datamigration
dataplex
dataproc
datastore
datastream
dbinsights
dialogflow
discoveryengine
displayvideo
dlp
dns
earthengine
edgecache
edgecontainer
eventarc
file
firebaseappcheck
firebaseapphosting
firebaseauth
firebasedatabase
firebasedataconnect
firebaseextensions
firebasehosting
firebasestorage
firestore
firewallinsights
fleetengine
gkebackup
healthcare
iam
identitytoolkit
ids
integrations
interconnect
livestream
loadbalancing
logging
managedflink
managedidentities
managedkafka
maps
memcache
memorystore
metastore
ml
monitoring
netapp
networkconnectivity
networking
networksecurity
networkservices
oracledatabase
osconfig
parallelstore
privateca
pubsub
pubsublite
recaptchaenterprise
recommendationengine
redis
retail
router
run
serviceruntime
spanner
storage
storagetransfer
telcoautomation
tpu
trafficdirector
transferappliance
translationhub
videostitcher
visionai
vpcaccess
vpn
workflows
```

</details>

Use the same prefixes in the App wizard and (if applicable) in Helm `metricPrefixes`.

---

## References

- [Ingest Google Cloud Monitoring Metrics | groundcover docs](https://docs.groundcover.com/integrations/data-sources/google-cloud-monitoring/ingest-google-cloud-monitoring-metrics)
- [GCP Monitoring API – Metrics list](https://cloud.google.com/monitoring/api/metrics_gcp)
- [BYOC – Bring Your Own Cloud | groundcover](https://docs.groundcover.com/architecture/byoc)
