#!/usr/bin/env bash
# =========================================================
# Azure deployment helper script
# =========================================================
# Fetches cluster credentials for the AKS cluster defined in
# config/azure.yaml.
#
# Expected environment variables:
#   AZURE_RESOURCE_GROUP - resource group (from config/azure.yaml)
#   AKS_CLUSTER            - AKS cluster name (from config/azure.yaml: cluster)
#   AZURE_CLIENT_ID / AZURE_CLIENT_SECRET / AZURE_TENANT_ID
#                            - Service Principal credentials (via
#                              GitHub Actions secrets, or preferably
#                              OIDC federation)
#   DEPLOY_MODE              - "simulate" (default) or "live". Controls
#                              whether the real Azure commands below
#                              actually execute. Set by deploy.yml from
#                              the workflow_dispatch "mode" input.
# =========================================================

set -euo pipefail

DEPLOY_MODE="${DEPLOY_MODE:-simulate}"

if [ "${DEPLOY_MODE}" = "live" ]; then
  # -------------------------------------------------------
  # PRODUCTION CODE — REAL, INDUSTRY-STANDARD COMMANDS
  # -------------------------------------------------------
  # This is the actual command that runs in a live environment.
  # It only executes because mode=live was selected at
  # workflow_dispatch time and real Azure credentials/cluster
  # are expected to exist.
  echo "==> Logging in to Azure"
  az login --service-principal -u "${AZURE_CLIENT_ID}" \
    -p "${AZURE_CLIENT_SECRET}" --tenant "${AZURE_TENANT_ID}"

  echo "==> Fetching AKS credentials for cluster: ${AKS_CLUSTER}"
  az aks get-credentials --resource-group "${AZURE_RESOURCE_GROUP}" \
    --name "${AKS_CLUSTER}" --overwrite-existing

  echo "==> Azure cluster credentials ready"
  # -------------------------------------------------------
else
  # -------------------------------------------------------
  # POC SIMULATION MODE — active right now (no Azure account yet)
  # -------------------------------------------------------
  # Mirrors the production block above but performs no real
  # network/API call. Exists to prove the pipeline reaches this
  # stage correctly and to show exactly what commands would run.
  # Switches to the real block above automatically once mode=live
  # is selected at workflow_dispatch time — nothing to uncomment.
  echo "==> [SIMULATION] Logging in to Azure (no real Azure account configured yet)"
  echo "==> [SIMULATION] Commands that would run in production:"
  echo "    az login --service-principal -u ${AZURE_CLIENT_ID:-<AZURE_CLIENT_ID>} -p <secret> --tenant ${AZURE_TENANT_ID:-<AZURE_TENANT_ID>}"
  echo "    az aks get-credentials --resource-group ${AZURE_RESOURCE_GROUP:-<AZURE_RESOURCE_GROUP>} --name ${AKS_CLUSTER:-<AKS_CLUSTER>} --overwrite-existing"
  echo "==> [SIMULATION] Skipping real Azure authentication — no live AKS cluster to attach to"
  echo "==> [SIMULATION] Azure credential step completed (simulated)"
  # -------------------------------------------------------
fi
