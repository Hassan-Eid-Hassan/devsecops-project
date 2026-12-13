# ─────────────────────────────────────────────────────────────────
# OPA Policy — Kubernetes Security Rules
# ─────────────────────────────────────────────────────────────────
#
# This policy enforces security best practices for Kubernetes
# Deployment manifests:
#
#   1. Containers must define resource requests and limits
#   2. Containers must have a readiness probe
#   3. Containers must have a liveness probe
#   4. Containers must not run as root
#   5. Containers must drop all capabilities
#   6. Containers must not allow privilege escalation
#
# Usage:
#   opa eval -d k8s-policy.rego -i deployment.yaml \
#     "data.k8s_security.deny"
#
# ── Helper: Get all containers from a Deployment ──────────────────

package k8s_security

import rego.v1

# Get all containers (including init containers) from a Deployment
containers[spec] = container {
    input.kind == "Deployment"
    container := spec.template.spec.containers[_]
}

containers[spec] = container {
    input.kind == "Deployment"
    container := spec.template.spec.initContainers[_]
}

# ── Rule 1: Must define resource requests and limits ─────────────

deny[msg] {
    spec := input.spec
    containers[spec] = container
    not container.resources.requests
    msg := sprintf(
        "Container '%s' must define resource requests (cpu, memory)",
        [container.name]
    )
}

deny[msg] {
    spec := input.spec
    containers[spec] = container
    not container.resources.limits
    msg := sprintf(
        "Container '%s' must define resource limits (cpu, memory)",
        [container.name]
    )
}

# ── Rule 2: Must have readiness probe ────────────────────────────

deny[msg] {
    spec := input.spec
    containers[spec] = container
    not container.readinessProbe
    msg := sprintf(
        "Container '%s' must define a readinessProbe",
        [container.name]
    )
}

# ── Rule 3: Must have liveness probe ─────────────────────────────

deny[msg] {
    spec := input.spec
    containers[spec] = container
    not container.livenessProbe
    msg := sprintf(
        "Container '%s' must define a livenessProbe",
        [container.name]
    )
}

# ── Rule 4: Must not run as root ─────────────────────────────────

deny[msg] {
    spec := input.spec
    containers[spec] = container
    not container.securityContext.runAsNonRoot
    msg := sprintf(
        "Container '%s' must set securityContext.runAsNonRoot: true",
        [container.name]
    )
}

# ── Rule 5: Must drop ALL capabilities ───────────────────────────

deny[msg] {
    spec := input.spec
    containers[spec] = container
    not any(container.securityContext.capabilities.drop[_] == "ALL")
    msg := sprintf(
        "Container '%s' must drop ALL capabilities in securityContext",
        [container.name]
    )
}

# ── Rule 6: Must not allow privilege escalation ──────────────────

deny[msg] {
    spec := input.spec
    containers[spec] = container
    container.securityContext.allowPrivilegeEscalation == true
    msg := sprintf(
        "Container '%s' must set allowPrivilegeEscalation: false",
        [container.name]
    )
}

# ── Compliance check ─────────────────────────────────────────────

compliant {
    count(deny) == 0
}
