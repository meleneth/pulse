# Pulse

Pulse is a reusable typed event bus for Blood, not an FSM library.

- Docker-first development; do not require a host Blood installation. Use `make verify` and `./bin/blood`.
- The Blood compiler version in the workspace, Dockerfile and checksum file must stay synchronized.
- Keep the core capability-free and independent of FSMs, ECS, networking and application-specific state.
- Prefer typed events and explicit context over mutable globals or stringly typed routing.
- Preserve deterministic subscriber registration order, FIFO queued delivery, bounded queues and explicit overflow.
- Compose standard-library facilities instead of recreating containers or synchronization primitives. Before adding helpers, inspect `blood pkg search` and `blood map --sig`.
- Write regression tests for changes. Validate with `blood check`, `blood lint`, and both native and VM tests.
- GitLab CI only; no GitHub Actions.
