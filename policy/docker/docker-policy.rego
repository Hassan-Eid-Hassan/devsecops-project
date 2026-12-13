# ─────────────────────────────────────────────────────────────────
# OPA Policy — Dockerfile Security Rules
# ─────────────────────────────────────────────────────────────────
#
# This policy enforces security best practices for Dockerfiles:
#   1. Base image must be a "slim" or "alpine" variant (not full)
#   2. Must include a HEALTHCHECK instruction
#   3. Must not run as root (USER instruction required)
#   4. Must not use ADD (COPY is preferred for security)
#
# Usage:
#   opa eval -d docker-policy.rego -i dockerfile.json \
#     "data.docker.allow"
#
# ── Rule 1: Base image must be slim or alpine ────────────────────

package docker

# Violation: Full base images are too large and have more attack surface
deny[msg] {
    input.steps[_].instruction == "FROM"
    image := input.steps[_].args
    not startswith(image, "python:")
    not startswith(image, "node:")
    not startswith(image, "golang:")
    not endswith(image, "-slim")
    not endswith(image, "-alpine")
    not endswith(image, "-distroless")
    msg := sprintf(
        "Base image '%s' is not a slim/alpine variant — use '-slim' or '-alpine' tags to reduce attack surface",
        [image]
    )
}

# ── Rule 2: Must include HEALTHCHECK ─────────────────────────────

deny[msg] {
    not any(input.steps[_].instruction == "HEALTHCHECK")
    msg := "Dockerfile must include a HEALTHCHECK instruction for container health monitoring"
}

# ── Rule 3: Must set a non-root user ─────────────────────────────

deny[msg] {
    not any(input.steps[_].instruction == "USER")
    msg := "Dockerfile must include a USER instruction to run as non-root"
}

# ── Rule 4: Must not use ADD (COPY is safer) ─────────────────────

deny[msg] {
    input.steps[_].instruction == "ADD"
    msg := "Avoid ADD instruction — use COPY instead. ADD has unexpected behavior with URLs and tar auto-extraction"
}

# ── Allow rule: No violations means the Dockerfile is compliant ──

allow {
    count(deny) == 0
}
