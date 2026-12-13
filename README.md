# DevSecOps Learning Lab

> A hands-on repository designed to teach DevOps engineers how to **build a complete DevSecOps CI/CD pipeline** from scratch. You will learn by doing — every security tool, policy, and scan is provided. Your job is to connect them into a working pipeline.

[![Python](https://img.shields.io/badge/Python-3.10%20%7C%203.11%20%7C%203.12-blue)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-Modern%20API-brightgreen)](https://fastapi.tiangolo.com/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

---

## Table of Contents

- [What is This?](#what-is-this)
- [Your Mission](#your-mission)
- [Architecture Overview](#architecture-overview)
- [Tools You'll Use](#tools-youll-use)
- [Learning Path](#learning-path)
- [Prerequisites](#prerequisites)
- [Project Structure](#project-structure)
- [Local Setup](#local-setup)
- [The 12 Pipeline Stages — Build Your Own](#the-12-pipeline-stages--build-your-own)
  - [Stage 1: Code Quality — SonarQube](#stage-1-code-quality--sonarqube)
  - [Stage 2: Unit Tests — pytest](#stage-2-unit-tests--pytest)
  - [Stage 3: Mutation Testing — mutmut](#stage-3-mutation-testing--mutmut)
  - [Stage 4: Dependency Scanning — pip-audit](#stage-4-dependency-scanning--pip-audit)
  - [Stage 5: Dockerfile Policy — OPA](#stage-5-dockerfile-policy--opa)
  - [Stage 6: Base Image Scan — Trivy](#stage-6-base-image-scan--trivy)
  - [Stage 7: Build & Push](#stage-7-build--push)
  - [Stage 8: Final Image Scan — Trivy](#stage-8-final-image-scan--trivy)
  - [Stage 9: K8s Manifest Scan — kubesec](#stage-9-k8s-manifest-scan--kubesec)
  - [Stage 10: K8s Policy — OPA](#stage-10-k8s-policy--opa)
  - [Stage 11: Deploy](#stage-11-deploy)
  - [Stage 12: DAST — OWASP ZAP](#stage-12-dast--owasp-zap)
- [Your Pipeline Starter Template](#your-pipeline-starter-template)
- [Security Tools Reference](#security-tools-reference)
- [GitHub Secrets Required](#github-secrets-required)
- [Best Practices](#best-practices)
- [Contributing](#contributing)

---

## What is This?

This repository is a **DevSecOps learning lab**. It contains everything you need to build a production-grade security pipeline — a sample application, security tools, policy files, Kubernetes manifests, and a Makefile for local testing.

**What's NOT here:** The pipeline itself. That's your job to build.

By completing this lab, you will learn how to:

- Integrate **12 security tools** into a single CI/CD pipeline
- Write **policy-as-code** with Open Policy Agent (OPA)
- Scan **dependencies**, **Docker images**, and **Kubernetes manifests** for vulnerabilities
- Run both **static** (SAST) and **dynamic** (DAST) security tests
- Use **mutation testing** to verify your tests are effective
- Build a pipeline that **blocks** on critical security issues

---

## Your Mission

Your goal is to create a CI/CD pipeline (using GitHub Actions, GitLab CI, Jenkins, or Azure Pipelines) that runs all 12 stages in the correct order.

### Success Criteria

Your pipeline must:

1. ✅ Run on every push and pull request to `main`
2. ✅ Execute all 12 stages in order
3. ✅ **Block** the pipeline when critical vulnerabilities are found
4. ✅ Generate and upload security reports as artifacts
5. ✅ Deploy to a Kubernetes cluster on successful merge to `main`
6. ✅ Run OWASP ZAP DAST scan against the deployed application

### How to Approach This

1. **Start local** — Use `make full-scan` to run everything locally first
2. **Pick your CI tool** — GitHub Actions is recommended (free, built-in)
3. **Build one stage at a time** — Don't try to write the whole pipeline at once
4. **Test incrementally** — Commit and push after each stage works
5. **Fix failures** — When a stage blocks, learn why and fix the issue

---

## Architecture Overview

```mermaid
graph TB
    subgraph Source["Source Code"]
        APP[app/main.py<br/>FastAPI Application]
        TESTS[app/tests/<br/>Unit Tests]
        POLICY[policy/*.rego<br/>OPA Policies]
        K8S[k8s/*.yaml<br/>K8s Manifests]
        DOCKER[Dockerfile<br/>Multi-stage Build]
    end

    subgraph CI["CI/CD Pipeline<br/>(Your Job to Build)"]
        subgraph Stage1["Stage 1-4: Code & Dependency Security"]
            SONAR[SonarQube<br/>Code Quality + SAST]
            PYTEST[pytest<br/>Unit Tests]
            MUTMUT[mutmut<br/>Mutation Testing]
            PIPAUDIT[pip-audit<br/>Dependency CVE Scan]
        end

        subgraph Stage2["Stage 5-6: Container Security"]
            OPA_DOCKER[OPA<br/>Dockerfile Policy]
            TRIVY_BASE[Trivy<br/>Base Image Scan]
        end

        subgraph Stage3["Stage 7-8: Build & Image Security"]
            DOCKER_BUILD[Docker Build<br/>& Push]
            TRIVY_IMAGE[Trivy<br/>Final Image Scan]
        end

        subgraph Stage4["Stage 9-10: Orchestration Security"]
            KUBESEC[kubesec<br/>K8s Manifest Risk Scan]
            OPA_K8S[OPA<br/>K8s Policy]
        end

        subgraph Stage5["Stage 11-12: Deploy & Runtime Security"]
            KUBECTL[kubectl<br/>Deploy to K8s]
            ZAP[OWASP ZAP<br/>DAST Scan]
        end
    end

    subgraph Runtime["Runtime"]
        K8S_CLUSTER[(Kubernetes<br/>Cluster)]
        APP -->|runs as| K8S_CLUSTER
        ZAP -->|scans| K8S_CLUSTER
    end

    Source --> CI
    CI --> Runtime
```

### Pipeline Flow

```mermaid
flowchart LR
    A[Push to main] --> B[Stage 1: SonarQube]
    B --> C[Stage 2: pytest]
    C --> D[Stage 3: mutmut]
    D --> E[Stage 4: pip-audit]
    E --> F[Stage 5: OPA Dockerfile]
    F --> G[Stage 6: Trivy Base Image]
    G --> H[Stage 7: Build & Push]
    H --> I[Stage 8: Trivy Final Image]
    I --> J[Stage 9: kubesec K8s Scan]
    J --> K[Stage 10: OPA K8s Policy]
    K --> L[Stage 11: Deploy to K8s]
    L --> M[Stage 12: OWASP ZAP DAST]
```

### Security Layers

```mermaid
graph TB
    subgraph ShiftLeft["Shift Left — Catch Issues Early"]
        S1[Source Code<br/>SonarQube]
        S2[Unit Tests<br/>pytest + mutmut]
        S3[Dependencies<br/>pip-audit]
    end

    subgraph Container["Container Security"]
        C1[Dockerfile Policy<br/>OPA]
        C2[Base Image CVEs<br/>Trivy]
        C3[Final Image CVEs<br/>Trivy]
    end

    subgraph Orchestration["Orchestration Security"]
        O1[K8s Risk Scores<br/>kubesec]
        O2[K8s Policies<br/>OPA]
    end

    subgraph Runtime["Runtime Security"]
        R1[DAST<br/>OWASP ZAP]
    end

    S1 --> C1
    S2 --> C2
    S3 --> C3
    C1 --> O1
    C2 --> O2
    C3 --> R1
    O1 --> R1
    O2 --> R1
```

---

## Tools You'll Use

| Tool | Category | What It Scans | Open Source? |
|------|----------|--------------|:------------:|
| [SonarQube](https://www.sonarqube.org/) | SAST/SCA | Source code quality, bugs, vulnerabilities | ✅ |
| [pytest](https://docs.pytest.org/) | Testing | Unit test execution | ✅ |
| [mutmut](https://github.com/boxed/mutmut) | Testing | Test effectiveness via mutation | ✅ |
| [pip-audit](https://pypi.org/project/pip-audit/) | SCA | Python dependency CVEs | ✅ |
| [OPA](https://www.openpolicyagent.org/) | Policy-as-Code | Dockerfile & K8s compliance | ✅ |
| [Trivy](https://trivy.dev/) | Image | Docker images | ✅ |
| [kubesec](https://kubesec.dev/) | Config | K8s manifest risk scores | ✅ |
| [OWASP ZAP](https://www.zaproxy.org/) | DAST | Running application vulnerabilities | ✅ |

---

## Learning Path

| Step | Focus | Time | Difficulty |
|------|-------|------|------------|
| 1 | Run the app locally | 15 min | Beginner |
| 2 | Write and run unit tests | 20 min | Beginner |
| 3 | Add mutation testing | 20 min | Beginner |
| 4 | Run dependency scans | 10 min | Beginner |
| 5 | Build a Docker image | 15 min | Intermediate |
| 6 | Write and test OPA policies | 30 min | Intermediate |
| 7 | Scan images with Trivy | 15 min | Intermediate |
| 8 | Write K8s manifests + OPA | 30 min | Intermediate |
| 9 | Build the pipeline (stages 1-4) | 30 min | Advanced |
| 10 | Add container security stages | 30 min | Advanced |
| 11 | Add K8s and DAST stages | 30 min | Advanced |
| 12 | Optimize and add reporting | Ongoing | Expert |

---

## Prerequisites

### For Local Development

| Tool | Purpose |
|------|---------|
| [Python 3.10+](https://www.python.org/downloads/) | Run the application and tests |
| [Docker](https://docs.docker.com/get-docker/) | Build and scan container images |
| [Trivy](https://github.com/aquasecurity/trivy/releases) | Image and config vulnerability scanner |
| [OPA](https://www.openpolicyagent.org/downloads/) | Open Policy Agent for policy-as-code |
| [kubectl](https://kubernetes.io/docs/tasks/tools/) | Deploy to Kubernetes (for stages 11-12) |
| [Make](https://www.gnu.org/software/make/) | Run pipeline stages locally |

### For CI/CD Pipeline

| Tool | Purpose |
|------|---------|
| [GitHub Account](https://github.com/signup) | Host the repository and run Actions |
| [SonarQube](https://www.sonarqube.org/) | Code quality and security analysis |
| [Kubernetes Cluster](https://kubernetes.io/docs/setup/) | Deploy and test the application |

> **Installation:** Use the automated scripts from [`bash-script`](https://github.com/Hassan-Eid-Hassan/bash-script) to install SonarQube and Kubernetes on your machine:
> - **SonarQube:** `/sonarqube/sonarqube-install-ubuntu.sh` (Ubuntu) or `/sonarqube/sonarqube-install-rhel-centos.sh` (RHEL/CentOS)
> - **Kubernetes:** `/kubernetes/aws-linux/k8s-master-installation-aws-linux.sh` (Amazon Linux) or `/kubernetes/rhel-centos/k8s-master-Installation-rhel-centos.sh` (RHEL/CentOS)

---

## Project Structure

```
devsecops-project/
├── app/
│   ├── __init__.py
│   ├── main.py                    # FastAPI application (3 endpoints)
│   └── tests/
│       ├── __init__.py
│       └── test_main.py           # 8 unit tests
├── k8s/
│   ├── deployment.yaml            # Kubernetes Deployment manifest
│   └── service.yaml               # Kubernetes Service manifest
├── policy/
│   ├── docker/
│   │   └── docker-policy.rego     # OPA policy for Dockerfiles (4 rules)
│   └── k8s/
│       └── k8s-policy.rego        # OPA policy for K8s manifests (6 rules)
├── Dockerfile                     # Multi-stage Docker build
├── Makefile                       # Local pipeline commands
├── requirements.txt               # Python dependencies
└── README.md                      # This file
```

> **Your job:** Create `.github/workflows/` (or equivalent) and write the pipeline YAML.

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

This runs all 12 pipeline stages locally. Use this to practice each stage before writing the pipeline.

---

## The 12 Pipeline Stages — Build Your Own

Each stage below explains **what** to do, **how** to do it, and **why** it matters. Your job is to implement each stage in your CI/CD pipeline file.

### Stage 1: Code Quality — SonarQube

**Tool:** [SonarQube](https://www.sonarqube.org/) / [SonarCloud](https://sonarcloud.io/)

SonarQube analyzes your code for bugs, vulnerabilities, and code smells. It provides a quality gate that can block your pipeline.

#### Install SonarQube

You have two options:

**Option A — Self-hosted (Recommended for learning):**
Use the automated installation script from [`bash-script`](https://github.com/Hassan-Eid-Hassan/bash-script):

```bash
# Clone the installation scripts repo
git clone https://github.com/Hassan-Eid-Hassan/bash-script.git
cd bash-script/sonarqube

# Run the script for your OS (requires sudo)
# Ubuntu:
sudo ./sonarqube-install-ubuntu.sh
# RHEL/CentOS:
sudo ./sonarqube-install-rhel-centos.sh
```

This script installs SonarQube + PostgreSQL and starts the service automatically.

**Option B — SonarCloud (Free for open source):**
Sign up at [sonarcloud.io](https://sonarcloud.io) — no installation needed.

#### What to implement:

```yaml
# TODO: Add SonarQube scan step
- name: Run SonarQube Scan
  uses: SonarSource/sonarqube-scan-action@v3
  env:
    SONAR_TOKEN: ${{ secrets.SONAR_TOKEN }}
    SONAR_HOST_URL: ${{ secrets.SONAR_HOST_URL }}
```

#### Why it matters:
- Catches security vulnerabilities in your source code (SQL injection, XSS, hardcoded secrets)
- Measures code coverage and technical debt
- Provides a quality gate you can configure to block merges

#### Your task:
1. Install SonarQube locally using the script from [`bash-script`](https://github.com/Hassan-Eid-Hassan/bash-script) (see above)
2. Access SonarQube at `http://localhost:9000` (default credentials: admin/admin)
3. Create a project and generate a token
4. Add the token as a GitHub secret (`SONAR_TOKEN`)
5. Add the scan step to your pipeline
6. Configure a quality gate that blocks on new vulnerabilities

---

### Stage 2: Unit Tests — pytest

**Tool:** [pytest](https://docs.pytest.org/)

Unit tests verify that each function and endpoint works correctly. This project already includes 8 tests in `app/tests/test_main.py`.

#### What to implement:

```yaml
# TODO: Add pytest step
- name: Run unit tests with coverage
  run: pytest app/tests/ -v --cov=app --cov-report=xml --cov-report=html
```

#### Why it matters:
- Ensures new code doesn't break existing functionality
- Code coverage reports show which parts of the code are untested
- Foundation for mutation testing (Stage 3)

#### Your task:
1. Run `pytest app/tests/ -v` locally to see the tests pass
2. Add the test step to your pipeline
3. Configure it to run across multiple Python versions (3.10, 3.11, 3.12)
4. Upload coverage reports as pipeline artifacts

---

### Stage 3: Mutation Testing — mutmut

**Tool:** [mutmut](https://github.com/boxed/mutmut)

Mutation testing checks if your tests can actually catch bugs. It makes small changes to your code (mutations) and verifies that your tests fail — proving your tests are effective.

#### How it works:

```mermaid
flowchart LR
    A[Original Code] --> B{Your Tests<br/>Pass?}
    B -->|Yes| C[Mutation Survived!<br/>Tests are weak]
    B -->|No| D[Mutation Killed!<br/>Tests are strong]
    A -->|mutmut changes| E[Mutated Code]
    E --> F{Your Tests<br/>Pass?}
    F -->|Yes| G[Mutation Survived!]
    F -->|No| H[Mutation Killed!]
```

#### What to implement:

```yaml
# TODO: Add mutmut step
- name: Run mutation testing
  run: mutmut run --paths-to-mutate=app --no.cleanup
```

#### Why it matters:
- 100% code coverage does NOT mean your tests are good
- Mutation testing proves your tests can actually detect bugs
- A mutation score below 50% means most bugs will go undetected

#### Your task:
1. Run `mutmut run --paths-to-mutate=app --no.cleanup` locally
2. See how many mutations survive (your tests missed them)
3. Try to write a test that kills a surviving mutation
4. Add mutmut to your pipeline with a minimum score threshold

---

### Stage 4: Dependency Scanning — pip-audit

**Tool:** [pip-audit](https://pypi.org/project/pip-audit/)

Scans your Python dependencies against the Python Packaging Advisory Database to find known vulnerabilities.

#### What to implement:

```yaml
# TODO: Add pip-audit step
- name: Scan for vulnerable dependencies
  run: pip-audit -r requirements.txt --strict
```

#### Why it matters:
- Your dependencies are your attack surface
- A single vulnerable library can compromise your entire application
- Supply chain attacks are on the rise

#### Your task:
1. Run `pip-audit -r requirements.txt` locally
2. See if any dependencies have known CVEs
3. Add pip-audit to your pipeline with `--strict` to block on findings
4. Research how to fix any vulnerabilities found

---

### Stage 5: Dockerfile Policy — OPA

**Tool:** [Open Policy Agent (OPA)](https://www.openpolicyagent.org/)

OPA enforces security policies as code. The file `policy/docker/docker-policy.rego` contains 4 rules:

| Rule | Description |
|------|-------------|
| **Slim base image** | Must use `-slim` or `-alpine` tags |
| **HEALTHCHECK** | Must include a health check instruction |
| **Non-root user** | Must set a `USER` instruction |
| **No ADD** | Must use `COPY` instead of `ADD` |

#### How to test locally:

```bash
# Parse Dockerfile to JSON
python -c "
import json
steps = []
for line in open('Dockerfile'):
    line = line.strip()
    if not line or line.startswith('#'): continue
    parts = line.split(None, 1)
    steps.append({'instruction': parts[0].upper(), 'args': parts[1] if len(parts) > 1 else ''})
json.dump({'steps': steps}, open('dockerfile-parsed.json','w'), indent=2)
"

# Run OPA policy check
opa eval -d policy/docker/docker-policy.rego -i dockerfile-parsed.json "data.docker.deny"
```

#### Why it matters:
- Policy-as-code means security rules are version-controlled and reviewed
- Catches Docker security issues before the image is even built
- Enforces organizational standards consistently

#### Your task:
1. Read `policy/docker/docker-policy.rego` — understand each rule
2. Run the OPA check locally — it should pass (the Dockerfile is compliant)
3. **Challenge:** Modify the Dockerfile to violate a rule, then run OPA again to see it fail
4. Add the OPA check to your pipeline

---

### Stage 6: Base Image Scan — Trivy

**Tool:** [Trivy](https://trivy.dev/)

Trivy scans the **base image** (`python:3.11-slim`) for known vulnerabilities before your code is added.

#### What to implement:

```yaml
# TODO: Add Trivy base image scan
- name: Scan base image for CVEs
  run: trivy image python:3.11-slim --severity HIGH,CRITICAL --exit-code 1
```

#### Why it matters:
- A vulnerable base image infects everything built on top of it
- Some base images have hundreds of known CVEs
- Choosing the right base image is a critical security decision

#### Your task:
1. Run `trivy image python:3.11-slim --severity HIGH,CRITICAL` locally
2. Compare with `trivy image python:3.11-alpine` — which has fewer CVEs?
3. Add the scan to your pipeline with `--exit-code 1` to block on findings
4. Research which base images are considered "secure"

---

### Stage 7: Build & Push

**Tool:** Docker BuildKit + Container Registry

Builds the Docker image using the multi-stage `Dockerfile` and pushes it to a registry.

#### What to implement:

```yaml
# TODO: Add Docker build and push
- name: Build and push Docker image
  uses: docker/build-push-action@v6
  with:
    context: .
    file: ./Dockerfile
    push: true
    tags: ghcr.io/${{ github.repository }}:latest
```

#### Why it matters:
- Multi-stage builds produce smaller, more secure images
- Immutable artifacts — the same image moves through all environments
- Pushing to a registry enables consistent deployment

#### Your task:
1. Run `docker build -t devsecops-project:latest .` locally
2. Run `docker run -p 8000:8000 devsecops-project:latest` and test the endpoints
3. Add the build step to your pipeline
4. Configure it to push to GitHub Container Registry (GHCR) or Docker Hub

---

### Stage 8: Final Image Scan — Trivy

**Tool:** [Trivy](https://trivy.dev/)

Scans the **final built image** for vulnerabilities in both the base image and your application dependencies.

#### What to implement:

```yaml
# TODO: Add Trivy final image scan
- name: Scan final image for CVEs
  run: trivy image ghcr.io/org/repo:latest --severity HIGH,CRITICAL --exit-code 1
```

#### Why it matters:
- The final image may contain vulnerabilities not present in the base image alone
- Your application dependencies may introduce new CVEs
- This is the last chance to catch image issues before deployment

#### Your task:
1. After building the image, run `trivy image devsecops-project:latest` locally
2. Compare the output with the base image scan (Stage 6) — what new CVEs appeared?
3. Add the scan to your pipeline after the build step
4. Configure it to output results in SARIF format for GitHub Security tab

---

### Stage 9: K8s Manifest Scan — kubesec

**Tool:** [kubesec](https://kubesec.dev/)

kubesec scans Kubernetes manifests and assigns a risk score to each resource. Higher scores indicate fewer security risks. Unlike policy tools that enforce binary pass/fail, kubesec provides a **risk score** that helps you understand how secure your configuration is.

#### What to implement:

```yaml
# TODO: Add kubesec K8s manifest scan
- name: Scan K8s manifests with kubesec
  run: kubesec scan ./k8s/
```

#### Why it matters:
- kubesec uses a scoring system to rate the security of your K8s manifests
- It identifies risky configurations like running as root, missing resource limits, etc.
- The risk score gives you a clear metric to track improvements over time
- Complements OPA: kubesec scores, OPA enforces — together they're powerful

#### Your task:
1. Install kubesec: `curl -sS https://kubesec.run/install.sh | bash`
2. Run `kubesec scan ./k8s/deployment.yaml` locally
3. Review the risk score — it should be high (the deployment is hardened)
4. **Challenge:** Create a bad manifest (e.g., `privileged: true`) and scan it — see how the score drops
5. Add the scan to your pipeline

---

### Stage 10: K8s Policy — OPA

**Tool:** [Open Policy Agent (OPA)](https://www.openpolicyagent.org/)

Enforces Kubernetes security policies using Rego. The file `policy/k8s/k8s-policy.rego` contains 6 rules:

| Rule | Description |
|------|-------------|
| **Resource limits** | Containers must define CPU/memory limits |
| **Readiness probe** | Containers must have readiness checks |
| **Liveness probe** | Containers must have liveness checks |
| **Non-root** | Containers must not run as root |
| **Drop capabilities** | Containers must drop ALL capabilities |
| **No privilege escalation** | Must set `allowPrivilegeEscalation: false` |

#### How to test locally:

```bash
opa eval -d policy/k8s/k8s-policy.rego -i k8s/deployment.yaml "data.k8s_security.deny"
```

#### Why it matters:
- OPA policies are version-controlled and reviewed like application code
- Enforces organizational security standards across all teams
- Can be integrated into admission controllers for runtime enforcement

#### Your task:
1. Read `policy/k8s/k8s-policy.rego` — understand each rule
2. Run the OPA check locally against `k8s/deployment.yaml` — it should pass
3. **Challenge:** Remove the resource limits from the deployment and run OPA again
4. Add the OPA check to your pipeline

---

### Stage 11: Deploy

**Tool:** kubectl

Deploys the application to a Kubernetes cluster using the manifests in `k8s/`.

#### Install Kubernetes

Use the automated installation scripts from [`bash-script`](https://github.com/Hassan-Eid-Hassan/bash-script):

```bash
# Clone the installation scripts repo
git clone https://github.com/Hassan-Eid-Hassan/bash-script.git
cd bash-script/kubernetes

# For Amazon Linux:
# Master node:
sudo ./aws-linux/k8s-master-installation-aws-linux.sh
# Worker node:
sudo ./aws-linux/k8s-worker-installation-aws-linux.sh

# For RHEL/CentOS:
# Master node:
sudo ./rhel-centos/k8s-master-Installation-rhel-centos.sh
# Worker node:
sudo ./rhel-centos/k8s-worker-Installation-rhel-centos.sh
```

These scripts install Kubernetes (v1.35), configure Calico networking, and set up the cluster automatically.

#### What to implement:

```yaml
# TODO: Add Kubernetes deploy step
- name: Deploy to Kubernetes
  run: |
    kubectl apply -f k8s/deployment.yaml
    kubectl apply -f k8s/service.yaml
    kubectl rollout status deployment/devsecops-project --timeout=120s
```

#### Why it matters:
- Automated deployment ensures consistency across environments
- Rolling updates provide zero-downtime deployments
- Rollback capability is essential for production safety

#### Your task:
1. Install Kubernetes using the script from [`bash-script`](https://github.com/Hassan-Eid-Hassan/bash-script) (see above)
2. Verify the cluster: `kubectl get nodes`
3. Run `kubectl apply -f k8s/` manually
4. Add the deploy step to your pipeline (only on `main` branch)
5. Add a `kubectl get pods` verification step

---

### Stage 12: DAST — OWASP ZAP

**Tool:** [OWASP ZAP](https://www.zaproxy.org/)

DAST (Dynamic Application Security Testing) scans the **running application** for vulnerabilities like SQL injection, XSS, and insecure authentication.

#### What to implement:

```yaml
# TODO: Add OWASP ZAP DAST scan
- name: Run OWASP ZAP Baseline Scan
  uses: zaproxy/action-baseline@v0.11.0
  with:
    target: 'http://devsecops-project:80'
```

#### Why it matters:
- SAST tools analyze code; DAST tools analyze the running application
- DAST catches runtime vulnerabilities that static analysis misses
- OWASP ZAP is the world's most popular DAST tool

#### Your task:
1. Deploy the application to a local cluster (Minikube/Kind)
2. Run `zap-baseline.py -t http://your-app:80` locally
3. Review the ZAP report — what vulnerabilities did it find?
4. Add the ZAP scan to your pipeline (runs after deployment)

---

## Your Pipeline Starter Template

Here's a skeleton to get you started. Fill in each `TODO` with the implementation from the stages above.

```yaml
name: DevSecOps Pipeline

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  # ── Stage 1: Code Quality ──────────────────────────────────
  code-quality:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      # TODO: Add SonarQube scan

  # ── Stage 2: Unit Tests ────────────────────────────────────
  unit-tests:
    runs-on: ubuntu-latest
    strategy:
      matrix:
        python-version: ['3.10', '3.11', '3.12']
    steps:
      - uses: actions/checkout@v4
      # TODO: Add pytest step

  # ── Stage 3: Mutation Testing ──────────────────────────────
  mutation-testing:
    runs-on: ubuntu-latest
    needs: [unit-tests]
    steps:
      - uses: actions/checkout@v4
      # TODO: Add mutmut step

  # ── Stage 4: Dependency Scan ───────────────────────────────
  dependency-scan:
    runs-on: ubuntu-latest
    needs: [unit-tests]
    steps:
      - uses: actions/checkout@v4
      # TODO: Add pip-audit step

  # ── Stage 5-6: Container Security ──────────────────────────
  container-security:
    runs-on: ubuntu-latest
    needs: [dependency-scan]
    steps:
      - uses: actions/checkout@v4
      # TODO: Add OPA Dockerfile check
      # TODO: Add Trivy base image scan

  # ── Stage 7-8: Build & Image Scan ──────────────────────────
  build-and-scan:
    runs-on: ubuntu-latest
    needs: [container-security]
    steps:
      - uses: actions/checkout@v4
      # TODO: Add Docker build & push
      # TODO: Add Trivy final image scan

  # ── Stage 9-10: K8s Security ───────────────────────────────
  k8s-security:
    runs-on: ubuntu-latest
    needs: [build-and-scan]
    steps:
      - uses: actions/checkout@v4
      # TODO: Add kubesec K8s manifest scan
      # TODO: Add OPA K8s policy check

  # ── Stage 11-12: Deploy & DAST ─────────────────────────────
  deploy-and-dast:
    runs-on: ubuntu-latest
    needs: [k8s-security]
    if: github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v4
      # TODO: Add kubectl deploy
      # TODO: Add OWASP ZAP DAST scan
```

---

## Security Tools Reference

| Tool | Category | What It Scans | Open Source? |
|------|----------|--------------|:------------:|
| [SonarQube](https://www.sonarqube.org/) | SAST/SCA | Source code quality & security | ✅ |
| [pytest](https://docs.pytest.org/) | Testing | Unit test execution | ✅ |
| [mutmut](https://github.com/boxed/mutmut) | Testing | Test effectiveness | ✅ |
| [pip-audit](https://pypi.org/project/pip-audit/) | SCA | Python dependencies | ✅ |
| [OPA](https://www.openpolicyagent.org/) | Policy-as-Code | Dockerfile & K8s policies | ✅ |
| [Trivy](https://trivy.dev/) | Image | Docker images | ✅ |
| [kubesec](https://kubesec.dev/) | Config | K8s manifest risk scores | ✅ |
| [OWASP ZAP](https://www.zaproxy.org/) | DAST | Running application | ✅ |

---

## GitHub Secrets Required

To run the full pipeline, configure these secrets in your repository:

| Secret | Purpose | How to Get |
|--------|---------|-----------|
| `SONAR_TOKEN` | Authenticate with SonarCloud | [sonarcloud.io/account/security](https://sonarcloud.io/account/security) |
| `SONAR_HOST_URL` | SonarCloud URL | `https://sonarcloud.io` |
| `KUBE_CONFIG` | Kubernetes cluster access | Base64-encoded kubeconfig |

---

## Best Practices

### Security Shift Left
> Catch security issues as early as possible. The cost to fix a vulnerability increases exponentially the later it's found.

```mermaid
gantt
    title Cost to Fix Security Issues by Stage
    dateFormat  YYYY
    axisFormat  %Y

    section Development
    Fix in Code          :2024, 1
    Fix in Build         :2024, 5

    section Testing
    Fix in Staging       :2024, 25

    section Production
    Fix in Production    :2024, 100

    section Post-Breach
    Fix After Breach     :2024, 500
```

### Defense in Depth
> No single tool catches everything. Layer multiple security checks.

```mermaid
graph LR
    A[Code Layer<br/>SonarQube + mutmut] --> B[Dependency Layer<br/>pip-audit]
    B --> C[Container Layer<br/>OPA + Trivy]
    C --> D[Orchestration Layer<br/>Trivy + OPA]
    D --> E[Runtime Layer<br/>OWASP ZAP]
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
- Include additional security scanners (Semgrep, Checkov, Grype, etc.)
- Add integration tests for the K8s deployment
- Create a Helm chart for the application
- Add a GitLab CI or Jenkins pipeline variant

---

## License

This project is open source and available for learning purposes.

---

*Happy DevSecOps! 🛡️🚀*
