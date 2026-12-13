# ─────────────────────────────────────────────────────────────────
# DevSecOps Learning Lab — Dockerfile
# ─────────────────────────────────────────────────────────────────
#
# This Dockerfile is intentionally structured for learning.
# It includes a HEALTHCHECK (required by OPA policy) and runs
# as a non-root user (best practice + OPA policy requirement).
#
# ── Stage 1: Build ──────────────────────────────────────────────
#
# Purpose: Install Python dependencies into an isolated layer.
# This layer is cached by Docker unless requirements.txt changes.
#
FROM python:3.11-slim AS builder

WORKDIR /build

# Copy only requirements first to leverage Docker layer caching
COPY requirements.txt .

# Install dependencies into a virtual environment
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# ── Stage 2: Production ─────────────────────────────────────────
#
# Purpose: Create a minimal runtime image with only what's needed.
# Uses a non-root user for security.
#
FROM python:3.11-slim AS production

# Add labels for image metadata
LABEL org.opencontainers.image.title="DevSecOps Lab API" \
      org.opencontainers.image.description="A sample API for DevSecOps learning" \
      org.opencontainers.image.source="https://github.com/Hassan-Eid-Hassan/devsecops-project" \
      org.opencontainers.image.version="1.0.0"

# Create a non-root user — required by OPA policy
RUN groupadd -r appuser && useradd -r -g appuser -d /home/appuser -s /sbin/nologin appuser

WORKDIR /app

# Copy the virtual environment from the builder stage
COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Copy application source
COPY app/ ./app/

# Change ownership to non-root user
RUN chown -R appuser:appuser /app

# Switch to non-root user
USER appuser

# Expose the application port
EXPOSE 8000

# Health check — required by OPA policy and Kubernetes
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/health')" || exit 1

# Start the application with uvicorn
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
