# Local-Reproducible Rust Quality Automation

Load this reference when defining or changing a Rust project’s quality commands, coverage collection, dependency audit, or CI pipeline. The local command contract is the source of truth: CI prepares its environment and invokes the same project command rather than reproducing Rust quality logic in pipeline YAML.

## Local command contract

Use a `Makefile` for a Rust service unless the repository already has an established equivalent task runner. Keep the commands developers need to reproduce CI failures locally in that task file.

Provide focused targets with clear responsibility:

- `make audit` runs `cargo audit` and writes any required audit artifact.
- `make build` runs static quality gates, including audit and Clippy with warnings denied for the intended workspace/features/tests.
- `make test` runs the normal test suite.
- `make lint-docs` fails missing decision-bearing private-item Rustdoc with `clippy::missing_docs_in_private_items`.
- `make docs` generates Rustdoc with `--document-private-items` and warnings denied.
- `make doctest` runs `cargo test --doc` separately from documentation generation.
- `make coverage` runs the coverage-enabled suite with `cargo-nextest` and writes machine-readable and human-readable coverage reports.
- `make ci` composes the required local gates in CI order when the project benefits from a single entry point.

A target may call another target; keep its prerequisite order explicit. Do not create CI-only quality commands that a developer cannot run locally.

## Dependency audit

Run `cargo audit` as part of the build-quality path, not as an optional release-only check. First inspect the active dependency path, target/features, and compatible update options; evaluate an update in an isolated workspace before changing the real lockfile. Keep any accepted advisory disposition in the repository’s Cargo-audit configuration, never as an unrecorded command-line `--ignore`. Each disposition needs a comment that identifies the advisory, active dependency path/target, why a compatible remediation is unavailable or rejected, the bounded exposure and compensating controls, and the condition that triggers review or removal. Re-run audit and the relevant quality/API evidence after adding it. Keep dispositions narrow and remove them when an acceptable remediation is available.

## Coverage with cargo-nextest

Use `cargo-nextest` for coverage execution. Instrument the test build with Rust coverage flags, set `LLVM_PROFILE_FILE` to produce per-process raw profiles, then generate repository-selected coverage artifacts from those profiles.

Publish both:

- a machine-readable report suitable for CI coverage ingestion, such as Cobertura or LCOV; and
- a human-readable report suitable for local inspection.

Exclude generated and build-output paths from source coverage. Clean up raw profiles after report generation. Preserve the repository’s existing coverage scope and threshold; establish a threshold only through a reviewed quality-bar decision.

## Thin CI pipeline

CI owns only environment bootstrap and artifact publication:

1. select the pinned build image and install or expose the required tools;
2. configure authenticated dependency access and fetch locked dependencies;
3. start the required real test services, such as a database, NATS, or an event store;
4. invoke the canonical Make target, such as `make ci` or `make build test coverage`; and
5. publish the reports and release artifacts that the local command produced.

Keep test-service versions, connection settings, and required environment variables visible in CI and reproducible locally. A failing CI quality step must identify the equivalent local command and service setup.

## Container delivery

Build production Rust service images from `scratch` by default. Compile the service as a static release binary for the intended target before the container build; a scratch runtime has no package manager, shell, dynamic linker, or base-image libraries to supply missing dependencies.

Keep the delivery path explicit in the `Makefile`:

1. `make release` produces the target-specific, optimized static binary.
2. `make docker-image` depends on `release`, builds the image from that artifact, and runs the required image scan.
3. `make docker-push` depends on the scanned image target.

The Dockerfile’s final stage copies only the release binary and runtime files the binary actually needs. Add a CA certificate bundle through a small builder stage when the service makes outbound TLS connections. Run with a numeric non-root `USER`, expose only the service port, and use an absolute-path exec-form `ENTRYPOINT`.

Keep the build context deliberate with `.dockerignore`; do not send debug targets, dependency caches, coverage profiles, or unrelated source artifacts to the image build. CI invokes the Make delivery target after quality gates and publishes or pushes the resulting image; it does not reconstruct Docker build, tagging, or scanning logic in pipeline YAML. A non-scratch runtime image is an explicit exception requiring a documented runtime dependency and verification of its security and operational trade-off.

## Incremental changes

When a feature alters a test dependency, coverage tool, audit policy, workspace feature, or CI service, change the local command first and have CI call it. Verify the affected command locally with the same dependency version and configuration where feasible. Treat a pipeline-only workaround as a blocker to resolve, not a completed change.

## Completion evidence

Report the focused test command, the canonical quality command, coverage/audit result, and any unavailable external service. If CI configuration changed, report the exact Make target it invokes and the artifact paths it publishes.
