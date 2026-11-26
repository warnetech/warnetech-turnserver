"""
TURN Authentication (LTCRED mechanism).

RFC 5766 Section 4 - Authentication for TURN
"""


class CredentialStore:
    """
    Manages TURN credentials (username/password pairs).

    Phase 1: SQLite-backed storage
    Phase 2+: PostgreSQL + Redis cache
    """

    async def create_credential(self, username: str, password: str) -> None:
        raise NotImplementedError("Coming in Phase 1")

    async def verify_credential(self, username: str, password: str) -> bool:
        raise NotImplementedError("Coming in Phase 1")

    async def delete_credential(self, username: str) -> None:
        raise NotImplementedError("Coming in Phase 1")
