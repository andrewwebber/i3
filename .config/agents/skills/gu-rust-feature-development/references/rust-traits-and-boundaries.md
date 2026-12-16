# Rust Traits and Module Boundaries

Load this reference when designing a Rust module, crate, public interface, or adapter boundary, or when deciding whether a dependency remains concrete, uses a trait bound, or uses dynamic dispatch. A trait is a behavioral contract and a constraint language; it is not synonymous with dynamic dispatch.

## Start from ownership and capability

Keep pure domain decisions concrete and deterministic. Introduce a trait when stable policy needs a capability supplied by an adapter, a crate boundary needs a contract, or a deterministic behavioral test needs a faithful substitute. Examples include persistence, external clients, time, identity generation, object storage, and effect dispatch.

Place the capability trait with the consumer of the capability. The application/domain crate defines the behavior and typed errors it needs; the infrastructure crate implements that trait; the composition root wires the implementation. Do not make domain policy import an infrastructure-defined repository or SDK trait.

Name traits after capabilities and expose only operations the consumer needs:

```rust
pub trait FishNameAllocationStore {
    fn allocate(&self) -> Result<FishName, AllocationError>;
}
```

Avoid storage-shaped, catch-all CRUD traits and traits that merely duplicate one local type’s methods. A trait earns its complexity when it hides an adapter behind a meaningful policy boundary, not when it adds an `Impl` suffix.

## Prefer static dispatch when runtime erasure is unnecessary

A generic trait bound is a normal, idiomatic Rust dependency boundary:

```rust
pub struct FishNameService<S> {
    store: S,
}

impl<S> FishNameService<S>
where
    S: FishNameAllocationStore,
{
    pub fn allocate(&self) -> Result<FishName, AllocationError> {
        self.store.allocate()
    }
}
```

Use generic parameters, `impl Trait`, and `where` clauses by default when the concrete implementation is known at compile time. They communicate constraints, support deterministic in-memory test adapters, and preserve static dispatch. Traits are valuable even when no `dyn Trait` appears anywhere.

Use `dyn Trait` only when runtime type erasure serves the composition: heterogeneous implementations in one collection, runtime adapter selection, plugin-like behavior, or avoiding generic parameters through an application/router state graph. If using dynamic dispatch, require object safety, decide ownership/lifetime and `Send`/`Sync` needs deliberately, and keep the erased boundary near composition.

Do not introduce `Arc<dyn Trait>` merely because a dependency is testable. Do not carry a generic parameter through unrelated layers merely to avoid a justified runtime-erased composition boundary.

## Use bounds to state real constraints

Trait bounds are part of the contract. Express what a function, type, or implementation actually requires:

```rust
pub fn encode<T>(value: &T) -> Result<Vec<u8>, EncodeError>
where
    T: serde::Serialize,
{
    // ...
}
```

Add bounds such as `Send`, `Sync`, `Clone`, `Debug`, `'static`, or serialization traits only when the API genuinely needs them. Every unnecessary bound narrows valid implementations and becomes public coupling.

Prefer a standard-library or established ecosystem trait when its semantics exactly match the needed capability (`Read`, `Write`, `Iterator`, `AsRef`, `Borrow`, `From`, `TryFrom`, `Display`, `Error`). Define a domain trait when the contract is business/application specific rather than merely a conversion or byte-stream operation.

Use associated types when they make a capability’s related type part of its contract without adding an unrelated generic parameter. Keep associated types and methods minimal; a public trait is a compatibility surface for both callers and implementers.

## Design for crate and test seams

For a cross-crate capability, expose domain values and typed errors rather than transport, SQL, SDK, or storage protocol details. Keep the trait small enough that an in-memory or controlled failure adapter can model its observable behavior.

Traits expand the available test layers; they do not replace them:

- Unit-test policy with a deterministic in-memory or failure-injecting implementation, so tests can exercise exhaustion, conflict, retry, clock advance, external failure, and recovery without a real dependency.
- Run a shared behavioral contract suite against every meaningful implementation. The contract asserts observable capability behavior, while each adapter retains its own integration tests.
- Run application/integration tests with the real production adapter to prove protocol, persistence, serialization, concurrency, configuration, and lifecycle behavior at the actual boundary.
- Keep direct command/event/replay tests for pure CQRS aggregate decisions. Introduce traits around aggregate boundaries—event persistence, projections, object storage, external effects, clocks, or integrations—not inside a deterministic aggregate merely to imitate dependency injection.

Write behavioral assertions, not only interaction assertions. A trait does not prove that a production implementation is correct, and a mock that only proves a method was called does not prove that the capability’s invariant holds.

## Public-trait decisions

Before publishing a trait across crates, identify its intended implementers, the compatibility commitment to them, object-safety requirements if dynamic use is anticipated, and the test adapter(s) that demonstrate its contract. Use a sealed trait only when external implementation is not part of the intended extension model. Document a public trait and its semantic obligations; method signatures alone rarely convey retry, ordering, ownership, consistency, or error guarantees.

## Completion evidence

Report the boundary owner, capability contract, selected dispatch mode and reason, required bounds, production adapter, and test adapter. Demonstrate that the test adapter exercises a meaningful behavior and that the production adapter passes its boundary/integration tests. For a public trait, report its documentation and compatibility decision.
