#!/usr/bin/env bash
# =========================================================
# AWS deployment helper script
# =========================================================
# Fetches cluster credentials for the EKS cluster defined in
# config/aws.yaml. No real credentials are embedded here —
# AWS auth is expected to be provided via GitHub Actions
# secrets (AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY) or,
# preferably, via OIDC role assumption.
#
# Expected environment variables:
#   AWS_REGION   - e.g. us-east-1
#   EKS_CLUSTER   - EKS cluster name (from config/aws.yaml: cluster)
# =========================================================

set -euo pipefail

echo "==> Configuring AWS credentials (placeholder)"
# In a real pipeline, credentials would already be configured via
# the aws-actions/configure-aws-credentials GitHub Action, or via:
#   export AWS_ACCESS_KEY_ID=...
#   export AWS_SECRET_ACCESS_KEY=...
#   export AWS_SESSION_TOKEN=...

echo "==> Fetching EKS kubeconfig for cluster: ${EKS_CLUSTER}"
# Placeholder command — uncomment to run for real:
# aws eks update-kubeconfig --region "${AWS_REGION}" --name "${EKS_CLUSTER}"
echo "aws eks update-kubeconfig --region ${AWS_REGION} --name ${EKS_CLUSTER}"

echo "==> AWS cluster credentials ready (placeholder)"
