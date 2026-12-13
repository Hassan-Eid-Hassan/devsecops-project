"""
Unit tests for the DevSecOps Lab API.

These tests verify the application endpoints and are the first
line of defense in the CI/CD pipeline.
"""

import pytest
from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


# ── Root Endpoint Tests ──────────────────────────────────────────

def test_root_returns_200():
    """The root endpoint should return HTTP 200."""
    response = client.get("/")
    assert response.status_code == 200


def test_root_returns_json():
    """The root endpoint should return a JSON response."""
    response = client.get("/")
    data = response.json()
    assert "name" in data
    assert data["name"] == "DevSecOps Lab API"


def test_root_version():
    """The root endpoint should report version 1.0.0."""
    response = client.get("/")
    data = response.json()
    assert data["version"] == "1.0.0"


# ── Health Check Endpoint Tests ──────────────────────────────────

def test_health_returns_200():
    """The health endpoint should return HTTP 200."""
    response = client.get("/health")
    assert response.status_code == 200


def test_health_status_healthy():
    """The health endpoint should report 'healthy' status."""
    response = client.get("/health")
    data = response.json()
    assert data["status"] == "healthy"


# ── Users Endpoint Tests ─────────────────────────────────────────

def test_get_users_returns_list():
    """The users endpoint should return a list of users."""
    response = client.get("/api/users")
    assert response.status_code == 200
    data = response.json()
    assert isinstance(data, list)
    assert len(data) == 3


def test_get_users_has_required_fields():
    """Each user should have id, name, and role fields."""
    response = client.get("/api/users")
    data = response.json()
    for user in data:
        assert "id" in user
        assert "name" in user
        assert "role" in user
