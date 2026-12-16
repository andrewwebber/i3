---
name: gu-event-sourced-ddd
description: Design, implement, migrate, or review durable business behavior using DDD, CQRS, and event sourcing. Use for aggregates, commands, events, projections, event stores, schema evolution, replays, consumers, and integrations; use cqrs-es for Rust unless an approved exception exists.
---

# Event-Sourced DDD Workflow

## Purpose

Use CQRS and event sourcing as the default architecture for durable business behavior and business application state. Event streams are the source of truth; projections, tables, caches, and indexes are derived read models.

Keep infrastructure composition outside the domain model: telemetry registration, connection pools, database/event-store clients, dependency wiring, and server startup configure the application rather than express business facts. Use purpose-built infrastructure for operational controls whose correctness depends on a synchronous, low-latency decision, such as rate limits, short-lived caches, locks, health state, and telemetry buffers. For example, enforce a rate limit with an atomic, expiring KV-store operation on the request path; do not wait for an event projection to admit or reject a request. Record a durable event only when an operational occurrence itself has business or audit value.

Classify configuration by its meaning. Deployment configuration belongs in infrastructure; a policy or setting whose change is a business decision, requires authorization or history, or drives business queries belongs in the CQRS domain model.

## 1. Discover the domain first

Before editing code, identify:

- whether each proposed state change is business state, infrastructure composition, or an operational control, and the required consistency and latency boundary;
- the bounded context and ubiquitous-language terms;
- the aggregate that owns the invariant and its stream identity;
- commands, their authorized actor, and rejection cases;
- events expressed as immutable, past-tense facts;
- required projections and their query consumers;
- cross-aggregate processes, integrations, and external side effects;
- existing events, schemas, projections, streams, contracts, and historical data that must remain compatible.

Read existing DDD/domain documentation first. If it is missing or insufficient, create or update a lightweight design artifact for review containing those items. It may be created with the first thin implementation slice, but review is required before completion.

Do not begin from a database schema, HTTP route, UI state, or ORM entity. Those are adapters around the domain model.

## 2. Establish aggregate boundaries

- A command is evaluated by one aggregate/stream under optimistic concurrency.
- The aggregate owns the invariants that need immediate consistency.
- Validate a command against state rebuilt from events, then emit zero or more new events.
- Apply events to evolve aggregate state. Do not directly mutate durable business state in command handlers.
- Coordinate cross-aggregate work through events, policies/process managers, or sagas. Do not hide distributed transactions behind synchronous calls.
- Use explicit typed domain errors for rejected commands.

## 3. Design durable event contracts

Events are permanent historical facts.

- Use unambiguous past-tense names, such as `SubscriptionActivated`, `MemberRemoved`, or `InvoicePaid`.
- Include only data that was true at the time the event occurred and is necessary for reconstruction or consumers.
- Assign stable event type names and schema versions.
- Never change an event's meaning, reuse an event name, or mutate an existing historical record.
- Prefer CloudEvents v1.0 structure or a documented compatible mapping where practical. Preserve, where applicable:
  - unique event ID;
  - source, aggregate/stream type, and stream ID;
  - event type and schema version;
  - stream version or sequence;
  - occurrence time;
  - correlation and causation IDs;
  - safe actor, tenant, and request context.
- Do not emit passwords, secrets, bearer tokens, private keys, raw payment data, session material, or directly identifying sensitive data. Use opaque identifiers or a separately governed encrypted store when needed.

## 4. Evolve schemas safely

Before changing events or persisted projections:

1. Identify all historical versions and all producers/consumers.
2. Prefer additive optional fields with safe defaults.
3. Write explicit upcasters, migration adapters, or compatibility deserializers for incompatible representation changes.
4. Define a projection rebuild and rollout plan.
5. Test representative historical payloads and complete stream replay.

Do not rename, remove, reinterpret, or make required a persisted/public field without an approved compatibility plan. Never rewrite production event history as an ordinary migration.

## 5. Build projections and consumers

- Projections must be deterministic, replay-safe, and derive their data only from events.
- A projection must be disposable: clearing it and replaying the complete stream must produce the correct state.
- Before selecting or changing storage for a large or performance-sensitive projection, measure its serialized size, read/write frequency, latency, backing-store limits, and replay cost. Record the persistence decision and its evidence; use a size such as 2 MiB as an investigation signal, never as an automatic storage cutoff.
- An S3-compatible object-store repository is an approved persistence adapter when a measured large projection performs poorly in PostgreSQL or NATS. Keep the event stream as the source of truth; validate object-derived keys, document repository concurrency semantics, preserve replay/rebuild behavior, and test the real store when it is part of the changed path.
- Snapshots are allowed only as replay optimizations. They must be disposable and derivable from the full stream.
- Assume at-least-once delivery. Make consumers idempotent using stable event identity, consumer position, or an equivalent durable deduplication key.
- Dispatch external effects using durable outbox/dispatch tracking or an equivalent recoverable mechanism.
- Keep external effects outside aggregate decision logic; trigger them from facts and make retries safe.
- Never repair domain state through direct projection writes except through a documented rebuild or migration procedure.
- For a changed projection that serves a public or operator read path, define all four lifecycle branches before enabling that path: (1) a missing view at startup is initialized with the repository's established replay convention before serving; (2) an existing populated view is preserved; (3) a known stale view uses an explicit rebuild procedure with documented writer/concurrency assumptions; and (4) replay/startup failure prevents the dependent path from presenting an apparently complete result. Treat these as engineering decisions unless the requested invariant cannot be preserved.
- Verify that lifecycle with historical events across restart: missing view, empty history, populated view, and replay failure where the adapter exposes one. A normal request must never trigger replay merely to repair a missing view.
- For changed HTTP adapters, route writes through aggregate command execution and serve reads from projections. Add an integration test that demonstrates the changed command/query boundary.

## 6. Rust implementation guidance

When the target is Rust, use `cqrs-es` with a persistence adapter that fits the documented deployment scope. For a bounded single-host, file-backed deployment, `sqlite-es` is an approved `cqrs-es` adapter rather than an exception; load [`references/sqlite-event-store.md`](references/sqlite-event-store.md) before selecting it. Use the established NATS or PostgreSQL backing service when the guarantee spans hosts or replicas. Document the selected scope and adapter before implementation.

For each aggregate, normally provide:

- a serializable command enum;
- a serializable, versioned event enum implementing the required domain-event mapping;
- aggregate command handling that validates invariants and emits events;
- event application as the sole state transition mechanism;
- deterministic `View` projections and a persistence/query wiring layer;
- typed error handling without `unwrap` or `expect` in production paths.

Use the framework's aggregate test facilities for decision logic. Keep framework, transport, database, and HTTP code outside core domain decisions.

## 7. Test and verify

Every changed business behavior needs all applicable tests:

1. **Command-to-events:** valid commands emit exactly the intended facts; rejected commands emit none.
2. **Aggregate replay:** state rebuilds correctly from historical and newly emitted streams, including relevant schema versions.
3. **Projection/consumer:** projections are deterministic and replay-safe; consumers are idempotent under duplicate delivery.
4. **Integration:** add coverage for persistence, optimistic concurrency, event publication, authentication/authorization boundaries, and externally observable behavior when changed.

Also run the repository formatter, lint/type checks, and targeted tests. Do not make checks pass by weakening lint rules, removing assertions, skipping tests, adding broad suppressions, or lowering quality thresholds.

When the requested work includes creating a Git commit, load [`../gu-change-request/references/conventional-commits.md`](../gu-change-request/references/conventional-commits.md) after verification and follow it before committing.

## Review checklist

Do not call the work complete until all answers are yes:

- Does a reviewed domain model/document explain the aggregate, commands, events, invariants, projections, and effects?
- Is the event stream still the sole source of truth for business state?
- Are immediate invariants contained in one optimistic-concurrency aggregate boundary?
- Are event meanings immutable, versioned, and compatible with historical replay?
- Is sensitive data absent from events and logs?
- Can every changed projection be rebuilt from the full stream?
- Does every large or performance-sensitive projection have a measured, documented persistence decision?
- Are consumers and external effects safe under duplicate delivery and retry?
- Are cross-aggregate workflows event-driven rather than distributed transactions?
- Are every relevant producer, consumer, client, and persisted/public contract accounted for?
- Do command-to-events, replay, and projection/idempotency tests pass along with repository quality checks?
