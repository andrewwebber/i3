# Internal Rust Architecture Documentation

Load this reference when creating a Rust service, adding a production module, or changing a domain, application, persistence, or transport boundary. Rustdoc is both generated project documentation and navigation context for agents and maintainers; document the implementation that carries the behavior, not only a small public helper in `lib.rs`.

## Shape the crate for readable documentation

Keep `main.rs` thin: process initialization, configuration loading, dependency wiring, listener binding, and shutdown. For a new service, put domain decisions, application orchestration, persistence adapters, HTTP adapters, and telemetry setup in named library modules; `lib.rs` declares or re-exports those modules rather than becoming a single file that contains every layer. Use module names that explain the responsibility and keep related types, commands, events, errors, and operations together.

Before implementation, list the module interfaces and the responsibility each owns. A service with durable HTTP behavior normally names a domain module, an application/use-case module, a persistence adapter, an HTTP adapter, telemetry, configuration, and a composition root. Merge only responsibilities whose interface and change reasons are inseparable; do not split files merely to reduce line count. The composition root constructs concrete adapters and supplies them to the application; handlers do not construct databases, telemetry providers, or domain services.

For a new durable HTTP service, define one application-port trait at the HTTP-to-application seam: handlers depend on that trait, the production adapter invokes the real application/domain behavior, and focused HTTP-adapter tests may use a fake. Name the invariant or behavior that crosses the seam and retain an integration test through the production adapter where persistence or concurrency matters. Other traits require a real additional production adapter or an isolated test adapter; avoid traits that merely wrap one concrete type without an independent test or production use.

Do not move a trivial helper into `lib.rs` solely to satisfy `missing_docs` while leaving the meaningful system private and undocumented. When a binary-only crate has important internal modules, generate private-item documentation for those modules.

## Document the decision-bearing code

Document every production struct, enum, trait, command, event, error, and non-trivial function. A useful Rustdoc comment states the item's responsibility and the information a reader needs to use or safely change it:

- an invariant, ownership boundary, or persisted meaning;
- validation, rejection, side effect, or failure behavior;
- concurrency, replay, retry, idempotency, or durability behavior when applicable; and
- why the abstraction or trade-off exists when that is not clear from its name and type.

Write concise contract-oriented docs rather than narrating syntax. The private-item lint also reports fields and variants: document them when their meaning is not obvious from the field and containing type, and use a local, justified allowance only for a simple record, generated code, or test plumbing that carries no independent decision. Keep every decision-bearing struct and function covered.

For public APIs, preserve the public-documentation policy. For internal architecture, enforce the private-item lint through the project quality command:

```sh
cargo clippy --locked --all-targets --all-features -- \
  -D warnings \
  -D clippy::missing_docs_in_private_items
```

Use an equivalent repository command when the project already has one. Add the lint incrementally to existing code at the changed module boundary; do not hide a large documentation migration inside an unrelated feature.

## Generate and test documentation

Expose both documentation generation and doctests as local quality targets:

```make
lint-docs:
	cargo clippy --locked --all-targets --all-features -- \
		-D warnings \
		-D clippy::missing_docs_in_private_items

docs:
	RUSTDOCFLAGS="--document-private-items -D warnings" \
		cargo doc --locked --all-features --no-deps

doctest:
	cargo test --locked --doc --all-features
```

Include these targets in the canonical quality command when the service or changed module is in scope. `docs` makes the internal architecture visible in generated Rustdoc; `doctest` verifies examples. They are separate gates because generated documentation and runnable examples prove different things.

For a new service, add at least one deterministic doctest for a meaningful caller or domain contract: parsing/normalization, a command-to-event decision, error handling, ownership, or configuration use. For an incremental change, add one whenever the changed contract can be demonstrated more clearly than prose. Keep examples self-contained and free of clocks, networking, credentials, and shared state. Use normal unit or integration tests for concurrency, persistence, or infrastructure behavior that would make a doctest obscure the contract.

## Completion evidence

Report the documentation-bearing modules, the exact private-doc lint command, generated-doc command, and doctest result. State any narrow allowances and why they do not conceal decision-bearing code.
