#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "Usage: $0 <environment>"
  echo "Example: $0 prod"
  exit 1
fi

ENV="$1"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

echo "==> Rolling back '${ENV}' to previous commit..."

cd "$REPO_ROOT"

# Get the previous commit SHA for the overlay directory
OVERLAY_PATH="apps/backend/overlays/${ENV}"
PREVIOUS_SHA=$(git log --oneline --follow -- "${OVERLAY_PATH}" | sed -n '2p' | awk '{print $1}')

if [ -z "$PREVIOUS_SHA" ]; then
  echo "Error: No previous commit found for ${OVERLAY_PATH}"
  exit 1
fi

echo "Previous commit: ${PREVIOUS_SHA}"

# Checkout the previous version of the overlay
git checkout "${PREVIOUS_SHA}" -- "${OVERLAY_PATH}"

echo "==> Committing rollback..."
git add "${OVERLAY_PATH}"
git commit -m "rollback: revert ${ENV} to ${PREVIOUS_SHA}"
git push origin main

echo "Rollback complete for '${ENV}'."
