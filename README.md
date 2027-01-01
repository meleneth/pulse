# Pulse

Typed, deterministic event dispatch for [Blood](https://github.com/anomalyco/blood).

Pulse is a standalone, capability-free library for in-process publish/subscribe. It does not depend on a state machine, ECS, asynchronous runtime or external broker.

## Development

Requirements: Docker with Compose v2. No host Blood, Clang or other language toolchain is required.

```sh
make build
make verify
make example
```

Or directly:

```sh
./bin/blood --version
./bin/blood check
./bin/blood test --engine native
./bin/blood test --engine vm
./bin/blood run fleet.main
```

The Docker image uses Debian Trixie, Clang and a pinned Blood 0.0.30 release. The upstream archive is SHA-256 verified using the committed checksums. Linux amd64 and arm64 images are supported by the Dockerfile; upstream compiler binaries require supported CPUs (AVX2 on x86-64). Compose runs with the invoking user's UID/GID via the wrapper or Makefile. GitLab CI uses the same Dockerfile; its runner must support Docker-in-Docker.

## Usage

```blood
namespace example

fn record(mut log: Vec<u64>, event: u64) {
    log.push(event)
}

fn double_record(mut log: Vec<u64>, event: u64) {
    log.push(event * 2)
}

pub fn example() -> Vec<u64> {
    let bus = pulse.Bus.new<u64, Vec<u64>>(16)
    let log: Vec<u64> = []
    let subscription = bus.subscribe(record)
    bus.subscribe(double_record)

    assert bus.publish(mut log, 3) == 2
    assert bus.enqueue(5).is_none()
    assert bus.unsubscribe(subscription)
    assert bus.drain(mut log, 16) == 1

    // log == [3, 6, 10]
    log
}
```

See [examples/fleet](examples/fleet) for a runnable independent consumer package with a typed event enum and filtered subscribers. It depends on the core via a local Path dependency.

## API

`Bus<E, C>` is a bus for a storable event type `E` and explicit mutable application context `C`. Use a domain-specific enum to model distinct event types on one bus, or keep separate buses for separate domains.

| Operation | Contract |
| --- | --- |
| `Bus.new<E, C>(capacity)` | Create an empty bus with a logical queue capacity. Zero permits synchronous publication only. |
| `subscribe(handler)` | Register a non-capturing typed handler; return an opaque subscription handle. |
| `subscribe_when(filter, handler)` | Register a handler with an event predicate. |
| `unsubscribe(handle)` | Remove a subscription, returning whether it existed. |
| `publish(mut context, event)` | Deliver synchronously and return the number of invoked handlers. |
| `enqueue(move event)` | Return `.None` when accepted; return `.Some(event)` if full, preserving ownership for retry or other handling. |
| `drain(mut context, budget)` | Dispatch at most budget queued events, returning the number removed. |
| `pending()`, `capacity()`, `listener_count()` | Inspect queue and subscriber counts. |

### Semantics

- One event is delivered to all matching subscribers in registration order, with no implicit payload clone or hidden reference counting.
- Handlers receive a read borrow of the event and exclusive mutable access to the explicit application context. They never receive the bus itself.
- Queued delivery is FIFO, uses the subscriptions present at delivery time, and does not silently drop overflowing events.
- Subscription handles are scoped to the bus that issued them; do not use one bus's handle on another bus.
- No implicit concurrency, callbacks with captured state, runtime effects, persistence, or reentrant publication. This keeps execution deterministic. Put shared handler state and any outbound events in the explicit context, and transfer outbound events at the caller's scheduling boundary.
- The queue's capacity is a logical limit, not a promise of preallocated storage. Dispatch work is linear in registered listeners. Subscriber removal preserves order.
- Pulse is pre-alpha, as is Blood. This is a deliberately small initial API, not a thread-safe or distributed message broker.

## Installation as a dependency

Blood packages are Git dependencies. Until a tagged release exists, use an exact Pulse commit SHA:

```sh
blood pkg add github:meleneth/pulse@<commit-sha>
```

No extra host capabilities are requested by Pulse.
