#!/usr/bin/env bash
# =========================================================
# AWS deployment helper script
# =========================================================
# Fetches cluster credentials for the EKS cluster defined in
# config/aws.yaml.
#
# Expected environment variables:
#   AWS_REGION   - e.g. us-east-1
#   EKS_CLUSTER   - EKS cluster name (from config/aws.yaml: cluster)
#   AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY / AWS_SESSION_TOKEN
#                   - AWS credentials (via GitHub Actions secrets,
#                     or preferably OIDC role assumption)
#   DEPLOY_MODE     - "simulate" (default) or "live". Controls
#                     whether the real AWS command below actually
#                     executes. Set by deploy.yml from the
#                     workflow_dispatch "mode" input.
# =========================================================

set -euo pipefail

DEPLOY_MODE="${DEPLOY_MODE:-simulate}"

if [ "${DEPLOY_MODE}" = "live" ]; then
  # -------------------------------------------------------
  # PRODUCTION CODE — REAL, INDUSTRY-STANDARD COMMANDS
  # -------------------------------------------------------
  # This is the actual command that runs in a live environment.
  # It only executes because mode=live was selected at
  # workflow_dispatch time and real AWS credentials/cluster
  # are expected to exist.
  echo "==> Configuring AWS credentials"
  # Credentials are normally already configured at this point via
  # the aws-actions/configure-aws-credentials GitHub Action, or via:
  #   export AWS_ACCESS_KEY_ID=...
  #   export AWS_SECRET_ACCESS_KEY=...
  #   export AWS_SESSION_TOKEN=...

  echo "==> Fetching EKS kubeconfig for cluster: ${EKS_CLUSTER}"
  aws eks update-kubeconfig --region "${AWS_REGION}" --name "${EKS_CLUSTER}"

  echo "==> AWS cluster credentials ready"
  # -------------------------------------------------------
else
  # -------------------------------------------------------
  # POC SIMULATION MODE — active right now (no AWS account yet)
  # -------------------------------------------------------
  # Mirrors the production block above but performs no real
  # network/API call. Exists to prove the pipeline reaches this
  # stage correctly and to show exactly what command would run.
  # Switches to the real block above automatically once mode=live
  # is selected at workflow_dispatch time — nothing to uncomment.
  echo "==> [SIMULATION] Configuring AWS credentials (no real AWS account configured yet)"
  echo "==> [SIMULATION] Command that would run in production:"
  echo "    aws eks update-kubeconfig --region ${AWS_REGION:-<AWS_REGION>} --name ${EKS_CLUSTER:-<EKS_CLUSTER>}"
  echo "==> [SIMULATION] Skipping real AWS authentication — no live EKS cluster to attach to"
  echo "==> [SIMULATION] AWS credential step completed (simulated)"
  # -------------------------------------------------------
fi
