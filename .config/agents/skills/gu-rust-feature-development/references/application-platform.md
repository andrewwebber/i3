# Default Rust Service Platform

Load this reference when creating a Rust HTTP service or changing its composition root, router, observability, outbound HTTP, runtime configuration, allocator, or Kubernetes deployment. This is the company default platform, not an instruction to rewrite unrelated existing code. For an existing service, apply it at the changed seam and plan broad migrations as separate reviewed work.

## Default boundaries

Use Axum for new HTTP services. Keep the binary thin: initialize process-level runtime concerns, construct the application, bind the listener, and arrange graceful shutdown. Keep service composition in one application/composition root that validates configuration, constructs infrastructure clients, wires dependencies, and returns the `Router` or application without binding its production socket.

Keep handlers as transport adapters. They authenticate and validate requests, invoke application or domain behavior, and map explicit errors to protocol responses. Route writes through commands and route reads through projections for CQRS business behavior. Apply cross-cutting HTTP behavior—request identity, tracing, authentication, timeouts, and rate limiting—at explicit router or route boundaries.

## Observability

Use `tracing` for structured logs and spans. Initialize OpenTelemetry before startup work, attach service identity and deployment resource attributes, export traces through the configured provider, and arrange context propagation across inbound and outbound boundaries.

Name spans after the operation they describe and attach safe identifiers needed to correlate a request, command, event, and outbound call. Keep secrets, credentials, tokens, raw payment data, and directly identifying data out of logs, span attributes, metrics labels, and event payloads. Treat telemetry initialization failure according to the service’s operational requirements; do not silently disable required telemetry.

For metrics transport, collector configuration, Prometheus endpoints, ServiceMonitors, or telemetry alerts, load [`telemetry.md`](telemetry.md). Knative services and workers push metrics through OTLP; long-lived Kubernetes operators expose Prometheus metrics for scraping unless a documented exception applies.

## Outbound HTTP

Use `reqwest` for outbound HTTP. Construct a configured, reusable client in the composition root and inject it into the service that owns the integration. Before adding or changing a client, explicitly decide:

- connection, request, and idle timeouts;
- TLS, proxy, and certificate requirements;
- which failures are retryable, the retry bound, and idempotency protection;
- status-code and response-body error mapping; and
- tracing and correlation-header propagation.

Keep remote protocol details at the integration boundary. Translate them into typed application errors rather than leaking `reqwest` errors into domain decisions.

## Allocation

Use `tikv-jemallocator` only when production workload evidence and supported-platform behavior justify a process-wide allocator. Record the measured allocation, latency, or memory objective; validate it in the target deployment environment; and retain the system allocator when the evidence does not show a meaningful benefit. Treat allocator selection as process configuration, not business behavior.

## Kubernetes and Knative deployment

Deploy Rust HTTP services to Kubernetes. Use a Knative `Service` as the default deployment model; it is the expected fit for ordinary request-driven services. Use another Kubernetes workload only for a documented operational requirement that Knative cannot satisfy, such as a node-bound, privileged, or persistent-local-storage workload.

Design Knative services for horizontal scale:

- Keep request handling stateless. Do not make correctness depend on process memory, local files, a pod identity, or a fixed replica count.
- Put durable business state in the CQRS event store and projections, using the established NATS or PostgreSQL backing service. Keep event and projection concurrency, replay, and idempotency safe across multiple instances. A documented bounded single-host deployment may instead use `cqrs-es` with `sqlite-es`; load [`../../gu-event-sourced-ddd/references/sqlite-event-store.md`](../../gu-event-sourced-ddd/references/sqlite-event-store.md), keep the database file local to that host, and do not claim replica or multi-host coordination.
- Use shared KV/object storage only for the purpose it serves. Request object storage when durable blobs or large immutable artifacts are required; store opaque object references in domain facts rather than embedding the blobs.
- Use shared infrastructure for operational controls that span instances, including rate limits, locks, and deduplication.
- Choose Knative concurrency and minimum scale from measured latency, startup, availability, and dependency constraints. Record a non-default scaling setting and its evidence.

Package deployable services as Helm application charts. A chart must declare the immutable image reference, resource requests and limits, a least-privilege service account, non-secret configuration, and the deployment-specific scaling settings. Use ConfigMaps for non-secret configuration and reference externally managed Kubernetes Secrets for credentials and key material. Never put real secrets, private keys, tokens, passwords, or directly identifying data in chart values, ConfigMaps, templates, or rendered manifests.

For a chart change, render and validate the chart before deployment. Verify the rendered workload has the intended image, non-root runtime identity, resources, service account, configuration references, and Knative scaling behavior. Test an application instance through its public endpoint with the real backing services when the change affects startup, configuration, state, or request handling.

## Configuration and incremental changes

Separate deployment/runtime configuration from business configuration. Deployment configuration provides clients, credentials, endpoints, telemetry exporters, and resource limits. A setting that is authorized, historically meaningful, or queried as business state belongs in the CQRS model.

Before changing an existing service, trace the affected route, command/query boundary, configuration source, client lifecycle, instrumentation, tests, and consumers. Preserve working conventions outside that path. When the default platform conflicts with the existing design, either make a focused compatible change or create a separately reviewed migration plan; do not hide a platform migration inside an incremental feature request.

## Completion evidence

For a changed service boundary, demonstrate that the application can be constructed with validated configuration, that the affected route or integration works through its public boundary, and that tracing/telemetry behavior preserves required correlation without exposing sensitive data. Report any deliberate platform exception, its reason, and its verification evidence.

For a new HTTP service, include this delivery-evidence table in the review handoff. A required row without evidence leaves the service unverified.

| Requirement | Required evidence or exception |
| --- | --- |
| Crate policy and architecture documentation | The crate/workspace lint policy and the command showing it applied; public Rustdoc plus generated private-item Rustdoc, private-item documentation lint, and doctest result where applicable. |
| Production image | Static `scratch` image build and scan output, or the documented runtime dependency and verified security/operational trade-off for a non-scratch exception. |
| Telemetry | The on-call questions, configured tracing/OTel and metrics behavior, and observed output proving safe request correlation. |
| Helm delivery | `helm lint` and rendered-manifest validation proving the image, non-root identity, resources, service account, configuration, and scaling settings. |
| Persistence and scaling | Evidence that the state boundary preserves its invariant at the chart's configured scale, or a documented bounded deployment exception. |
| Packaged public boundary | A command and output exercising the deployed/package API boundary with its real required backing services. |
