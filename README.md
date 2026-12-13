# DevSecOps Learning Lab

> A hands-on repository for DevOps engineers to learn, practice, and master **DevSecOps** — building security into every stage of the CI/CD pipeline.

[![Python](https://img.shields.io/badge/Python-3.10%20%7C%203.11%20%7C%203.12-blue)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-Modern%20API-brightgreen)](https://fastapi.tiangolo.com/)
[![GitHub Actions](https://img.shields.io/badge/GitHub%20Actions-DevSecOps-2496ED?logo=github-actions)](https://github.com/features/actions)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## Table of Contents

- [What is This?](#what-is-this)
- [The 12-Stage DevSecOps Pipeline](#the-12-stage-devsecops-pipeline)
- [Learning Path](#learning-path)
- [Prerequisites](#prerequisites)
- [Project Structure](#project-structure)
- [Local Setup](#local-setup)
- [Pipeline Deep Dive](#pipeline-deep-dive)
  - [Stage 1: Code Quality — SonarQube](#stage-1-code-quality--sonarqube)
  - [Stage 2: Unit Tests — pytest](#stage-2-unit-tests--pytest)
  - [Stage 3: Mutation Testing — mutmut](#stage-3-mutation-testing--mutmut)
  - [Stage 4: Dependency Scanning — pip-audit](#stage-4-dependency-scanning--pip-audit)
  - [Stage 5: Dockerfile Policy — OPA](#stage-5-dockerfile-policy--opa)
  - [Stage 6: Base Image Scan — Trivy](#stage-6-base-image-scan--trivy)
  - [Stage 7: Build & Push](#stage-7-build--push)
  - [Stage 8: Final Image Scan — Trivy](#stage-8-final-image-scan--trivy)
  - [Stage 9: K8s Manifest Scan — Trivy](#stage-9-k8s-manifest-scan--trivy)
  - [Stage 10: K8s Policy — OPA](#stage-10-k8s-policy--opa)
  - [Stage 11: Deploy](#stage-11-deploy)
  - [Stage 12: DAST — OWASP ZAP](#stage-12-dast--owasp-zap)
- [Security Tools Reference](#security-tools-reference)
- [GitHub Secrets Required](#github-secrets-required)
- [Best Practices](#best-practices)
- [Contributing](#contributing)

---

## What is This?

This repository is a **DevSecOps learning lab** that demonstrates a complete, production-grade security pipeline. It shows how to integrate security checks at **every stage** of the CI/CD lifecycle — from code quality to dynamic application testing.

By the end of this lab, you will understand:

- How to shift security **left** (catch issues early in development)
- How to scan **dependencies**, **Docker images**, and **Kubernetes manifests**
- How to enforce **policy-as-code** with Open Policy Agent (OPA)
- How to run **static** (SAST) and **dynamic** (DAST) security tests
- How to build a pipeline that **blocks** on critical security issues
- How to use **mutation testing** to verify test effectiveness

---

## The 12-Stage DevSecOps Pipeline

```
Code Push → SonarQube → pytest → mutmut → pip-audit → OPA(Dockerfile)
                                                    ↓
                                              Trivy(Base Image)
                                                    ↓
                                              Build & Push Image
                                                    ↓
                                              Trivy(Final Image)
                                                    ↓
                                              Trivy(K8s Manifests)
                                                    ↓
                                              OPA(K8s Policies)
                                                    ↓
                                              Deploy to K8s
                                                    ↓
                                              OWASP ZAP (DAST)
```

| Stage | Tool | Type | What It Does |
|-------|------|------|-------------|
| 1 | SonarQube | SCA/SAST | Code quality, code smells, security hotspots |
| 2 | pytest | Testing | Unit test execution with coverage |
| 3 | mutmut | Testing | Mutation testing — verifies test effectiveness |
| 4 | pip-audit | SCA | Scans Python dependencies for known CVEs |
| 5 | OPA (Dockerfile) | Policy-as-Code | Enforces Dockerfile security best practices |
| 6 | Trivy (Base) | Image Scan | Scans the base image (python:3.11-slim) for CVEs |
| 7 | Docker Build | Build | Builds and pushes the application image |
| 8 | Trivy (Final) | Image Scan | Scans the final application image for CVEs |
| 9 | Trivy (Config) | Config Scan | Scans Kubernetes manifests for misconfigurations |
| 10 | OPA (K8s) | Policy-as-Code | Enforces Kubernetes security policies |
| 11 | kubectl | Deploy | Deploys the application to Kubernetes |
| 12 | OWASP ZAP | DAST | Dynamically scans the running application for vulnerabilities |

---

## Learning Path

| Step | Focus | Time | Difficulty |
|------|-------|------|------------|
| 1 | Run the app locally | 15 min | Beginner |
| 2 | Write and run unit tests | 20 min | Beginner |
| 3 | Add mutation testing | 20 min | Beginner |
| 4 | Run dependency scans | 10 min | Beginner |
| 5 | Build a Docker image | 15 min | Intermediate |
| 6 | Write OPA policies | 30 min | Intermediate |
| 7 | Scan images with Trivy | 15 min | Intermediate |
| 8 | Write K8s manifests + OPA | 30 min | Intermediate |
| 9 | Run full pipeline in CI | 20 min | Advanced |
| 10 | Add OWASP ZAP DAST | 30 min | Advanced |

---

## Prerequisites

### For Local Development

| Tool | Purpose |
|------|---------|
| [Python 3.10+](https://www.python.org/downloads/) | Run the application and tests |
| [Docker](https://docs.docker.com/get-docker/) | Build and scan container images |
| [Trivy](https://github.com/aquasecurity/trivy/releases) | Image and config vulnerability scanner |
| [OPA](https://www.openpolicyagent.org/downloads/) | Open Policy Agent for policy-as-code |
| [Make](https://www.gnu.org/software/make/) | Run pipeline stages locally (optional) |

### For CI/CD Pipeline

| Tool | Purpose |
|------|---------|
| [GitHub Account](https://github.com/signup) | Host the repository and run Actions |
| [SonarCloud](https://sonarcloud.io/) (free for open source) | Code quality and security analysis |
| [Kubernetes Cluster](https://kubernetes.io/docs/setup/) | Deploy and test the application |

---

## Project Structure

```
devsecops-project/
├── .github/
│   └── workflows/
│       └── devsecops.yml          # Full 12-stage CI/CD pipeline
├── app/
│   ├── __init__.py
│   ├── main.py                    # FastAPI application
│   └── tests/
│       ├── __init__.py
│       └── test_main.py           # Unit tests
├── k8s/
│   ├── deployment.yaml            # Kubernetes Deployment manifest
│   └── service.yaml               # Kubernetes Service manifest
├── policy/
│   ├── docker/
│   │   └── docker-policy.rego     # OPA policy for Dockerfiles
│   └── k8s/
│       └── k8s-policy.rego        # OPA policy for K8s manifests
├── Dockerfile                     # Multi-stage Docker build
├── Makefile                       # Local pipeline commands
├── requirements.txt               # Python dependencies
└── README.md                      # This file
```

---

## Local Setup

### 1. Clone the repository

```bash
git clone https://github.com/Hassan-Eid-Hassan/devsecops-project.git
cd devsecops-project
```

### 2. Set up the environment

```bash
make setup
```

This creates a virtual environment and installs all dependencies including testing and scanning tools.

### 3. Run the application

```bash
make setup
venv/bin/uvicorn app.main:app --reload
```

The API is available at `http://localhost:8000`.

### 4. Run the full security scan locally

```bash
make full-scan
```

This runs all 12 pipeline stages locally, giving you the same experience as the CI pipeline.

---

## Pipeline Deep Dive

### Stage 1: Code Quality — SonarQube

**Tool:** [SonarQube](https://www.sonarqube.org/) / [SonarCloud](https://sonarcloud.io/)

SonarQube analyzes your code for:
- **Bugs** — Logic errors that could cause failures
- **Vulnerabilities** — Security weaknesses (SQL injection, XSS, etc.)
- **Code Smells** — Maintainability issues
- **Security Hotspots** — Code that needs manual review

**How it works in the pipeline:**

```yaml
- uses: SonarSource/sonarqube-scan-action@v3
  env:
    SONAR_TOKEN: ${{ secrets.SONAR_TOKEN }}
    SONAR_HOST_URL: ${{ secrets.SONAR_HOST_URL }}
```

**What to learn:**
- How to configure quality gates
- Understanding technical debt and code coverage metrics
- Fixing common security vulnerabilities identified by SonarQube

---

### Stage 2: Unit Tests — pytest

**Tool:** [pytest](https://docs.pytest.org/)

Unit tests verify that each function and endpoint works correctly. This pipeline runs tests across **three Python versions** (3.10, 3.11, 3.12) to ensure compatibility.

**Example test:**

```python
def test_health_returns_200():
    response = client.get("/health")
    assert response.status_code == 200
```

**What to learn:**
- Writing effective unit tests with pytest
- Test fixtures and parametrization
- Coverage reporting and thresholds

---

### Stage 3: Mutation Testing — mutmut

**Tool:** [mutmut](https://github.com/boxed/mutmut)

Mutation testing is a **meta-testing** technique. It:
1. Makes small changes (mutations) to your production code
2. Runs your tests against the mutated code
3. If tests **fail** — the mutation was "killed" (good!)
4. If tests **pass** — the mutation "survived" (bad! your tests missed it)

**Example:** If your code has `if x > 0`, a mutation changes it to `if x >= 0`. If your tests don't catch this change, they're not thorough enough.

**What to learn:**
- Why 100% code coverage ≠ good tests
- How to write tests that actually catch bugs
- Using mutation score as a quality metric

---

### Stage 4: Dependency Scanning — pip-audit

**Tool:** [pip-audit](https://pypi.org/project/pip-audit/)

Scans your Python dependencies against the [Python Packaging Advisory Database (PYAD)](https://pypi.org/simple/pip-audit/) to find known vulnerabilities.

```bash
pip-audit -r requirements.txt --strict
```

**What to learn:**
- Supply chain security — your dependencies are your attack surface
- Understanding CVEs (Common Vulnerabilities and Exposures)
- Dependency pinning and update strategies

---

### Stage 5: Dockerfile Policy — OPA

**Tool:** [Open Policy Agent (OPA)](https://www.openpolicyagent.org/)

OPA enforces policies as code. This policy checks that your Dockerfile follows security best practices:

| Rule | Description |
|------|-------------|
| **Slim base image** | Must use `-slim` or `-alpine` tags |
| **HEALTHCHECK** | Must include a health check instruction |
| **Non-root user** | Must set a `USER` instruction |
| **No ADD** | Must use `COPY` instead of `ADD` |

**The policy file (`policy/docker/docker-policy.rego`):**

```rego
deny[msg] {
    not any(input.steps[_].instruction == "HEALTHCHECK")
    msg := "Dockerfile must include a HEALTHCHECK instruction"
}
```

**What to learn:**
- Rego — the OPA policy language
- Policy-as-code — treating security rules like application code
- Shifting security left — catching Docker issues before build

---

### Stage 6: Base Image Scan — Trivy

**Tool:** [Trivy](https://trivy.dev/)

Trivy scans the **base image** (`python:3.11-slim`) for known vulnerabilities **before** your code is even added. This teaches you to choose secure base images.

```bash
trivy image python:3.11-slim --severity HIGH,CRITICAL
```

**What to learn:**
- Why base images matter for security
- Comparing base images (slim vs alpine vs distroless)
- Understanding CVE databases and vulnerability scoring (CVSS)

---

### Stage 7: Build & Push

**Tool:** Docker BuildKit + GitHub Container Registry (GHCR)

Builds the Docker image and pushes it to the registry. Uses multi-stage builds for smaller, more secure images.

**What to learn:**
- Multi-stage Docker builds
- Docker layer caching for faster builds
- Image tagging strategies (semantic versioning, SHA, latest)

---

### Stage 8: Final Image Scan — Trivy

**Tool:** [Trivy](https://trivy.dev/)

Scans the **final built image** for vulnerabilities in both your application code and its dependencies.

```bash
trivy image ghcr.io/org/repo:latest --severity HIGH,CRITICAL
```

**What to learn:**
- The difference between base image scan and final image scan
- Understanding Trivy output (package name, version, CVE, severity)
- Setting severity thresholds to block the pipeline

---

### Stage 9: K8s Manifest Scan — Trivy

**Tool:** [Trivy](https://trivy.dev/) (Config Scan mode)

Scans Kubernetes manifests for misconfigurations:
- Running containers as root
- Missing resource limits
- Privileged containers
- Host network access

```bash
trivy config ./k8s/ --severity HIGH,CRITICAL
```

**What to learn:**
- Common Kubernetes security misconfigurations
- The principle of least privilege in K8s
- Using `kubectl --dry-run` to validate manifests

---

### Stage 10: K8s Policy — OPA

**Tool:** [Open Policy Agent (OPA)](https://www.openpolicyagent.org/)

Enforces Kubernetes security policies using Rego:

| Rule | Description |
|------|-------------|
| **Resource limits** | Containers must define CPU/memory limits |
| **Readiness probe** | Containers must have readiness checks |
| **Liveness probe** | Containers must have liveness checks |
| **Non-root** | Containers must not run as root |
| **Drop capabilities** | Containers must drop ALL capabilities |
| **No privilege escalation** | Must set `allowPrivilegeEscalation: false` |

**What to learn:**
- Writing Rego policies for Kubernetes
- Comparing Trivy config scan vs OPA policy enforcement
- Building custom compliance checks

---

### Stage 11: Deploy

**Tool:** kubectl

Deploys the application to a Kubernetes cluster using the manifests in `k8s/`.

**What to learn:**
- Kubernetes Deployment and Service resources
- Rolling updates and rollback strategies
- Environment-based deployments (staging → production)

---

### Stage 12: DAST — OWASP ZAP

**Tool:** [OWASP ZAP](https://www.zaproxy.org/)

DAST (Dynamic Application Security Testing) scans the **running application** for vulnerabilities like:
- SQL Injection
- Cross-Site Scripting (XSS)
- Insecure authentication
- Security misconfigurations

```bash
zap-baseline.py -t http://your-app:80
```

**What to learn:**
- The difference between SAST (static) and DAST (dynamic) testing
- How ZAP's baseline scan works
- Interpreting DAST reports and fixing identified issues

---

## Security Tools Reference

| Tool | Category | What It Scans | Open Source? |
|------|----------|--------------|:------------:|
| [SonarQube](https://www.sonarqube.org/) | SAST/SCA | Source code quality & security | ✅ |
| [pytest](https://docs.pytest.org/) | Testing | Unit test execution | ✅ |
| [mutmut](https://github.com/boxed/mutmut) | Testing | Test effectiveness | ✅ |
| [pip-audit](https://pypi.org/project/pip-audit/) | SCA | Python dependencies | ✅ |
| [OPA](https://www.openpolicyagent.org/) | Policy-as-Code | Dockerfile & K8s policies | ✅ |
| [Trivy](https://trivy.dev/) | Image/Config | Docker images & K8s manifests | ✅ |
| [OWASP ZAP](https://www.zaproxy.org/) | DAST | Running application | ✅ |

---

## GitHub Secrets Required

To run the full pipeline, configure these secrets in your repository:

| Secret | Purpose | How to Get |
|--------|---------|-----------|
| `SONAR_TOKEN` | Authenticate with SonarCloud | [sonarcloud.io](https://sonarcloud.io/account/security/) |
| `SONAR_HOST_URL` | SonarCloud URL | `https://sonarcloud.io` |
| `KUBE_CONFIG` | Kubernetes cluster access | Base64-encoded kubeconfig |

---

## Best Practices

### Security Shift Left
> Catch security issues as early as possible. The cost to fix a vulnerability increases exponentially the later it's found.

```
Development → CI → Staging → Production
     ↑              ↑          ↑           ↑
   OPA           Trivy      ZAP         Monitoring
```

### Defense in Depth
> No single tool catches everything. Layer multiple security checks.

```
Code Layer:     SonarQube + mutmut
Dependency:     pip-audit
Container:      OPA (Dockerfile) + Trivy (image)
Orchestration:  Trivy (config) + OPA (K8s)
Runtime:        OWASP ZAP (DAST)
```

### Fail Fast, Fail Hard
> Security checks should **block** the pipeline on critical issues, not just warn.

```yaml
# Good: Block on critical vulnerabilities
- run: trivy image --severity CRITICAL --exit-code 1 my-image

# Bad: Just report, never fail
- run: trivy image my-image || true
```

---

## Contributing

Contributions are welcome! Ideas for contributions:

- Add more OPA policies for different tools
- Include additional security scanners (Semgrep, Checkov, etc.)
- Add integration tests for the K8s deployment
- Create a Helm chart for the application
- Add a GitLab CI or Jenkins pipeline variant

---

## License

This project is open source and available for learning purposes.

---

*Happy DevSecOps! 🛡️🚀*
