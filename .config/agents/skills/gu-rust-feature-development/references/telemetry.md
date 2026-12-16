# Rust Metrics Export

Load this reference when adding or changing metrics, metric export, a collector endpoint, a Prometheus `/metrics` route, a ServiceMonitor, or telemetry alerts. Instrument through the OpenTelemetry metrics API; select the export transport from the workload lifecycle.

## Choose one primary transport

| Workload | Default export | Reason |
| --- | --- | --- |
| Knative request-driven service or worker | Periodic OTLP push to the configured collector | Pods can scale to zero or end before a scraper observes them. |
| Long-running Kubernetes operator, controller, or bounded single-host HTTP service | Prometheus scrape endpoint plus ServiceMonitor where Kubernetes owns the service | A stable process and endpoint are available for Prometheus scraping; bounded single-host services have no collector contract to justify OTLP. |

Publish a metric stream through one primary transport. Dual publication requires a documented operational need, distinct series/recording rules that prevent double counting, and verification in the target telemetry backend.

## Metric design

Begin with the on-call questions and instrument the answer, not every code path. Use counters for cumulative events, histograms for durations and sizes, and observable gauges for current inventory or health. Give every instrument a stable name, unit where applicable, and a description that states what it measures.

Metric attributes must be bounded, low-cardinality dimensions such as operation, route template, outcome class, or provider. Never use request IDs, tenant IDs, user IDs, raw object keys, URLs, error text, or other unbounded/sensitive values as metric attributes. Put per-request diagnosis in traces and structured logs instead.

## OTLP push for Knative services and workers

Create the OpenTelemetry `SdkMeterProvider` during process startup, before creating instruments or serving work. Configure a periodic OTLP exporter from deployment configuration, including endpoint, protocol, TLS/authentication, export interval, and timeout. Register the provider before retrieving application meters.

Keep the collector configuration outside domain code and make exporter failure behavior explicit. On graceful process shutdown, force-flush and shut down the provider within a bounded deadline. For a fatal path where preserving the final metric matters, force-flush before exit without blocking the request path indefinitely.

Test that the configured provider exports a representative counter or histogram to a test collector or exporter. Verify that Knative scale-to-zero does not become a telemetry blind spot: the process must export observations while it runs rather than relying on a later scrape.

## Prometheus scrape for long-lived or bounded services

For a Rust service whose selected transport is Prometheus scraping, add these dependencies at the current platform versions:

```toml
opentelemetry-prometheus = "0.33"
opentelemetry = { version = "0.33", features = ["metrics"] }
opentelemetry_sdk = { version = "0.33", features = ["metrics"] }
```

Create a Prometheus `Registry`, build an `opentelemetry_prometheus` exporter with that registry, and register the exporter in an `SdkMeterProvider` before constructing service instruments. Retrieve instruments through the OpenTelemetry meter API; do not hand-format process-local atomic counters as the metrics implementation. Expose the encoded registry through an Axum `/metrics` handler with the Prometheus text content type. Keep the endpoint separate from business routes and protect its network access through the Kubernetes service and cluster policy when deployed there.

Package the operator with a Kubernetes `Service` using a named metrics port and a Prometheus `ServiceMonitor` selecting that service. Set the scrape interval and timeout deliberately: timeout must be below the interval, and both must fit the operator’s collection and alerting needs. Add a PrometheusRule for each page-worthy symptom with a justified duration, severity, and runbook reference.

Test the handler’s status, content type, and representative metric families, including the bounded outcome attributes required by the service contract. Render the Helm chart and verify the Service port, ServiceMonitor selector, path, interval, and timeout all match the running operator. For a bounded single-host service without a ServiceMonitor, record the local scrape command and the network boundary that protects the endpoint.

## Completion evidence

Report the on-call questions, added instruments and bounded attributes, selected transport and reason, exporter or scraper configuration, and observed output. For alert changes, report the PrometheusRule and the test or controlled trigger used to verify it.
