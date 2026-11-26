"""
TURN Server main entry point.

RFC 5766 - TURN Protocol Implementation
"""

import logging
from typing import Optional

logger = logging.getLogger(__name__)


async def main(
    host: str = "0.0.0.0",
    port: int = 3478,
    workers: int = 1,
) -> None:
    """
    Start the TURN server.

    Phase 1 TODO:
    - Initialize TURN protocol handler
    - Set up UDP/TCP listeners
    - Start metrics server
    """
    logger.info(f"Starting TURN server on {host}:{port}")
    logger.info("Phase 1: MVP development in progress")
    raise NotImplementedError("TURN server implementation coming soon")


if __name__ == "__main__":
    import asyncio

    asyncio.run(main())
