"""
REST API for TURN server management.

Endpoints for user/credential management and status queries.
"""

from fastapi import APIRouter

router = APIRouter(prefix="/api/v1", tags=["api"])


@router.get("/health")
async def health_check() -> dict:
    """Health check endpoint."""
    return {"status": "ok"}


@router.post("/users")
async def create_user(username: str, password: str) -> dict:
    """Create a new TURN user credential."""
    raise NotImplementedError("Coming in Phase 1")


@router.delete("/users/{username}")
async def delete_user(username: str) -> dict:
    """Delete a TURN user credential."""
    raise NotImplementedError("Coming in Phase 1")


@router.get("/status")
async def server_status() -> dict:
    """Get server status and metrics."""
    raise NotImplementedError("Coming in Phase 1")
