# Warnetech TURN Server - Product Requirements Document

**Status:** Research Validated → Phase 1 Sprint 1 Ready  
**Date:** 2026-11-28 (Updated)  
**Author:** warnetech team  
**Research:** See RESEARCH_SYNTHESIS.md for competitive validation, Python async ceiling, relay scaling limits  

---

## Executive Summary

**warnetech-turnserver** is a modern, production-grade TURN (Traversal Using Relays around NAT) server designed for WebRTC and real-time communication infrastructure. It bridges the gap between existing solutions by combining the proven reliability of coturn with modern developer experience, cloud-native deployment, and comprehensive management tooling.

**Target Outcome:** A TURN server that is easier to deploy, operate, and integrate than the current industry standard (coturn), while maintaining compatibility and performance parity.

---

## Problem Statement

### Current Landscape Issues

1. **coturn dominance with UX friction**
   - Most widely deployed TURN server (11.5k+ GitHub stars)
   - Written in C; steep learning curve for modern DevOps teams
   - Configuration via INI files; limited programmatic APIs
   - Poor integration with modern infrastructure-as-code tools
   - Sparse metrics and observability out of the box

2. **Language-specific alternatives are fragmented**
   - Python: aiortc (WebRTC library) + STUN clients exist, but no server
   - Go: Pion/turn is a library, not a deployable server
   - Node.js/TypeScript: mediasoup (SFU) and janus-gateway exist, but heavier than pure TURN
   - Each solution solves a different part of the problem

3. **Deployment pain points**
   - No standard Helm charts
   - Kubernetes StatefulSet orchestration is manual
   - Scaling requires careful NAT configuration
   - Monitoring integrations (Prometheus, DataDog) are not built-in
   - Zero-downtime updates are difficult

4. **Integration gaps**
   - REST API for account management is not standard
   - Programmatic credential rotation is manual
   - Webhook support for connection events is missing
   - No MCP (Model Context Protocol) for AI-driven management

### Why Build This Now

- **Market demand:** WebRTC adoption is growing (Zoom, Teams, Discord, Google Meet)
- **Developer ergonomics:** Modern teams want Python/TypeScript + cloud-native tools
- **Cost optimization:** Better observability → better resource utilization
- **Competitive advantage:** An "easier coturn" solves an unsolved problem

---

## Competitive Analysis

| Solution | Language | Type | Strengths | Weaknesses |
|----------|----------|------|-----------|-----------|
| **coturn** | C | Full TURN server | High perf, proven, RFC compliant | C, config files, no API, steep ops curve |
| **restund** | C | Residential TURN | RESTful interface, modular | Less popular, smaller community |
| **Pion/turn** | Go | Library | Modern code, embeddable | Not a standalone server |
| **mediasoup** | C++/Node | SFU (not pure TURN) | Full media handling | Overkill for TURN-only use cases, heavier |
| **Twilio/Vonage** | SaaS | Managed relay | No ops burden | $$, vendor lock-in, overkill for private deployments |
| **LiveKit** | TypeScript/Go | Managed SFU | WebRTC expertise, turnkey | SaaS costs, can't self-host easily |

**Warnetech positioning (validated by research):**
- **Target buyer:** WebRTC platforms (livepeer, daily.co, 100ms), ISPs, telcos needing white-label TURN
- **Proof point:** <15ms p50 latency + <$50K/month TCO for 10K concurrent relays
- **Pricing:** Cloudflare parity ($0.05/GB) or undercut 20%; vs Twilio ($0.40–$0.80/GB)
- **Differentiation from coturn:** Modern observability (Prometheus/tracing), dynamic credential framework, GeoIP relay allocation, built-in rate limiting & abuse detection
- **Implementation validated:** Python asyncio + uvloop handles 10K–100K connections/host; FastAPI control plane decoupled from UDP data plane via HAProxy

---

## Product Vision

### High-Level Goals

1. **Phase 1 (MVP):** A deployable, single-node TURN server in Python
   - RFC 5766 compliant TURN protocol
   - SQLite for credential storage
   - Basic REST API for account management
   - Docker + Docker Compose for local development
   - `< 1 hour` to deploy on a single machine

2. **Phase 2 (Production-Ready):** Clustering and observability
   - Redis-backed credential cache for distributed deployments
   - Prometheus metrics + structured logging
   - Helm chart for Kubernetes
   - PostgreSQL for persistent state
   - Zero-downtime updates

3. **Phase 3 (Enterprise):** Management and automation
   - Admin web UI
   - CLI tools for operations (`turnctl`)
   - Webhook support for connection events
   - MCP server for Claude AI integration
   - Cost analytics and reporting

---

## Landscape Summary: What Exists Today

### Open-Source TURN Servers
- **coturn (C, 11.5k★)** – The standard. High performance, battle-tested, but dated UX.
- **restund (C, 1k★)** – RESTful TURN server. Less adoption than coturn.
- **Pion/turn (Go, 2.5k★)** – Library, not a standalone server.

### Python WebRTC Ecosystem
- **aiortc** – Full WebRTC library, includes TURN client support. No server.
- **stun** – STUN client library for NAT detection.
- **No pure TURN server exists in Python.**

### TypeScript/Node.js Solutions
- **mediasoup** – Full SFU (overkill for pure TURN).
- **janus-gateway** – WebRTC gateway (integrates with coturn).
- **simple-peer** – WebRTC abstraction (client-side).

### Cloud Platforms
- **AWS:** No native TURN service; users deploy coturn on EC2 or use Twilio.
- **GCP:** Similar story; Cloud Run for signaling, coturn for TURN.
- **Azure:** Azure Communication Services offers managed relay.

### Commercial (SaaS)
- **Twilio, Vonage, LiveKit, Agora** – All offer managed TURN. High cost, vendor lock-in.

---

## Phase 1: MVP (Quick Win)

### Goals
- Prove the concept with minimal viable TURN server
- Get to deployable in `< 1 hour`
- Establish the developer ergonomics we want
- Measure: "Can a junior DevOps engineer deploy this?"

### Scope
1. **Core TURN Protocol**
   - Allocate requests (RFC 5766 §6.2)
   - Relay data (§6.3)
   - Deallocate (§6.4)
   - Basic auth (LTCRED mechanism)

2. **Storage**
   - SQLite for credentials and allocations
   - File-based, no external DB needed

3. **API**
   - REST endpoints: POST /users, DELETE /users/{id}, GET /status
   - For account lifecycle (create, revoke, check)

4. **Deployment**
   - Dockerfile + Docker Compose
   - Single-node only (clustering deferred to Phase 2)
   - Environment variables for config

5. **Observability (Basic)**
   - Structured logging (JSON) to stdout
   - Prometheus `/metrics` endpoint (basic counters)

### Success Criteria
- [ ] RFC 5766 compliance verified against test suite
- [ ] Accepts 1,000+ concurrent allocations on a laptop
- [ ] Deploy on fresh Ubuntu VM in `< 15 minutes`
- [ ] 100% pass rate on STUN/TURN test clients
- [ ] Zero external dependencies (stdlib + minimal packages)

---

## Phase 2: Production-Ready

### Goals
- Support production scale deployments
- Multi-node clustering
- Enterprise observability

### Scope
1. **Clustering**
   - Redis-backed credential cache
   - Gossip protocol for allocation state sync (or Redis Pub/Sub)
   - Load balancer integration (HAProxy config examples)

2. **Observability**
   - Prometheus metrics (allocations, bytes relayed, latency)
   - Structured logs with request tracing
   - OpenTelemetry integration (optional)

3. **Storage**
   - PostgreSQL option (migration tool from SQLite)
   - Connection pooling with pgbouncer patterns

4. **Deployment**
   - Helm chart for Kubernetes
   - StatefulSet topology (sticky sessions for allocations)
   - ConfigMap for policies

5. **Management**
   - Batch user creation/revocation
   - Credentials rotation without downtime
   - Drain mode (graceful shutdown)

### Success Criteria
- [ ] Scale to 100k concurrent allocations across 3 nodes
- [ ] Helm chart deploys on EKS, GKE, AKS
- [ ] Prometheus dashboards show key metrics
- [ ] Zero downtime during rolling updates

---

## Phase 3: Enterprise

### Goals
- Full operational platform
- AI-driven automation
- Business intelligence

### Scope
1. **Admin UI**
   - Dashboard for real-time metrics
   - User management UI
   - Audit logs
   - Cost calculator

2. **CLI Tools (turnctl)**
   - User CRUD: `turnctl user create --username alice --password...`
   - Status checks: `turnctl status`, `turnctl drain`
   - Credentials: `turnctl rotate-credentials`
   - Analytics: `turnctl report --from 2026-01-01`

3. **Webhooks**
   - Notify on allocation create/destroy
   - Connection events (login, logout, relay bytes)
   - Use case: auto-scaling triggers, billing events

4. **MCP Server**
   - Claude AI integration for management
   - `@turnserver status`, `@turnserver create-user`, `@turnserver drain`
   - Operational queries via natural language

5. **Cost Analytics**
   - Per-user bandwidth tracking
   - Cost per region
   - Forecasting based on trends

### Success Criteria
- [ ] 99.95% uptime SLA
- [ ] <100ms admin API response times
- [ ] Fully auditable (all actions logged)
- [ ] MCP server supports 10+ common operations

---

## Technical Approach

### Language & Stack (Research-Validated)
- **Control Plane:** FastAPI + Uvicorn (4 workers, 2–4 vCPU) handles 36K req/s baseline
- **Data Plane:** asyncio UDP with uvloop (2–4x faster than standard asyncio); raw socket I/O
- **Front:** HAProxy for TLS termination + relay distribution
- **Storage:** SQLite (Phase 1) → PostgreSQL (Phase 2)
- **Cache:** Redis (Phase 2+)
- **Scaling ceiling:** Single host: 25K–50K relays; multi-host: 4–5 relay hosts + 1 control plane
- **Deployment:** Docker + Helm

### Architecture Rationale
- **asyncio + uvloop:** Handles Python's sweet spot (10K–100K concurrent connections) without GIL ceiling
- **Decoupled control/data planes:** Control = scalable req/s; data = raw UDP passthrough (ChannelData framing, 4B overhead vs 20B+ STUN)
- **HAProxy front:** TLS offload + distribution; enables relay IP transparency to backend pool
- **Per-host tuning:** `ulimit -n 1000000`, SO_REUSEADDR, kernel buffer = 26MB

### Key Libraries
- **stun/turn protocol:** pystun3 or build minimal TURN stack
- **Config:** pydantic settings
- **Logging:** python-json-logger
- **Metrics:** prometheus-client
- **API:** FastAPI
- **Testing:** pytest + pytest-asyncio

---

## Success Metrics

### Phase 1
- Deployment time: `< 15 minutes` on fresh Ubuntu
- Throughput: `1,000+ allocations` on single machine
- Latency: `< 50ms` average relay latency
- RFC compliance: `100% on test suite`

### Phase 2
- Nodes: `3+` without manual coordination
- Allocations: `100,000+` total capacity
- Availability: `99.9%` measured over 30 days
- Update time: `0 seconds` downtime during rolling updates

### Phase 3
- API response time: `< 100ms` for admin operations
- Audit trail: `100%` of admin operations logged
- MCP coverage: `10+ operations` automated
- User adoption: `10+ deployments` in the wild

---

## Next Steps

1. **Confirm Phase 1 scope** with team (2-3 days discussion)
2. **Set up repo structure:**
   - `/src/turnserver` – Core TURN implementation
   - `/src/turnctl` – CLI tools
   - `/tests` – Unit + integration tests
   - `/deploy` – Docker, Helm, examples
   - `/docs` – Architecture, API, ops guides
   - `/labs` – Experiments (cost modeling, MCP, etc.)

3. **Build MVP (Phase 1):**
   - Core TURN stack (~1,000 lines)
   - REST API (~500 lines)
   - Tests (~2,000 lines)
   - Docker setup
   - Docs

4. **Validation:**
   - Deploy to EC2 instance
   - Test with real WebRTC client (aiortc test client)
   - Measure against coturn baseline

---

## Resources & References

### RFCs
- [RFC 5766 – TURN Protocol](https://tools.ietf.org/html/rfc5766)
- [RFC 5389 – STUN Protocol](https://tools.ietf.org/html/rfc5389)
- [RFC 5780 – NAT Behavior Discovery](https://tools.ietf.org/html/rfc5780)

### Existing Implementations
- [coturn GitHub](https://github.com/coturn/coturn)
- [Pion/turn GitHub](https://github.com/pion/turn)
- [aiortc GitHub](https://github.com/aiortc/aiortc)

### Tools
- [stunclient](https://github.com/jselliott/stunclient) – Testing
- [tshark](https://www.wireshark.org/download/linux/) – Protocol analysis
- [iperf](https://iperf.fr/) – Network throughput

---

## Approval & Sign-Off

- [ ] Product lead
- [ ] Engineering lead
- [ ] Ops lead
- [ ] Security review (if applicable)

