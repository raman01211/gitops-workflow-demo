#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "Usage: $0 <source-env> <target-env>"
  echo "Example: $0 dev staging"
  exit 1
fi

SOURCE_ENV="$1"
TARGET_ENV="$2"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

echo "==> Promoting from '${SOURCE_ENV}' to '${TARGET_ENV}'..."

SOURCE_OVERLAY="${REPO_ROOT}/apps/backend/overlays/${SOURCE_ENV}"
TARGET_OVERLAY="${REPO_ROOT}/apps/backend/overlays/${TARGET_ENV}"

if [ ! -d "$SOURCE_OVERLAY" ]; then
  echo "Error: Source overlay '${SOURCE_ENV}' not found at ${SOURCE_OVERLAY}"
  exit 1
fi

if [ ! -d "$TARGET_OVERLAY" ]; then
  echo "Error: Target overlay '${TARGET_ENV}' not found at ${TARGET_OVERLAY}"
  exit 1
fi

# Copy source config values to target
echo "==> Syncing config values..."
cp "${SOURCE_OVERLAY}/kustomization.yaml" "${TARGET_OVERLAY}/kustomization.yaml"

# Update environment-specific labels
sed -i '' "s/environment: ${SOURCE_ENV}/environment: ${TARGET_ENV}/g" "${TARGET_OVERLAY}/kustomization.yaml"
sed -i '' "s/ENVIRONMENT=${SOURCE_ENV}/ENVIRONMENT=${TARGET_ENV}/g" "${TARGET_OVERLAY}/kustomization.yaml"

echo "==> Committing promotion..."
cd "$REPO_ROOT"
git add "apps/backend/overlays/${TARGET_ENV}/"
git commit -m "chore: promote ${SOURCE_ENV} -> ${TARGET_ENV}"
git push origin main

echo "==> Promotion commit pushed. ArgoCD will auto-sync."
echo "Promotion complete: ${SOURCE_ENV} -> ${TARGET_ENV}"
