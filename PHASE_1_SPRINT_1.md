# Phase 1 Sprint 1: Core TURN Protocol & Single-Host Relay

**Status:** Ready to Start  
**Date:** 2026-11-28  
**Duration:** 3 weeks (target)  
**Success Criteria:** RFC 8656 compliant, 1K–5K concurrent relays, <100ms p50 latency  

---

## Sprint Goal

Deliver a deployable, single-node TURN server that handles core protocol (Allocate → CreatePermission → SendIndication) with integrated observability.

**Proof Point:** Junior DevOps deploys to Ubuntu VM in <15 minutes, achieves 1K concurrent relays.

---

## Epic: Core TURN Protocol Implementation

### Task 1.1: STUN/TURN Message Parser (3 days)
- **Acceptance Criteria:**
  - Parse RFC 8656 message types: Allocate, CreatePermission, SendIndication, ChannelData
  - Validate message integrity (HMAC-SHA1)
  - Handle STUN attributes (Username, MessageIntegrity, Software, etc.)
- **Dependencies:** None
- **Owner:** Backend Lead

### Task 1.2: UDP Transport & Relay State (3 days)
- **Acceptance Criteria:**
  - Bind UDP socket to relay IP:port
  - Track allocation state (5-tuple → relay IP:port mapping)
  - Enforce 10-min allocation lifetime + automatic cleanup
  - Handle peer CreatePermission (5-min lifetime per peer)
- **Dependencies:** 1.1
- **Owner:** Backend Lead

### Task 1.3: Relay Data Passthrough (2 days)
- **Acceptance Criteria:**
  - SendIndication → UDP forward to peer
  - ChannelData framing (2-byte header, 4B overhead)
  - Bidirectional flow (client → peer, peer → client)
  - Measure: bytes relayed, allocations active
- **Dependencies:** 1.2
- **Owner:** Backend Lead

### Task 1.4: Long-Term Credential Auth (2 days)
- **Acceptance Criteria:**
  - SQLite user store (username, password, realm)
  - HMAC-SHA1 nonce generation
  - Allocate request validates credentials
  - Support for password rotation (Phase 2 readiness)
- **Dependencies:** 1.1
- **Owner:** Backend + Security

---

## Epic: REST API & Account Management

### Task 2.1: User CRUD Endpoints (2 days)
- **Acceptance Criteria:**
  - `POST /users` → create user (username, password)
  - `DELETE /users/{id}` → revoke user
  - `GET /users` → list active users (admin only)
  - Input validation, error responses
- **Dependencies:** 1.4
- **Owner:** Backend

### Task 2.2: Status & Health Endpoint (1 day)
- **Acceptance Criteria:**
  - `GET /health` → 200 OK if relay is operating
  - `GET /metrics` → Prometheus format (allocations active, bytes relayed, auth failures)
  - Latency: <50ms p95 for both
- **Dependencies:** 1.3
- **Owner:** Backend

---

## Epic: Observability (Prometheus + Logging)

### Task 3.1: Metrics Collection (1 day)
- **Acceptance Criteria:**
  - Counter: allocations_created, allocations_destroyed
  - Gauge: allocations_active, connections_active
  - Histogram: relay_latency_ms, auth_latency_ms
  - Export `/metrics` Prometheus format
- **Dependencies:** 2.2
- **Owner:** Observability

### Task 3.2: Structured Logging (1 day)
- **Acceptance Criteria:**
  - JSON-formatted logs (timestamp, level, event, context)
  - Log: allocate requests, auth failures, errors
  - No debug spam; production-ready filter levels
- **Dependencies:** None (parallel to others)
- **Owner:** Observability

---

## Epic: Deployment & Testing

### Task 4.1: Docker Setup (1 day)
- **Acceptance Criteria:**
  - Dockerfile: Python 3.11, minimal layers, <150MB image
  - Docker Compose: relay + control plane services
  - Environment variables: PORT, DB_PATH, RELAY_IP, etc.
- **Dependencies:** 1–3 (codeline ready)
- **Owner:** DevOps

### Task 4.2: Integration Tests (3 days)
- **Acceptance Criteria:**
  - 100 test cases: protocol compliance (RFC 8656 checklist)
  - Allocate → CreatePermission → SendIndication → verified roundtrip
  - Auth failure, TTL expiry, concurrent allocations
  - <2 second test suite runtime
- **Dependencies:** 1–2 (all tasks merged)
- **Owner:** QA + Backend

### Task 4.3: Deployment Validation (1 day)
- **Acceptance Criteria:**
  - Deploy Docker image to fresh Ubuntu 22.04 VM
  - Measure: startup time <5s, 1K allocations achievable
  - Document: "Deploy in 15 minutes" checklist
- **Dependencies:** 4.1 + 4.2
- **Owner:** DevOps

---

## Epic: Documentation & Handoff

### Task 5.1: API & Protocol Docs (1 day)
- **Acceptance Criteria:**
  - OpenAPI spec for REST endpoints
  - Protocol flow diagrams (Allocate → CreatePermission → SendIndication)
  - Example curl commands, test client setup
- **Dependencies:** 2 (API finalized)
- **Owner:** Tech Writer

### Task 5.2: Ops Guide (1 day)
- **Acceptance Criteria:**
  - Single-node deployment guide
  - Troubleshooting: high CPU, connection leaks, auth failures
  - Metrics interpretation (what to alert on)
- **Dependencies:** 4 (deployment validated)
- **Owner:** Ops + Tech Writer

---

## Definition of Done (All Tasks)

- [ ] Code reviewed (GitHub PR, 2 approvals)
- [ ] Tests passing (100% test suite green)
- [ ] Linting & type checking (zero errors)
- [ ] Documentation complete (linked in PR)
- [ ] Deployment checklist validated

---

## Blockers & Risks

| Risk | Mitigation |
|------|-----------|
| UDP socket tuning (file descriptor limits) | Test on day 1 of Task 1.2; document ulimit settings |
| Memory leaks (connection state retention) | Monitor active_allocations gauge; implement aggressive cleanup |
| ChannelData frame parsing edge cases | Use aiortc test client early; iterate quickly |
| Docker image size (bloat) | Use multi-stage build; audit deps at Task 4.1 |

---

## Success Checklist (End of Sprint)

- [ ] Deploy to EC2 instance: **< 15 minutes**
- [ ] Sustain **1,000+ concurrent allocations** on single machine
- [ ] Relay latency: **< 100ms p50**
- [ ] RFC 8656 test suite: **100% pass**
- [ ] Prometheus metrics exposed and dashboards work
- [ ] Team demo ready (video or live instance)

---

## Next Steps (Phase 2 Prep)

1. **Redis integration:** Credential cache + stateless operation
2. **Multi-host clustering:** Gossip protocol or Redis Pub/Sub
3. **HAProxy integration:** TLS termination + load balancing
4. **Helm chart:** Kubernetes deployment
5. **GeoIP-aware allocation:** Route relays by latency + cost

---

**Owner:** @team  
**Review:** Daily standup 10am UTC  
**Tracking:** GitHub Projects / Jira (TBD)
