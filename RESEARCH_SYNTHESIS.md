# Research Synthesis: Warnetech TURN Server Validation

**Date:** 2026-11-27 | **Status:** Research Complete → Phase 1 Sprint Ready

---

## Market & Competitive Position

**Landscape:**
- Cloudflare ($0.05/GB) dominates managed TURN
- Twilio 8–16x higher ($0.40–$0.80/GB)
- coturn (95% open-source mindshare) but C-based, 116 CVEs, slow patches
- Pion/Go modern but library-only; STUNner Kubernetes-only

**Gap Warnetech Fills:**
- Production-grade modern relay (Python + Go hybrid mindset)
- Native observability (Prometheus + tracing; coturn blind)
- Dynamic credential framework (REST API auth plugin)
- GeoIP-aware relay allocation
- Built-in rate limiting & abuse detection
- Cost at Cloudflare parity ($0.05/GB) or undercut 20%

**Target Buyer:** WebRTC platforms (livepeer, daily.co, 100ms), ISPs, telcos needing white-label TURN.

**Proof Point:** <15ms p50 latency + <$50K/month TCO for 10K concurrent relays.

---

## Technical Architecture

**Control Plane:** FastAPI + Uvicorn (4 workers per host, 2–4 vCPU)
- 36K req/s baseline; handle 100K concurrent relay config updates
- Authentication, credential rotation, metrics, telemetry
- PostgreSQL or Redis for session state (scaling across hosts)

**Data Plane:** asyncio UDP with uvloop
- Raw socket I/O; minimal overhead per relay session
- Allocate → CreatePermission → SendIndication (RFC 8656)
- ChannelData 2-byte framing (4B overhead vs 20B+ STUN)
- No TLS per connection; HAProxy terminates external TLS

**Network Front:** HAProxy
- TLS termination (external clients)
- Relay distribution across N hosts
- Transparent relay IP passing to backend pool

**Scaling Ceiling (Single Host):**
- 25K–50K concurrent relays (depends on config complexity)
- 100–200ms latency end-to-end (target 150ms interactive)
- Memory: 0.3–0.5 KB idle per connection; 1–5 KB active
- CPU: 70–80% at saturation

**Multi-Host Design (100K+ Relays):**
- 4–5 relay hosts (25K conn each)
- 1 control-plane host (FastAPI, DB, Redis, Prometheus, auth)
- HAProxy front (TLS offload, distribution)
- Per-host tuning: `ulimit -n 1000000`, SO_REUSEADDR, kernel buffer = 26MB

---

## Relay Protocol Deep Dive

**State Machine:**
1. **Allocate Request/Response** → assigns relay IP:port + 10min lifetime
2. **CreatePermission** (once per peer) → installs inbound policy, 5min lifetime
3. **SendIndication / ChannelData** → bidirectional media (ChannelData preferred for efficiency)

**Critical Gotchas:**
- Allocation orphaning: clients disconnect abruptly; relay hangs 10min → aggressive timeout (60s) needed
- Permission exhaustion: cap at 10 peers or use ChannelBind pooling
- UDP fragmentation: 1500-byte MTU; RTP >1200B fragments → explicit MTU negotiation
- DDoS amplification: unauthenticated Allocate + spoofed source = 10:1 reflection → use `lt-cred-mech`
- NAT hairpinning: same-NAT client reaching peer through relay fails → accept as known limitation

---

## Python Async Performance Reality

**Event Loop Choice:**
- Standard asyncio: baseline, broad support
- uvloop (drop-in replacement): **2–4x faster**, critical for 100K+ connections

**HTTP Layer (Control Plane):**
- Uvicorn + httptools: 36K req/s (standard choice)
- Hypercorn: 5K req/s (7x slower, HTTP/2 negotiation)
- Granian (Rust): 140K+ req/s (4x faster but immature)

**When Python Breaks:**
- CPU >70% on 4 workers → scale out
- Event loop lag >1ms → backpressure failing
- Memory >1 GB per worker → connection leak or buffer bloat
- 100K TLS connections → use HAProxy offload or Go

**Sweet Spot:** 10K–100K concurrent relays, modest per-message work, 1–100ms acceptable latency.

**Recommended Deployment:**
```bash
uvicorn main:app \
  --host 0.0.0.0 --port 9000 \
  --workers 4 --loop uvloop \
  --http httptools \
  --limit-concurrency 1000 \
  --backlog 2048
```

---

## Phase 1 Sprint 1 Scope (MVP)

**Goal:** Core TURN protocol handshake + single-host relay for 1K–5K concurrent connections.

**Deliverables:**
- [ ] STUN/TURN server (RFC 8656 compliant)
- [ ] Allocate request → relay IP:port assignment
- [ ] CreatePermission request → peer inbound policy
- [ ] SendIndication / ChannelData → passthrough relay
- [ ] Long-term credential auth (HMAC-SHA1)
- [ ] Prometheus metrics (allocations/sec, churn, bytes relayed)
- [ ] Docker deployment (single container)
- [ ] Integration tests (100 concurrent relays)

**NOT in Phase 1:**
- Multi-host clustering (Phase 2)
- TLS termination (HAProxy front-end, out of scope)
- GeoIP-aware allocation (Phase 2+)
- Rate limiting / abuse detection (Phase 2+)
- Database persistence (config-driven for now)

**Success Criteria:**
- <100ms p50 latency on local network
- <500ms p99 latency
- 1K concurrent relays with <500MB memory
- Metric export working (Prometheus scrape)
- 95% test coverage on core protocol

---

## Research → Implementation Handoff

**Team:** Ready for Phase 1 Sprint 1 coding.
**Branch:** `ccr-d0fdbc69-86b0zv` (all repos attached, no other changes)
**Uncommitted:** None (all research committed)
**Blocking Issues:** None; research validated approach is viable.

**Next Session:** Kick off Phase 1 Sprint 1 planning + architecture deep-dive (control plane FastAPI, data plane asyncio UDP, test harness).

---

**Validation:** All four research angles (competitive, TURN servers, Python async, relay patterns) synthesized. No technical blockers identified. Architecture aligns with market positioning and Python's performance envelope.
