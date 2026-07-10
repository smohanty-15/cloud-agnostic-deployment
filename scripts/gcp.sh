#!/usr/bin/env bash
# =========================================================
# GCP deployment helper script
# =========================================================
# Fetches cluster credentials for the GKE cluster defined in
# config/gcp.yaml. No real credentials are embedded here —
# GCP auth is expected to be provided via a Service Account
# key or Workload Identity Federation, injected as a GitHub
# Actions secret (GCP_SERVICE_ACCOUNT_KEY) or via OIDC.
#
# Expected environment variables:
#   GCP_PROJECT_ID - target GCP project ID
#   GCP_ZONE         - zone of the GKE cluster (from config/gcp.yaml)
#   GKE_CLUSTER       - GKE cluster name (from config/gcp.yaml: cluster)
# =========================================================

set -euo pipefail

echo "==> Authenticating to Google Cloud (placeholder)"
# Placeholder login. In a real pipeline this would be:
#   echo "${GCP_SERVICE_ACCOUNT_KEY}" | gcloud auth activate-service-account --key-file=-
echo "gcloud auth activate-service-account --key-file=\$GCP_SERVICE_ACCOUNT_KEY_FILE"

echo "==> Setting active GCP project: ${GCP_PROJECT_ID}"
# gcloud config set project "${GCP_PROJECT_ID}"
echo "gcloud config set project ${GCP_PROJECT_ID}"

echo "==> Fetching GKE credentials for cluster: ${GKE_CLUSTER}"
# Placeholder command — uncomment to run for real:
# gcloud container clusters get-credentials "${GKE_CLUSTER}" --zone "${GCP_ZONE}" --project "${GCP_PROJECT_ID}"
echo "gcloud container clusters get-credentials ${GKE_CLUSTER} --zone ${GCP_ZONE} --project ${GCP_PROJECT_ID}"

echo "==> GCP cluster credentials ready (placeholder)"
