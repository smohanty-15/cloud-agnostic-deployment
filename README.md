# deployment-repo

This repository contains the Kubernetes manifests and CD pipeline for the
**Cloud Agnostic Deployment Platform** proof of concept. It is paired with
`application-repo`, which builds and publishes the Docker image this
repository deploys.

## What this repository does

Given an image tag (produced by `application-repo`'s CI pipeline) and a
target cloud provider chosen at run-time, this repository:

1. Authenticates to the selected cloud's Kubernetes cluster (EKS, AKS, or GKE).
2. Renders a single set of generic Kubernetes manifests using cloud-specific
   values pulled from `config/<cloud>.yaml`.
3. Applies those manifests with `kubectl`.
4. Waits for the rollout to complete.

No Helm, no Terraform — plain Kubernetes YAML plus shell scripts and
`sed`-based templating.

## Architecture

```
                 ┌────────────────────┐
                 │  application-repo   │
                 │  (build + push)     │
                 └──────────┬──────────┘
                            │ image:tag
                            ▼
                 ┌────────────────────┐
                 │  deployment-repo    │
                 │  workflow_dispatch  │
                 │  input: cloud       │
                 └──────────┬──────────┘
                            │
              ┌─────────────┼─────────────┐
              ▼             ▼             ▼
            AWS           Azure          GCP
           (EKS)          (AKS)          (GKE)
              │             │             │
              └─────────────┴─────────────┘
                            │
                 Same k8s/*.yaml manifests
                 rendered with config/<cloud>.yaml
```

The same `k8s/deployment.yaml`, `k8s/service.yaml`, and `k8s/ingress.yaml`
are used regardless of cloud. Cloud-specific differences (cluster name,
namespace, image repository, ingress class, hostname) live entirely in
`config/<cloud>.yaml` and are substituted into the manifests at deploy
time.

## Folder structure

```
deployment-repo/
├── k8s/
│   ├── deployment.yaml     # Generic Deployment (image is a placeholder)
│   ├── service.yaml        # Generic ClusterIP Service
│   └── ingress.yaml        # Generic Ingress (ingressClassName is a placeholder)
├── config/
│   ├── aws.yaml             # cloud, cluster, namespace, registry, imageRepository, ingressClass
│   ├── azure.yaml
│   └── gcp.yaml
├── scripts/
│   ├── aws.sh                # aws eks update-kubeconfig (placeholder)
│   ├── azure.sh               # az aks get-credentials (placeholder)
│   └── gcp.sh                 # gcloud container clusters get-credentials (placeholder)
├── .github/workflows/
│   └── deploy.yml             # CD pipeline
└── README.md
```

## CD pipeline

The workflow at `.github/workflows/deploy.yml` is triggered manually via
**workflow_dispatch** with two inputs:

- `cloud` — one of `aws`, `azure`, `gcp`
- `image_tag` — the image tag published by `application-repo`'s CI pipeline
  (typically the commit SHA)

Steps:

1. **Read config** — parse `config/<cloud>.yaml` with `yq` to extract
   `cluster`, `namespace`, `imageRepository`, `ingressClass`, and `hostname`.
2. **Execute cloud shell script** — `scripts/<cloud>.sh` authenticates and
   fetches `kubectl` credentials for the target cluster.
3. **Replace image tag** — the generic manifests in `k8s/` contain
   placeholders (`IMAGE_PLACEHOLDER`, `__NAMESPACE__`, `__INGRESS_CLASS__`,
   `__HOSTNAME__`) that are substituted with `sed` using values from the
   selected config file and the `image_tag` input, producing rendered
   manifests under `rendered/`.
4. **Run kubectl apply** — the rendered manifests are applied to the
   cluster (namespace is created first if it doesn't already exist).
5. **Wait for rollout** — `kubectl rollout status` blocks until the new
   Pods are ready (or the 180s timeout is hit).

### How cloud selection works

| Value   | Target             | Config file        | Script          |
|---------|---------------------|---------------------|------------------|
| `aws`   | Amazon EKS           | `config/aws.yaml`   | `scripts/aws.sh`   |
| `azure` | Azure AKS             | `config/azure.yaml` | `scripts/azure.sh` |
| `gcp`   | Google GKE            | `config/gcp.yaml`   | `scripts/gcp.sh`   |

Each script's only job is to produce a working `kubectl` context for its
cloud's cluster. Everything downstream (rendering manifests, applying them,
waiting for rollout) is identical regardless of cloud.

### How to add a new cloud

1. Create `config/<newcloud>.yaml` with the same keys as the existing
   files: `cloud`, `cluster`, `namespace`, `registry`, `imageRepository`,
   `ingressClass`, `hostname`.
2. Create `scripts/<newcloud>.sh` that authenticates and produces a valid
   `kubectl` context for the new cluster (following the pattern in
   `scripts/aws.sh`, `scripts/azure.sh`, or `scripts/gcp.sh`).
3. Add `<newcloud>` to the `cloud` input's `options` list in
   `.github/workflows/deploy.yml`.
4. Add an `if: github.event.inputs.cloud == '<newcloud>'` credential step
   in `deploy.yml` that runs your new script with the required secrets.
5. Add any required secrets in the repository's GitHub Actions settings.

No changes to `k8s/*.yaml` are required — the manifests are already
cloud-agnostic.

### How registry selection works

The registry used to pull the image at deploy time is defined per cloud in
`config/<cloud>.yaml` (`registry` and `imageRepository` fields), and is
expected to match the registry the image was pushed to by
`application-repo`'s CI pipeline (e.g. `aws` → `ecr`, `azure` → `acr`,
`gcp` → `gar`). Kubernetes itself just pulls whatever fully-qualified image
reference is rendered into `k8s/deployment.yaml` — it has no registry
selection logic of its own, keeping the manifests simple and portable.

## Manual usage (outside CI)

```bash
# Example: deploy to AWS manually
export IMAGE_TAG=<git-sha-from-application-repo>

# 1. Get credentials
AWS_REGION=us-east-1 EKS_CLUSTER=cloud-agnostic-demo-eks ./scripts/aws.sh

# 2. Render manifests
sed -e "s#IMAGE_PLACEHOLDER#<account>.dkr.ecr.us-east-1.amazonaws.com/cloud-agnostic-demo:${IMAGE_TAG}#g" \
    -e "s#__NAMESPACE__#cloud-agnostic-demo#g" \
    -e "s#__INGRESS_CLASS__#alb#g" \
    -e "s#__HOSTNAME__#demo.aws.example.com#g" \
    k8s/deployment.yaml > rendered-deployment.yaml

# 3. Apply
kubectl apply -f rendered-deployment.yaml
```

## Related repository

Images deployed by this repository are built and published by the
companion [`application-repo`](../application-repo), which supports
pushing to Docker Hub, AWS ECR, Azure ACR, or Google Artifact Registry.
