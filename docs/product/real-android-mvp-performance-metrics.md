# Real Android MVP — Performance Metrics

## What could actually be measured this session

Only `services/analysis-api` — the one piece of this milestone that can run
in this sandbox at all (see `build-attempt-log-2026-07-31.txt` for why
nothing Flutter/Android/Kotlin could be run or measured here).

**Method:** FastAPI's `TestClient` (in-process ASGI calls — no real TCP/TLS
handshake, no network hop, single process, no concurrency). This measures
the analysis engine's own processing time as a lower bound, not real-world
API latency a mobile client would see once network/TLS/load-balancer hops
are added. 200 sequential requests per endpoint, timed with
`time.perf_counter()`, first call excluded as a warm-up.

| Endpoint | min | p50 | p95 | p99 | max |
|---|---|---|---|---|---|
| `GET /health` | 2.24ms | 2.77ms | 3.31ms | 3.69ms | 4.32ms |
| `POST /v1/analyze/url` (benign `https://example.com/about`) | 2.17ms | 3.10ms | 4.01ms | 24.94ms | 30.38ms |
| `POST /v1/analyze/url` (known shortener `bit.ly`) | 2.74ms | 3.32ms | 4.74ms | 5.62ms | 5.86ms |
| `POST /v1/analyze/text` (Arabic scam phrase) | 2.45ms | 3.72ms | 5.28ms | 6.84ms | 32.88ms |

**Real, unexplained observation, noted rather than smoothed over:** both the
benign-URL and Arabic-text benchmarks show a p99/max far above their own
p95 (24.94ms/30.38ms and 6.84ms/32.88ms respectively), while the shortener
benchmark doesn't. This looks like occasional GC pauses or logging I/O
jitter (every request logs a structured JSON line — see `app/main.py`'s
`request_id_and_logging` middleware) rather than a property of the
heuristic logic itself, but this was not root-caused this session — flagged
as a real, open question rather than asserted away.

## What could NOT be measured this session

- Real network latency (TLS handshake, DNS, actual client↔server hop) —
  needs a real deployed staging instance, not an in-process TestClient.
- Concurrency/throughput under load (requests/sec with multiple simultaneous
  clients) — would need a real load-testing tool (e.g. `locust`/`k6`)
  against a running server process, not attempted this session.
- Anything Android-side: app cold-start time, photo-hash scan duration
  against a real photo library, contact-scan duration against a real
  address book, camera-to-decode latency for the QR scanner, memory
  footprint during a large photo scan. All of these need a compiled app on
  a physical device — blocked, see the unresolved-issues doc.
- Kotlin-side algorithmic complexity was reviewed by reading the source
  (`PhotoDuplicateScanner.kt` processes photos one at a time via
  `ContentResolver#loadThumbnail`, never holding more than one bitmap in
  memory — matches the brief's "no full-res images loaded simultaneously"
  requirement, by design) but this is a code-reading claim, not a measured
  one.
