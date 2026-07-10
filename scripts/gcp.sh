#!/usr/bin/env bash
# =========================================================
# GCP deployment helper script
# =========================================================
# Fetches cluster credentials for the GKE cluster defined in
# config/gcp.yaml.
#
# Expected environment variables:
#   GCP_PROJECT_ID - target GCP project ID
#   GCP_ZONE         - zone of the GKE cluster (from config/gcp.yaml)
#   GKE_CLUSTER       - GKE cluster name (from config/gcp.yaml: cluster)
#   GCP_SERVICE_ACCOUNT_KEY (or GCP_SERVICE_ACCOUNT_KEY_FILE)
#                       - Service Account key / Workload Identity
#                         Federation credentials (via GitHub Actions
#                         secrets, or preferably OIDC)
#   DEPLOY_MODE          - "simulate" (default) or "live". Controls
#                         whether the real GCP commands below actually
#                         execute. Set by deploy.yml from the
#                         workflow_dispatch "mode" input.
# =========================================================

set -euo pipefail

DEPLOY_MODE="${DEPLOY_MODE:-simulate}"

if [ "${DEPLOY_MODE}" = "live" ]; then
  # -------------------------------------------------------
  # PRODUCTION CODE — REAL, INDUSTRY-STANDARD COMMANDS
  # -------------------------------------------------------
  # This is the actual command that runs in a live environment.
  # It only executes because mode=live was selected at
  # workflow_dispatch time and real GCP credentials/cluster
  # are expected to exist.
  echo "==> Authenticating to Google Cloud"
  echo "${GCP_SERVICE_ACCOUNT_KEY}" | gcloud auth activate-service-account --key-file=-

  echo "==> Setting active GCP project: ${GCP_PROJECT_ID}"
  gcloud config set project "${GCP_PROJECT_ID}"

  echo "==> Fetching GKE credentials for cluster: ${GKE_CLUSTER}"
  gcloud container clusters get-credentials "${GKE_CLUSTER}" \
    --zone "${GCP_ZONE}" --project "${GCP_PROJECT_ID}"

  echo "==> GCP cluster credentials ready"
  # -------------------------------------------------------
else
  # -------------------------------------------------------
  # POC SIMULATION MODE — active right now (no GCP account yet)
  # -------------------------------------------------------
  # Mirrors the production block above but performs no real
  # network/API call. Exists to prove the pipeline reaches this
  # stage correctly and to show exactly what commands would run.
  # Switches to the real block above automatically once mode=live
  # is selected at workflow_dispatch time — nothing to uncomment.
  echo "==> [SIMULATION] Authenticating to Google Cloud (no real GCP account configured yet)"
  echo "==> [SIMULATION] Commands that would run in production:"
  echo "    gcloud auth activate-service-account --key-file=<GCP_SERVICE_ACCOUNT_KEY_FILE>"
  echo "    gcloud config set project ${GCP_PROJECT_ID:-<GCP_PROJECT_ID>}"
  echo "    gcloud container clusters get-credentials ${GKE_CLUSTER:-<GKE_CLUSTER>} --zone ${GCP_ZONE:-<GCP_ZONE>} --project ${GCP_PROJECT_ID:-<GCP_PROJECT_ID>}"
  echo "==> [SIMULATION] Skipping real GCP authentication — no live GKE cluster to attach to"
  echo "==> [SIMULATION] GCP credential step completed (simulated)"
  # -------------------------------------------------------
fi
