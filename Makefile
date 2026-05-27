SHELL := /bin/bash
ENV ?= dev
NAMESPACE ?= $(ENV)
APP_NAME := backend

.PHONY: up down deploy-dev promote-staging promote-prod rollback dashboard sync clean

up:
	@echo "==> Bootstrapping kind cluster and ArgoCD..."
	chmod +x scripts/bootstrap.sh
	./scripts/bootstrap.sh

down:
	@echo "==> Tearing down..."
	kind delete cluster --name gitops-demo 2>/dev/null || true
	docker compose down -v 2>/dev/null || true

deploy-dev: up
	@echo "==> Deploying to dev..."
	kustomize build apps/backend/overlays/dev | kubectl apply -f - -n dev

promote-staging:
	@echo "==> Promoting dev to staging..."
	chmod +x scripts/promote.sh
	./scripts/promote.sh dev staging

promote-prod:
	@echo "==> Promoting staging to prod..."
	chmod +x scripts/promote.sh
	./scripts/promote.sh staging prod

rollback:
	@echo "==> Rolling back $(ENV)..."
	chmod +x scripts/rollback.sh
	./scripts/rollback.sh $(ENV)

dashboard:
	@echo "==> Opening ArgoCD dashboard..."
	@kubectl port-forward svc/argocd-server -n argocd 8080:443 2>/dev/null &
	@sleep 2
	@echo "ArgoCD UI: https://localhost:8080"
	@echo "Username: admin"
	@echo "Password: kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath={.data.password} | base64 -d"

sync:
	@echo "==> Syncing all ArgoCD applications..."
	argocd app sync -l app.kubernetes.io/part-of=gitops-demo

clean: down
	@echo "==> Cleaning up..."
	rm -rf docker-compose.yml
