# Broker Scope — Phase 2A

This document defines the boundaries and acceptance criteria for the first message broker slice.
Non-goals are intentionally deferred to later phases.

## Goal

Build a single-process, in-memory, FIFO message queue using core Blood features (structs,
`VecDeque`, `Option`, ownership/`move`, `needs`/`fails`).

## In scope for this phase

- A single queue; messages carry `id`, `topic`, and `payload` fields.
- The queue is FIFO: the earliest enqueued message is dequeued first.
- Messages are added to the queue **by move** (`move`); no copying.
- `dequeue()` returns ownership of the message as `Option<Message>`; an empty queue returns `.None`.
- API surface:

| Function | Behavior |
| --- | --- |
| `InMemoryQueue.new()` | Creates an empty queue |
| `queue.enqueue(message)` | Moves a message to the back of the queue |
| `queue.dequeue()` | Returns the first message with ownership; `.None` when empty |
| `queue.len()` | Returns the number of messages in the queue |
| `queue.is_empty()` | Whether the queue is empty |

## Non-goals (later phases)

- Network/sockets and wire protocol
- Persistence to disk or a database
- `ack` / `nack` / redelivery (in-flight tracking)
- Dead-letter queues, priorities, delayed delivery
- Topic routing (`topic` is only a message field for now)
- Concurrency, background tasks, and multi-queue management
- User interface or CLI commands

## Acceptance criteria (mapped to tests)

1. A new queue is empty: `len() == 0`, `is_empty()` is true, `dequeue()` returns `.None`.
2. A message enqueued and then dequeued preserves its fields; the queue becomes empty again.
3. Multiple messages are dequeued in FIFO order.
4. All tests pass with `blood test` and `pwsh -File scripts/verify.ps1`.

## Learning objectives

- Structs and field access; `pub` / `priv` visibility
- FIFO behavior with `std.VecDeque<T>`
- `Option<T>` and the `.is_some()` / `.is_none()` / `.Some(...)` pattern
- Ownership: moving a message into the queue and returning ownership
- Companion functions and dot-call methods (`InMemoryQueue.new()`, `q.enqueue(...)`)
