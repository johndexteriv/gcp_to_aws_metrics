# Supported GCP services (metric prefixes)

groundcover can ingest metrics from every GCP service listed in the [GCP Monitoring API metrics reference](https://cloud.google.com/monitoring/api/metrics_gcp). Use a **prefix** to pull all metrics for a service (e.g. `cloudsql.googleapis.com`) or a full metric path for a single metric.

## Example prefixes

Use these as `metricPrefixes` in the App wizard or in Helm values.

| Prefix | Service |
|--------|---------|
| `compute.googleapis.com` | Compute Engine |
| `cloudsql.googleapis.com` | Cloud SQL |
| `run.googleapis.com` | Cloud Run |
| `container.googleapis.com` | GKE |
| `bigquery.googleapis.com` | BigQuery |
| `pubsub.googleapis.com` | Pub/Sub |
| `storage.googleapis.com` | Cloud Storage |
| `logging.googleapis.com` | Cloud Logging |
| `monitoring.googleapis.com` | Cloud Monitoring |

## Full list (alphabetical)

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

Source: [cloud.google.com/monitoring/api/metrics_gcp](https://cloud.google.com/monitoring/api/metrics_gcp).
