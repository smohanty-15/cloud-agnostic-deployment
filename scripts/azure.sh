#!/usr/bin/env bash
# =========================================================
# Azure deployment helper script
# =========================================================
# Fetches cluster credentials for the AKS cluster defined in
# config/azure.yaml. No real credentials are embedded here —
# Azure auth is expected to be provided via GitHub Actions
# secrets (AZURE_CLIENT_ID / AZURE_CLIENT_SECRET / AZURE_TENANT_ID)
# or via OIDC federation.
#
# Expected environment variables:
#   AZURE_RESOURCE_GROUP - resource group (from config/azure.yaml)
#   AKS_CLUSTER            - AKS cluster name (from config/azure.yaml: cluster)
# =========================================================

set -euo pipefail

echo "==> Logging in to Azure (placeholder)"
# Placeholder login. In a real pipeline this would be:
#   az login --service-principal -u "${AZURE_CLIENT_ID}" \
#     -p "${AZURE_CLIENT_SECRET}" --tenant "${AZURE_TENANT_ID}"
echo "az login --service-principal -u \$AZURE_CLIENT_ID -p \$AZURE_CLIENT_SECRET --tenant \$AZURE_TENANT_ID"

echo "==> Fetching AKS credentials for cluster: ${AKS_CLUSTER}"
# Placeholder command — uncomment to run for real:
# az aks get-credentials --resource-group "${AZURE_RESOURCE_GROUP}" --name "${AKS_CLUSTER}" --overwrite-existing
echo "az aks get-credentials --resource-group ${AZURE_RESOURCE_GROUP} --name ${AKS_CLUSTER} --overwrite-existing"

echo "==> Azure cluster credentials ready (placeholder)"
