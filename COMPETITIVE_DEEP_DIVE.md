# Competitive Deep Dive: Cloudflare TURN vs Warnetech

**Date:** 2026-11-30  
**Purpose:** Validate positioning against actual Cloudflare offering; identify design gaps early.

---

## Cloudflare Calls (TURN Component)

### Known Design Patterns (to validate & adopt)

| Pattern | Cloudflare Approach | Our Implementation | Risk |
|---------|-------------------|-------------------|------|
| **Credential Rotation** | Automated, transparent to client | Manual user CRUD (Phase 1) | Operational burden; Cloudflare wins here |
| **Regional Relay Selection** | GeoIP-aware; minimizes latency | Hardcoded relay IP (Phase 1); GeoIP Phase 2 | Early gap; needed for real deployments |
| **TLS/DTLS** | Required for all transports | None in Phase 1 (HAProxy front-end only) | Security vs speed trade-off; validate with security team |
| **Rate Limiting** | Per-user, per-destination quotas | Built into Phase 1 spec but not Sprint 1 | Could be attack vector; prioritize if needed |
| **Connection Persistence** | Idle timeout ~15 min; aggressive cleanup | 10 min allocation TTL (RFC default) | Validate against real client patterns |
| **Multi-protocol Support** | UDP, TCP, TLS, DTLS | UDP + TCP planned Phase 2 | Coverage gap; affects competitive positioning |
| **Admin API** | RESTful, rate-limited, audit-logged | FastAPI endpoints (Phase 1); no audit yet | Acceptable for MVP; audit in Phase 2 |

---

## Price & Scale Comparison

| Metric | Cloudflare | Warnetech Target | Our Plan |
|--------|-----------|------------------|----------|
| **$/GB** | $0.05 | $0.05 parity | ✓ Achievable |
| **Concurrent Relays/Host** | Unknown (managed) | 25K–50K | Phase 1: 1K–5K; Phase 2: scale test |
| **Setup Time** | Days (compliance, onboarding) | <15 min (self-hosted) | ✓ Design goal |
| **Custom Logic** | No | Yes (open-source) | ✓ Differentiator |
| **Observability** | Built-in dashboards | Prometheus + Grafana (Phase 2) | Acceptable gap |

---

## Design Decisions We Should Adopt

### 1. **Aggressive Connection Cleanup**
- Cloudflare timeouts idle allocations aggressively
- **Our approach:** 60s soft timeout before hard TTL (10 min)
- **Why:** Prevent resource leaks; memory is cheaper than connection handles at scale

### 2. **Per-User Quotas**
- Limit total bandwidth, concurrent allocations, peers per allocation
- **Phase 1:** Implement in API layer (enforced at allocation time)
- **Why:** Prevent abuse; enables tiering (free, pro, enterprise)

### 3. **Regional Failover**
- Route failed allocations to backup relay if primary is overloaded
- **Phase 1:** Single relay only; Phase 2: geo-aware failover
- **Why:** Cloudflare handles this transparently; we need explicit handoff

### 4. **Audit Trail for Admin API**
- Log all user/credential changes with timestamp, actor, change
- **Phase 1:** Skip (too early); Phase 2: required for compliance
- **Why:** Operational hygiene; enterprise requirement

---

## Gaps Where We Can Compete

| Gap | Cloudflare | Warnetech Advantage |
|-----|-----------|-------------------|
| **Custom Relay Logic** | Locked down | We allow extensions (Lua, Python, webhooks) |
| **Self-Hosting** | No option | Full control, no vendor lock-in |
| **Cost Transparency** | "Contact sales" for volume | Public pricing; predictable TCO |
| **Open Source** | Closed | Community-driven roadmap |
| **Developer Experience** | SaaS UX only | CLI + local dev; Docker Compose for testing |

---

## Sprint 1 Validation Checklist

Before shipping Phase 1, verify against Cloudflare:
- [ ] Idle timeout behavior: test client disconnect + silent reconnect
- [ ] Allocation cleanup: measure memory freed after allocation timeout
- [ ] Credential validation: measure latency vs Cloudflare baseline (<50ms)
- [ ] UDP reliability: measure packet loss vs Cloudflare (target: <0.1%)
- [ ] Multi-region failover: sketch Phase 2 design against Cloudflare model
- [ ] Cost model: validate $0.05/GB is achievable at 25K relays/host

---

## Open Questions

1. Does Cloudflare offer API-driven credential rotation, or is it UI-only?
2. What is their p50 relay latency for cross-region connections?
3. Do they support custom TURN server deployments (hybrid)?
4. How do they handle NAT hairpinning (same-NAT client → peer)?
5. What is their abuse detection model (rate-limit thresholds, alerting)?

---

**Next Step:** Validate these gaps in Phase 1 implementation; adjust Phase 2 roadmap based on findings.
