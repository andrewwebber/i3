# SQLite event store for bounded Rust deployments

Use this branch only when the selected deployment scope is one host with one local, file-backed SQLite database. It is an approved Rust stack:

```toml
cqrs-es = "0.5"
sqlite-es = "0.5"
```

`sqlite-es` supplies the SQLite event/view repositories and CQRS constructors for `cqrs-es`. It is not a substitute for the established NATS or PostgreSQL event store when the invariant must span hosts, replicas, or a network filesystem.

## Design before implementation

Record the database-file owner, filesystem, backup/restore behavior, process topology, and excluded multi-host/replica guarantees in the decision record. Select event-only or snapshot behavior deliberately; do not assume a snapshot mode has the same conflict behavior without inspecting and testing it.

Use one aggregate stream for each immediate invariant. The adapter's stream sequence primary key can reject stale optimistic writes, but application code must reload/retry a classified aggregate conflict or return a defined temporary failure; it must never convert contention into name reuse or a false exhaustion result.

## Concurrency and durability

The adapter uses SQLite WAL mode. WAL permits readers with one writer, not simultaneous writers. Keep transactions short and define bounded handling for SQLite busy/locked errors; configure and test a busy timeout or a bounded retry/backoff policy where the service can receive competing writes.

Keep the database, `-wal`, and `-shm` files together for backup, restore, or movement. WAL is a single-host mechanism: do not place the database on a network filesystem or use it to coordinate replicas. Review the selected synchronous setting against the acknowledged-write durability claim.

## Evidence required

- command-to-events and aggregate replay tests;
- concurrent writes against the same file-backed database, including same-stream conflict and SQLite busy/locked behavior;
- restart/replay against that same database file;
- the public API boundary using the configured local database;
- documented quality commands and a decision record that names the bounded topology.

Compatibility evidence and primary sources are recorded in [`../../docs/research/cqrs-es-sqlite.md`](../../docs/research/cqrs-es-sqlite.md). Re-check the resolved dependency versions and run the actual adapter tests; the reference is not proof for a new service.
