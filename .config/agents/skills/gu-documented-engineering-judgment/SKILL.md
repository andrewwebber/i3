---
name: gu-documented-engineering-judgment
description: Make and document conservative technical decisions when a requested outcome is clear but implementation constraints are incomplete. Use for underspecified engineering requests, consequential implementation defaults, or decisions about durability, consistency, security, public contracts, and deployment scope.
---

# Documented Engineering Judgment

Use this workflow when a requester has delegated the technical mechanism. The objective is to preserve the requested outcome with the simplest safe, reversible design—not to obtain technical answers the requester cannot reasonably provide.

## 1. Separate intent from mechanism

Before planning or editing, inspect the request, repository instructions, existing contracts, architecture, tests, and deployment configuration. Write down:

- the requested outcome and observable success condition;
- the invariant or failure that must not occur;
- the material unknowns; and
- the current system constraints and conventions.

Classify every material unknown:

- **Product ambiguity** changes user-visible meaning, legal/commercial policy, authorization, pricing, retention, or the definition of success. Ask the requester a focused question before deciding.
- **Engineering ambiguity** concerns an implementation mechanism that can preserve the stated outcome. Decide it and record the assumption when consequential.

Do not turn routine framework, module, test, or configuration choices into requester questions. Do not decide product semantics disguised as implementation details.

## 2. Choose a conservative default

For each engineering decision, compare only the plausible alternatives required by the request. Choose the narrowest design that:

1. preserves stated invariants under expected failure and concurrency conditions;
2. avoids irreversible public, persisted, security, and operational commitments unless the request requires them;
3. fits existing architecture and operational constraints; and
4. leaves a clear migration seam when broader scale or semantics become necessary.

Prefer explicit, bounded scope over an implied guarantee the selected system cannot provide. Preserve data and correctness before convenience. Avoid speculative infrastructure, abstraction, and configurability that do not serve the stated outcome.

Name a concrete revisit trigger: a new deployment topology, scale boundary, public contract, compliance need, or business rule that would invalidate the current choice.

## 3. Decide before blocking

A dependency or framework trade-off is normally an engineering ambiguity, not a capability failure. Do not replace a requested outcome with the strongest imaginable guarantee merely because that guarantee is easier to reason about.

For each consequential uncertainty, use this bounded decision ladder before recording a blocker:

1. Name the requested observable outcome and the concrete invariant it protects.
2. Separate that invariant from stronger guarantees inferred during investigation.
3. Inspect the repository's existing composition, migration, recovery, and test conventions.
4. When local facts are insufficient, run one smallest bounded investigation that can distinguish the applicable convention or constraint; do not repeat that investigation after it leaves the same acceptance condition unresolved.
5. Select the narrowest reversible mechanism supported by the resulting evidence that preserves the invariant in the project's stated operating scope.
6. Bind the choice to its serving/exposure boundary, tests, a decision record, and a concrete revisit trigger.
7. Escalate when the observed source conflict, unavailable prerequisite, preserved-behavior change, or irreversible public, durable, or security choice cannot be resolved within delegated authority. An unavailable runtime, credential, provisioned dependency, or required service may be escalated with the strongest available evidence; do not invent unsafe alternatives merely to avoid escalation.

A bounded risk record is accountable engineering evidence, not a waiver. It may describe what the selected mechanism does not establish, but it cannot claim omitted required behavior is complete. If the invariant cannot be preserved, retain the evidence and escalate; otherwise implement the decision rather than repeatedly investigating it.

## 4. Record material decisions

Before implementing a consequential decision, inspect the repository for an existing decision-record or ADR convention and use it. If none exists, create a concise Markdown decision record under `docs/decisions/`.

Use a formal ADR for a decision that is difficult to reverse, surprising without context, and the result of a real trade-off. Use a smaller decision record for a consequential local assumption. Do not document routine code choices that the code and tests make obvious.

A decision record must contain:

```markdown
# Decision: <short outcome-oriented title>

## Context
<Requested outcome, constraints, and material unknowns.>

## Decision
<Chosen scope and mechanism.>

## Assumptions
<Engineering assumptions; identify any deliberately excluded guarantee.>

## Alternatives considered
<Plausible options and the reason each was rejected or deferred.>

## Consequences
<Correctness, operational, migration, and maintenance effects.>

## Revisit when
<Concrete trigger that invalidates this decision.>

## Verification
<Tests, runtime checks, or review evidence that demonstrate the decision holds.>
```

Make the record match the implementation. A documented limitation must be enforced by configuration, deployment constraints, or an explicit non-goal; it is not permission to leave an invariant ambiguous.

## 5. Turn the decision into executable evidence

Derive tests and verification from the decision rather than only from the happy path. Cover the claimed invariant, relevant failures, concurrency and recovery boundaries, and the stated scope limitation where testable.

For a non-trivial decision, create a smallest reviewable artifact containing the decision record or summary, its contract, relevant configuration, and planned tests. Ask a fresh-context reviewer to find ways the artifact can violate its contract. Give the reviewer the artifact and contract, not the author's conclusion or reasoning.

Use an adversarial prompt such as:

```text
Find faults in this artifact. Assume its author is overconfident.
Look for unstated assumptions, contract violations, failure and recovery gaps,
hidden shared state, unsafe scope claims, and a simpler design that preserves
the contract. Report concrete issues only.

ARTIFACT: <decision record, relevant configuration, and planned tests>
CONTRACT: <requested outcome, invariants, and stated scope>
```

Re-read every finding against the artifact. Classify it as a contract gap, actionable issue, accepted trade-off, or noise. Revise and repeat only while changes materially improve the decision; after three substantive cycles, escalate unresolved conflict rather than continuing indefinitely.

## 6. Commit when requested

When the requested work includes creating a Git commit, load [`../gu-change-request/references/conventional-commits.md`](../gu-change-request/references/conventional-commits.md) after verification and follow it before committing.

## 7. Complete with accountable evidence

Before reporting completion, provide:

- the requested outcome and the engineering assumption made on the requester's behalf;
- the decision-record or ADR path when one was required;
- the rejected/deferred alternative and why it was not selected;
- the invariant and scope demonstrated by tests or runtime checks;
- the revisit trigger; and
- any product ambiguity still requiring a requester decision.

A decision is complete when a future engineer can tell what was promised, what was deliberately not promised, why the trade-off was made, and how to verify that the implementation still honors it.
