# Roadmap

Each phase starts with user approval; each behavior starts with a failing test, becomes green
with the smallest code change, and is closed by `pwsh -File scripts/verify.ps1`.

## Phases

| Phase | Scope | Status |
| --- | --- | --- |
| 1 | Development environment, Hello World, first test | Completed |
| 2A | Scope docs + `Message` and in-memory FIFO queue | Completed |
| 2B | `ack` / `nack` and redelivery (in-flight message tracking) | Completed |
| 3 | Persistence (candidate: SQL/SQLite; API must be verified first) | Planned |
| 4 | Cross-process wire protocol and network layer (candidate: HTTP/TCP; API to be verified) | Planned |
| 5 | Concurrency, multi-queue/topic routing, and observability | Planned |

> Note: Package/API choices for Phase 3+ have not been verified yet. Before each phase starts,
> explore options with `blood map --sig`, `blood show --docs`, and `blood guide`.

## Phase 2A — acceptance criteria

- `docs/broker-scope.md` defines the scope and non-goals.
- Tests for `Message` and `InMemoryQueue` are written first and confirmed red first.
- The full verification gate passes after the tests are turned green.

## Phase 2B — acceptance criteria

- `docs/phase-2b-scope.md` defines acknowledgement, redelivery, and non-goals.
- Tests for in-flight tracking, `ack`, `nack`, and redelivery are written first and confirmed red first.
- The full verification gate passes after the tests are turned green.
