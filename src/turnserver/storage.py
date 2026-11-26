"""
Allocation and state storage for TURN.

Tracks active allocations, relay bindings, and permissions.
"""


class AllocationStore:
    """
    Manages TURN allocations and relay bindings.

    Phase 1: In-memory (single node)
    Phase 2+: Redis-backed for clustering
    """

    async def create_allocation(self, username: str) -> dict:
        raise NotImplementedError("Coming in Phase 1")

    async def get_allocation(self, allocation_id: str) -> dict:
        raise NotImplementedError("Coming in Phase 1")

    async def delete_allocation(self, allocation_id: str) -> None:
        raise NotImplementedError("Coming in Phase 1")
