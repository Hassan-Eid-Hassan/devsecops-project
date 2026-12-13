"""
DevSecOps Learning Lab — Sample Application

A simple FastAPI application used to demonstrate DevSecOps practices
including unit testing, dependency scanning, image scanning, and DAST.
"""

from fastapi import FastAPI
from fastapi.responses import JSONResponse

app = FastAPI(title="DevSecOps Lab API", version="1.0.0")


@app.get("/")
async def root():
    """Root endpoint — returns API info."""
    return {
        "name": "DevSecOps Lab API",
        "version": "1.0.0",
        "status": "running",
    }


@app.get("/health")
async def health_check():
    """Health check endpoint used by Kubernetes probes and DAST tools."""
    return JSONResponse(
        status_code=200,
        content={"status": "healthy", "service": "devsecops-project"},
    )


@app.get("/api/users")
async def get_users():
    """Sample data endpoint for DAST scanning."""
    return [
        {"id": 1, "name": "Alice", "role": "admin"},
        {"id": 2, "name": "Bob", "role": "user"},
        {"id": 3, "name": "Charlie", "role": "user"},
    ]
