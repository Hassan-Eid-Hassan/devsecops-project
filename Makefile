# ─────────────────────────────────────────────────────────────────
# DevSecOps Learning Lab — Makefile
# ─────────────────────────────────────────────────────────────────
#
# Local development commands to practice the DevSecOps pipeline
# before pushing to the CI/CD workflow.
#
# Usage:
#   make help          # Show all available commands
#   make setup         # Set up virtual environment and deps
#   make test          # Run unit tests with coverage
#   make mutation      # Run mutation testing
#   make scan-deps     # Scan dependencies for vulnerabilities
#   make docker-build  # Build Docker image locally
#   make trivy-base    # Scan base image for CVEs
#   make trivy-image   # Scan final image for CVEs
#   make opa-docker    # Run OPA policy on Dockerfile
#   make opa-k8s       # Run OPA policy on K8s manifests
#   make trivy-k8s     # Scan K8s manifests for misconfigs
#   make full-scan     # Run all security scans
#   make clean         # Clean up build artifacts
#
# ─────────────────────────────────────────────────────────────────

.PHONY: help setup test mutation scan-deps docker-build \
        trivy-base trivy-image opa-docker opa-k8s kubesec-k8s \
        full-scan clean

# ── Helpers ──────────────────────────────────────────────────────

help: ## Show this help message
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

setup: ## Set up virtual environment and install dependencies
	python -m venv venv
	venv/bin/pip install --upgrade pip
	venv/bin/pip install -r requirements.txt
	venv/bin/pip install pytest pytest-cov mutmut pip-audit

# ── Testing ──────────────────────────────────────────────────────

test: ## Run unit tests with coverage
	venv/bin/pytest app/tests/ -v --cov=app --cov-report=term-missing --cov-report=html

mutation: ## Run mutation testing
	venv/bin/mutmut run --paths-to-mutate=app --no.cleanup

# ── Dependency Scanning ──────────────────────────────────────────

scan-deps: ## Scan dependencies for known vulnerabilities
	venv/bin/pip-audit -r requirements.txt
	venv/bin/pip-audit

# ── Docker ───────────────────────────────────────────────────────

docker-build: ## Build Docker image locally
	docker build -t devsecops-project:latest .

docker-clean: ## Remove Docker images
	docker rmi devsecops-project:latest 2>/dev/null || true

# ── Trivy Scans ──────────────────────────────────────────────────

trivy-base: ## Scan base image (python:3.11-slim) for CVEs
	trivy image python:3.11-slim --severity HIGH,CRITICAL

trivy-image: docker-build ## Scan final image for CVEs
	trivy image --severity HIGH,CRITICAL devsecops-project:latest

# ── OPA Policy Checks ───────────────────────────────────────────

opa-docker: ## Run OPA policy check on Dockerfile
	@echo "Parsing Dockerfile..."
	@python -c " \
import json; \
steps = []; \
for line in open('Dockerfile'): \
    line = line.strip(); \
    if not line or line.startswith('#'): continue; \
    parts = line.split(None, 1); \
    steps.append({'instruction': parts[0].upper(), 'args': parts[1] if len(parts) > 1 else ''}); \
json.dump({'steps': steps}, open('dockerfile-parsed.json','w'), indent=2)"
	@echo "Running OPA policy check..."
	opa eval -d policy/docker/docker-policy.rego -i dockerfile-parsed.json "data.docker.deny" --format=pretty

opa-k8s: ## Run OPA policy check on Kubernetes manifests
	@echo "Checking deployment.yaml..."
	opa eval -d policy/k8s/k8s-policy.rego -i k8s/deployment.yaml "data.k8s_security.deny" --format=pretty

# ── Trivy K8s Scan ──────────────────────────────────────────────

kubesec-k8s: ## Scan Kubernetes manifests with kubesec
	@echo "Running kubesec scan on k8s/..."
	@kubesec scan ./k8s/

# ── Full Security Scan ──────────────────────────────────────────

full-scan: ## Run all security scans (local equivalent of CI pipeline)
	@echo "=========================================="
	@echo "  DevSecOps Full Local Security Scan"
	@echo "=========================================="
	@echo ""
	@echo ">>> Step 1: Unit Tests"
	@make test
	@echo ""
	@echo ">>> Step 2: Dependency Scan"
	@make scan-deps
	@echo ""
	@echo ">>> Step 3: Docker Image Build"
	@make docker-build
	@echo ""
	@echo ">>> Step 4: Base Image Scan"
	@make trivy-base
	@echo ""
	@echo ">>> Step 5: Final Image Scan"
	@make trivy-image
	@echo ""
	@echo ">>> Step 6: Dockerfile OPA Policy"
	@make opa-docker
	@echo ""
	@echo ">>> Step 7: K8s Manifest OPA Policy"
	@make opa-k8s
	@echo ""
	@echo ">>> Step 8: K8s Manifest kubesec Scan"
	@make kubesec-k8s
	@echo ""
	@echo "=========================================="
	@echo "  Full Scan Complete!"
	@echo "=========================================="

# ── Cleanup ──────────────────────────────────────────────────────

clean: ## Clean up build artifacts and temporary files
	rm -rf venv __pycache__ .pytest_cache htmlcov .coverage dockerfile-parsed.json
	docker rmi devsecops-project:latest 2>/dev/null || true
	@echo "Cleaned up."
