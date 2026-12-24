# Broker Scope — Phase 2B

This document defines the boundaries and acceptance criteria for message acknowledgement
and redelivery.

## Goal

Extend `InMemoryQueue` with in-flight tracking so a dequeued message can be acknowledged
or negatively acknowledged and redelivered.

## In scope

- When `dequeue()` returns a message, its `id` is recorded as in flight.
- `ack(move message)` removes the message from in-flight tracking. An acknowledged message
  is never redelivered.
- `nack(move message)` removes the message from in-flight tracking and requeues it at the
  front of the ready queue for immediate redelivery.
- `ack` and `nack` on a message whose `id` is not in flight are no-ops and leave the queue
  unchanged.
- `in_flight_len()` returns the number of delivered messages awaiting `ack` or `nack`.
- `len()` and `is_empty()` continue to describe **ready** messages only, preserving the
  Phase 2A contract.
- API additions:

| Function | Behavior |
| --- | --- |
| `queue.in_flight_len()` | Number of delivered messages awaiting `ack` or `nack` |
| `queue.ack(move message)` | Removes an in-flight message; unknown messages are ignored |
| `queue.nack(move message)` | Requeues an in-flight message at the front; unknown messages are ignored |

## Non-goals (later phases)

- Automatic timeout-based redelivery, delivery attempts, and retry counts
- Dead-letter queues and poison-message policies
- Persistence and crash recovery
- Consumer groups, concurrency, and locking
- Duplicate message ID policy: callers keep message IDs unique while queued or in flight

## Acceptance criteria (mapped to tests)

1. `dequeue()` reduces the ready count, increases `in_flight_len()`, and `ack()` reduces
   `in_flight_len()` again without redelivery.
2. `nack()` removes the message from in-flight tracking and requeues it at the front, so
   the next `dequeue()` returns the same message before newer ready messages.
3. Acknowledging one message leaves other in-flight messages tracked.
4. `ack()` and `nack()` with an unknown message leave ready and in-flight state unchanged.
5. All Phase 2A tests still pass; `pwsh -File scripts/verify.ps1` is green.

## Learning objectives

- Extending an existing type without breaking its Phase 2A API contract
- Choosing a standard collection for in-flight ID tracking (`std.Set<u64>`)
- Moving a message back into a collection in `nack` after reading its ID
- Keeping ready-state queries separate from in-flight state queries
