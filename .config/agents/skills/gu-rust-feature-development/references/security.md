# Rust Security Boundaries

Load this reference when a Rust feature changes a trust boundary or public operational surface. Also load the installed `security-and-hardening` skill: it is authoritative for the applicable OWASP, STRIDE, dependency, privacy, and hardening branches. Use this reference to apply those requirements to a Rust/Axum service without copying framework-specific controls from another stack.

## Model the attack surface before design

Write a compact threat artifact before editing:

```markdown
## Trust boundaries
- <untrusted source> -> <Rust adapter/handler>

## Assets and invariants
- <asset or invariant an attacker must not violate>

## Abuse cases
- <misuse, failure, or attacker scenario>
```

Treat values as untrusted according to who wrote them, not the channel that delivered them. HTTP requests, headers, files, environment/configuration mounted by another system, message payloads, URLs, webhook data, and external-service responses are all possible trust boundaries.

Name the assets and invariants that matter, then apply STRIDE proportionately: spoofing, tampering, repudiation, information disclosure, denial of service, and elevation of privilege. Convert the realistic abuse cases into tests or explicit deployment/configuration constraints.

## Secure Rust service boundaries

At an Axum handler or other adapter boundary, parse untrusted input into typed, allowlisted domain input before application or domain behavior sees it. Decide and enforce request/body size, field length, format, enum, pagination, timeout, and rate limits appropriate to the endpoint. Map malformed input and policy rejection to stable client errors without exposing internal errors, filesystem paths, credentials, dependency details, or stack traces.

Authorize the action against the specific resource at the application boundary; authentication alone is not authorization. Keep authorization decisions explicit and test both an allowed actor and a denied actor where applicable.

When a feature reads, writes, deletes, or derives a filesystem/object-store path, identify who controls every path component. Resolve links and enforce an allowlisted root, minimum depth, and ownership evidence before destructive operations. Preserve the requested file/data invariant under concurrent access and failure; do not make an unsafe path appear safe through a format check alone.

For user-influenced outbound URLs, apply the `security-and-hardening` SSRF branch before calling `reqwest`: allowlist scheme/host, reject private and reserved addresses for every resolution result, and restrict redirects. For every external client, set timeouts, bound retries, validate response shape, and keep credentials out of errors and telemetry.

Keep secrets in runtime secret sources, not source code, manifests, event payloads, logs, span attributes, or metrics labels. Minimize sensitive data collection and document retention/deletion behavior when personal data is introduced.

## Pentester review

For a changed public boundary, authentication/authorization behavior, file/path operation, external integration, sensitive-data flow, or privilege/deployment change, ask a fresh-context reviewer to attack the smallest reviewable artifact before completion. Include the threat artifact, relevant configuration, changed boundary/diff, and planned tests. Provide the contract, not the author’s conclusion.

Use this prompt:

```text
Act as a pentester. Find concrete ways an attacker or unreliable dependency
could violate this contract. Focus on trust boundaries, authorization,
tampering, information disclosure, denial of service, filesystem/path safety,
SSRF, dependency risk, and unsafe operational assumptions. Report exploitable
or materially unsafe gaps only; do not approve the design.

ARTIFACT: <threat artifact, relevant configuration, diff, and planned tests>
CONTRACT: <feature behavior, security invariants, and stated scope>
```

Re-read every finding against the artifact and classify it as a contract gap, actionable issue, accepted trade-off, or noise. A reviewer does not replace executable verification or the primary agent’s responsibility for the design.

## Completion evidence

Before completion, report the trust boundaries, relevant abuse cases, selected controls, tests/run-time checks, and pentester findings with their disposition. Run the repository’s dependency audit and preserve its authoritative lockfile whenever dependencies or package/install behavior changed. State which OWASP/security branches were not applicable and why.
