# Warnetech TURN Server

A modern, production-grade TURN (Traversal Using Relays around NAT) server for WebRTC and real-time communication infrastructure.

**Status:** Pre-Phase 1 (Research complete, ready for MVP development)

## Quick Links

- **[PRD](./PRD.md)** – Full product requirements document with competitive analysis and roadmap
- **[Architecture](./docs/ARCHITECTURE.md)** – System design (coming soon)
- **[Deployment](./deploy/)** – Docker, Kubernetes, examples (coming soon)

## Why Warnetech TURN Server?

Existing TURN servers (like coturn) are battle-tested but dated:
- Written in C with legacy configuration
- No programmatic API for account management
- Minimal observability out of the box
- Steep learning curve for DevOps teams

**Warnetech TURN Server** combines proven TURN protocol reliability with:
- ✅ Modern Python/async stack (easy to understand and extend)
- ✅ Cloud-native (12-factor app, Kubernetes-ready)
- ✅ Observable (Prometheus metrics, structured logs)
- ✅ Manageable (REST API, CLI tools, Helm charts)

## Project Structure

```
warnetech-turnserver/
├── PRD.md                      # Full product requirements
├── README.md                   # This file
├── src/
│   ├── turnserver/            # Core TURN server implementation
│   │   ├── __init__.py
│   │   ├── server.py          # Main TURN protocol handler
│   │   ├── auth.py            # LTCRED & EASECM authentication
│   │   └── storage.py         # Credential & allocation storage
│   ├── turnctl/               # CLI tools for operations
│   │   └── cli.py
│   └── api/                   # REST API for account management
│       └── routes.py
├── tests/                      # Unit & integration tests
│   ├── test_protocol.py
│   └── test_api.py
├── deploy/                     # Deployment configs
│   ├── Dockerfile
│   ├── docker-compose.yml
│   └── helm/                  # Kubernetes Helm chart
├── docs/                       # Documentation
│   ├── ARCHITECTURE.md
│   ├── API.md
│   └── OPERATIONS.md
└── labs/                       # Experiments & frontier work
    └── mcp-integration/        # MCP server for Claude AI
```

## Development Roadmap

### Phase 1: MVP (In Progress)
- [ ] Core TURN protocol (RFC 5766)
- [ ] SQLite storage
- [ ] REST API for user management
- [ ] Docker + Docker Compose
- [ ] Basic Prometheus metrics
- **Goal:** Deploy on a fresh machine in `< 15 minutes`

### Phase 2: Production-Ready
- [ ] Redis-backed clustering
- [ ] PostgreSQL support
- [ ] Helm chart for Kubernetes
- [ ] Advanced observability
- **Goal:** Scale to 100k+ concurrent allocations

### Phase 3: Enterprise
- [ ] Admin web UI
- [ ] CLI tools (`turnctl`)
- [ ] Webhook support
- [ ] MCP integration for AI-driven operations
- [ ] Cost analytics & reporting

## Getting Started

> Phase 1 is under development. This section will be updated with working instructions soon.

### Prerequisites (Coming Soon)
- Python 3.11+
- Docker (optional, for containerized deployment)
- PostgreSQL (Phase 2+, optional)

### Installation (Coming Soon)
```bash
git clone https://github.com/warnetech/warnetech-turnserver.git
cd warnetech-turnserver
make install
```

### Running Locally (Coming Soon)
```bash
docker-compose up -d
# TURN server running on 0.0.0.0:3478 (UDP/TCP)
```

### Testing (Coming Soon)
```bash
pytest tests/
```

## Contributing

We welcome contributions! See [CONTRIBUTING.md](./CONTRIBUTING.md) (coming soon) for guidelines.

## License

[To be decided]

## Changelog

**2026-11-26:** Research phase complete. PRD published. Ready for Phase 1 development.

---

**Questions?** Open an issue or start a discussion in the repo.
