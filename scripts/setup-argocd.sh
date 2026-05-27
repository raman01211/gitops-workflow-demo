#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

echo "==> Installing ArgoCD..."
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

echo "==> Waiting for ArgoCD server to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment/argocd-server -n argocd
kubectl wait --for=condition=available --timeout=300s deployment/argocd-applicationset-controller -n argocd

echo "==> Applying ArgoCD project..."
kubectl apply -f "$REPO_ROOT/infrastructure/argocd/project.yaml"

echo "==> Applying cluster config..."
kubectl apply -f "$REPO_ROOT/infrastructure/argocd/cluster-config.yaml"

echo "==> Applying ApplicationSet..."
kubectl apply -f "$REPO_ROOT/infrastructure/argocd/application-set.yaml"

echo "==> Retrieving admin password..."
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
echo ""

echo "ArgoCD setup complete."
