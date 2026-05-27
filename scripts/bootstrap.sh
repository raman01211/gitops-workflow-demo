#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
CLUSTER_NAME="gitops-demo"

echo "==> GitOps Workflow Demo Bootstrap"
echo "=================================="

# Step 1: Create kind cluster
echo "==> Creating kind cluster '${CLUSTER_NAME}'..."
if kind get clusters | grep -q "^${CLUSTER_NAME}$"; then
  echo "Cluster '${CLUSTER_NAME}' already exists, skipping."
else
  cat <<EOF | kind create cluster --name "${CLUSTER_NAME}" --config=-
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: worker
EOF
fi

echo "==> Waiting for cluster to be ready..."
kubectl wait --for=condition=Ready nodes --all --timeout=120s

# Step 2: Create namespaces
echo "==> Creating namespaces..."
kubectl apply -f "$REPO_ROOT/infrastructure/namespaces/dev-ns.yaml"
kubectl apply -f "$REPO_ROOT/infrastructure/namespaces/staging-ns.yaml"
kubectl apply -f "$REPO_ROOT/infrastructure/namespaces/prod-ns.yaml"

# Step 3: Install ArgoCD
echo "==> Setting up ArgoCD..."
bash "$REPO_ROOT/scripts/setup-argocd.sh"

# Step 4: Apply Kyverno policies (if Kyverno is installed)
echo "==> Applying Kyverno policies..."
if kubectl get crd clusterpolicies.kyverno.io &>/dev/null; then
  kubectl apply -f "$REPO_ROOT/policies/kyverno/"
  echo "Kyverno policies applied."
else
  echo "Kyverno not detected, skipping policy application."
fi

# Step 5: Apply OPA constraints (if Gatekeeper is installed)
echo "==> Applying OPA constraints..."
if kubectl get crd constraints.gatekeeper.sh &>/dev/null; then
  kubectl apply -f "$REPO_ROOT/policies/opa/"
  echo "OPA constraints applied."
else
  echo "Gatekeeper not detected, skipping constraint application."
fi

echo ""
echo "=================================="
echo "Bootstrap complete!"
echo ""
echo "Next steps:"
echo "  make deploy-dev"
echo "  make promote-staging"
echo "  make promote-prod"
echo "  make dashboard"
