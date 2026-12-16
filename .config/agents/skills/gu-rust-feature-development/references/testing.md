# Rust Backend Testing

Load this reference after selecting the changed boundary in the Rust feature workflow. Keep the fastest test that proves a behavior close to the domain; add application-level coverage when the boundary being changed requires it.

## Aggregate decisions

For a changed `cqrs-es` aggregate command, write an in-process Given–When–Then test with `cqrs_es::test::TestFramework`:

1. Provide the minimum service implementation or fake needed by the aggregate.
2. Rebuild the starting state with `given_no_previous_events()` or `given(historical_events)`.
3. Execute one command with `when(command)`.
4. Assert the exact emitted events, or assert the typed rejection for an invalid command.

Use historical events that exercise compatibility-sensitive state. Keep network, event-store, and HTTP dependencies out of this test layer.

## Materialized views

For a changed projection or a behavior that affects a read path:

1. Create an in-memory event store and view repository.
2. Register the real query/projection with a `CqrsFramework`.
3. Execute the commands that produce the relevant events.
4. Load the view through its repository and assert the fields consumed by the query path.

Register and assert every affected projection when one command updates more than one read model. A projection test is complete only when it proves the view is derived from emitted events rather than a direct write.

## Application integration

Add a running-application test when a change crosses an HTTP route, middleware, startup wiring, authentication/authorization, a persistence adapter, an external integration, or a command/query boundary.

- Construct the production router/application and bind it to a loopback ephemeral port when the project architecture permits it.
- Exercise the public boundary with an HTTP client.
- Assert the externally observable result: status, response body, headers, authentication outcome, and any required read-model state.
- For a command route, verify the corresponding read route or other observable projection after the command completes.

Use the repository’s real test environment for the changed external dependency when its production semantics matter. Do not replace a concurrency, replay, or delivery guarantee with a mock that cannot demonstrate it.

## Stateful test dependencies

Treat shared infrastructure as a test-isolation concern. Before running a test that writes an event store, KV store, database, queue, object store, or rate limiter:

1. Inspect the repository's declared test topology first: Compose files, test scripts, CI configuration, documented setup commands, and checked-in test configuration. A service provided by that topology is a project-provisioned integration dependency even when it listens on localhost; an endpoint or `.env` value with no such provenance is ambient and needs confirmation before use.
2. Identify the keys, streams, buckets, schemas, tables, namespaces, migrations, and global startup work the test can affect. Give every test run a fresh unique identity (for example a UUID-derived prefix, tenant, schema, stream, or bucket), and derive every mutable resource name from it.
3. Make retries safe: a failed cleanup must not collide with the next run. Delete only the resources identified by that run identity after assertions; do not create, drop, or clear an entire shared database, broker, bucket, or Compose stack merely to run one test. Stop a dependency only when that test invocation started it.
4. Serialize setup only when the application performs genuinely shared initialization, such as migrations that cannot be scoped to the run identity.
5. If namespacing cannot contain the changed behavior, use an explicitly provisioned isolated dependency and record its lifecycle and endpoint. If the repository declares no usable environment, state the missing dependency and setup command rather than inventing an unverified isolation mechanism.

## Completion evidence

Report the focused test command and result, then run the repository’s required formatter, linter, and relevant broader test suite. Distinguish unavailable external-infrastructure tests from tests that passed.
