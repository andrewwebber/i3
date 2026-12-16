# Shared Rust Crates and Workspaces

Load this reference when creating or changing a shared Rust crate, Cargo workspace membership, a public Rust API, crate features, or workspace-wide lint/documentation policy. Shared crates are product-facing infrastructure: their public API, examples, feature combinations, and documentation are compatibility surface.

## Workspace contract

Place common edition, version, repository metadata, dependency versions, and lint policy in the workspace root. Every member crate opts into the policy with:

```toml
[lints]
workspace = true
```

The workspace denies unsafe code, `unwrap`/`expect` in production code, unsafe indexing/slicing, broken intra-doc links, and missing public documentation for shared APIs. Keep test-only lint exceptions scoped to tests or crate-level test configuration; do not weaken the workspace policy for production code.

Use workspace dependencies for libraries shared by member crates. Run workspace verification with all relevant features so optional integrations compile together.

## Crate documentation and doctests

Every public function must have Rustdoc that states what it does, its important inputs and outputs, errors or rejection conditions, side effects, and concurrency or persistence behavior where relevant. Document public types, traits, modules, and constants that form the supported API with the same care. For a service or a decision-bearing internal module, also apply [`internal-architecture-documentation.md`](internal-architecture-documentation.md): `missing_docs` covers public APIs only, while the private-item documentation policy makes internal architecture visible to readers and generated Rustdoc.

For every new crate with a public API, establish the crate policy in `lib.rs` before adding production modules. In a workspace, use the workspace policy when it provides the equivalent rules; otherwise configure the crate root to forbid unsafe code, deny the agreed fallible-operation and complexity lints, and warn on missing public documentation:

```rust
#![forbid(unsafe_code)]
#![deny(
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::indexing_slicing,
    clippy::cognitive_complexity
)]
#![warn(missing_docs)]
#![doc(test(
    no_crate_inject,
    attr(deny(warnings, rust_2018_idioms), allow(dead_code, unused_variables))
))]
#![cfg_attr(docsrs, allow(clippy::unwrap_used))]
#![cfg_attr(test, allow(clippy::unwrap_used, clippy::expect_used,))]
```

Keep test-only lint exceptions scoped to test code. Do not bypass production policy with broad crate-level allowances.

Add a runnable doctest to a public function when a small example demonstrates its normal use, builder/configuration pattern, error handling, or ownership behavior better than prose. Keep doctests deterministic, self-contained, and free of credentials, network calls, clocks, and shared state. Use prose plus ordinary tests when an example requires external infrastructure or would obscure the API’s core use.

Run doctests as a separate required verification step, for example `cargo test --doc --all-features --no-fail-fast`, and publish generated documentation for the workspace when it is part of the project’s release contract.

## Features and integrations

Keep optional integrations behind explicit Cargo features. A feature must identify its dependencies and expose a usable, documented API when enabled. Test both the feature-independent behavior and the enabled integration path.

For an external store such as S3-compatible object storage:

1. validate storage-derived identifiers before forming keys or paths;
2. preserve the repository’s stated concurrency semantics and document them;
3. map provider failures into the crate’s typed persistence/error boundary with useful context;
4. provide deterministic unit tests for local key, validation, and serialization behavior; and
5. run real integration tests only when CI or an explicit local setup provisions the service, using unique prefixes and cleanup.

Do not make an external-service integration silently pass because its prerequisites are absent. Mark it as explicitly skipped with its required setup, or run it in the configured CI environment.

## Incremental changes

Before changing a shared API, identify downstream crates, enabled features, generated docs, existing doctests, and compatibility-sensitive consumers. Prefer additive APIs. A breaking API, feature, or behavior change requires a documented migration and compatibility plan before implementation.

## Completion evidence

Report the affected public API documentation and doctests, feature combinations checked, focused unit/integration commands, and the workspace lint, docs, and test commands that passed. Report external-service tests separately when their configured environment was unavailable.
