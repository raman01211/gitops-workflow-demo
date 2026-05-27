# GitOps Workflow Demo

![ArgoCD](https://img.shields.io/badge/ArgoCD-2.12-orange?logo=argo)
![Kustomize](https://img.shields.io/badge/Kustomize-v5-green?logo=kubernetes)
![Kubernetes](https://img.shields.io/badge/Kubernetes-1.31-blue?logo=kubernetes)
![Flux](https://img.shields.io/badge/Flux-2.4-blue?logo=flux)
![SOPS](https://img.shields.io/badge/SOPS-3.9-yellow?logo=keybase)

## Architecture

```
                         ┌──────────────────────────────────┐
                         │         GitHub Repository         │
                         │     gitops-workflow-demo         │
                         └───────┬──────────────────┬───────┘
                                 │                  │
                    ┌────────────┴────┐    ┌────────┴────────────┐
                    │  apps/          │    │  infrastructure/    │
                    │  backend/       │    │  argocd/            │
                    │  overlays/      │    │  namespaces/        │
                    └────────────┬────┘    └────────┬────────────┘
                                 │                  │
                    ┌────────────┴──────────────────┴────────────┐
                    │              ArgoCD (Control Plane)        │
                    │    ApplicationSet → App-of-Apps Pattern    │
                    └────┬──────────┬──────────┬─────────────────┘
                         │          │          │
                    ┌────┴───┐ ┌───┴────┐ ┌───┴────┐
                    │ Dev    │ │Staging │ │ Prod   │
                    │Cluster │ │Cluster │ │Cluster │
                    └────────┘ └────────┘ └────────┘
                         │          │          │
                    ┌────┴──────────┴──────────┴────┐
                    │        Promotion Flow         │
                    │  dev → staging → prod         │
                    │  (Kustomize overlay promote)  │
                    └───────────────────────────────┘
```

## Features

- **ApplicationSet** – App-of-apps pattern for multi-environment GitOps
- **Kustomize Overlays** – Environment-specific config with base inheritance
- **Cross-Environment Promotion** – Scripted dev→staging→prod workflow
- **SOPS Secrets** – Encrypted secrets committed to repo
- **Progressive Delivery** – Canary labels, PDB, pod anti-affinity for prod
- **Cluster Bootstrapping** – One-command cluster setup
- **Policy-as-Code** – Kyverno + OPA/Gatekeeper guardrails
- **HPA & Resource Management** – Per-environment scaling and limits

## Directory Structure

```
gitops-workflow-demo/
├── apps/
│   └── backend/
│       ├── base/                  # Shared base manifests
│       │   ├── kustomization.yaml
│       │   ├── deployment.yaml
│       │   ├── service.yaml
│       │   ├── configmap.yaml
│       │   └── hpa.yaml
│       └── overlays/
│           ├── dev/               # Dev-specific overrides
│           │   └── kustomization.yaml
│           ├── staging/           # Staging-specific overrides
│           │   └── kustomization.yaml
│           └── prod/              # Production-grade config
│               ├── kustomization.yaml
│               └── pdb.yaml
├── infrastructure/
│   ├── argocd/
│   │   ├── application-set.yaml
│   │   ├── project.yaml
│   │   └── cluster-config.yaml
│   └── namespaces/
│       ├── dev-ns.yaml
│       ├── staging-ns.yaml
│       └── prod-ns.yaml
├── policies/
│   ├── kyverno/
│   │   ├── require-labels.yaml
│   │   ├── restrict-latest-tag.yaml
│   │   └── require-resource-limits.yaml
│   └── opa/
│       ├── constraint-template.yaml
│       └── constraint.yaml
├── secrets/
│   └── sops/
│       ├── .sops.yaml
│       ├── secrets-dev.yaml.enc
│       └── secrets-prod.yaml.enc
├── docker/
│   ├── Dockerfile
│   ├── app.py
│   └── index.html
├── scripts/
│   ├── setup-argocd.sh
│   ├── bootstrap.sh
│   ├── promote.sh
│   └── rollback.sh
├── docker-compose.yml
├── Makefile
├── .gitignore
└── README.md
```

## Quick Start

```bash
# Bootstrap everything (kind cluster + ArgoCD + apps)
make up

# Deploy to dev
make deploy-dev

# Promote through environments
make promote-staging
make promote-prod

# Open ArgoCD dashboard
make dashboard

# Rollback if needed
make rollback ENV=prod

# Clean up
make down
```

## Prerequisites

| Tool       | Version | Purpose                    |
|------------|---------|----------------------------|
| kind       | ≥0.23   | Local Kubernetes clusters  |
| kubectl    | ≥1.28   | Kubernetes CLI             |
| argocd     | ≥2.12   | ArgoCD CLI                 |
| kustomize  | ≥5.0    | Kustomize CLI              |
| age        | ≥1.1    | SOPS encryption            |
| sops       | ≥3.9    | Secret management          |
| docker     | ≥24     | Container runtime          |

## Commands

| Command                    | Description                            |
|----------------------------|----------------------------------------|
| `make up`                  | Bootstrap kind cluster + ArgoCD        |
| `make down`                | Tear down everything                   |
| `make deploy-dev`          | Deploy application to dev              |
| `make promote-staging`     | Promote dev → staging                  |
| `make promote-prod`        | Promote staging → prod                 |
| `make rollback ENV=<env>`  | Rollback environment to previous SHA   |
| `make dashboard`           | Open ArgoCD web UI                     |
| `make sync`                | Force sync all ArgoCD applications     |
| `make clean`               | Remove all kind clusters and artifacts |

## License

MIT
