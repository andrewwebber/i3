---
name: coach-to-coach-handoff
description: Create the bounded Coach continuity artifact for a Factory post-delivery review when a later fresh Coach must reconcile prior strategy and evidence.
---

# Coach-to-Coach Handoff

Use this skill only when the Factory host instructs a post-delivery Coach to write `.agent/coach-to-coach-handoff.json`.

1. Read the host-supplied accepted contract, implementation transcript, prior Coach handoff when present, and any Judge finding. Reconcile them before writing.
2. Write only `.agent/coach-to-coach-handoff.json` as compact JSON conforming to the host-supplied schema. It is a candidate until the host validates and ingests it.
3. Record compact, evidence-backed context for a fresh independent Coach:
   - established facts and unresolved acceptance conditions;
   - prior recovery's intended and observed result;
   - open constraints, risks, and the next Coach's focus;
   - cited immutable transcript basenames and event indexes.
4. Reference host-supplied artifact names and evidence; do not duplicate contracts, transcripts, recommendations, or host facts already available by reference.
5. Keep the next Coach independent: distinguish observed facts from recommendations and never treat this handoff as approval, an exception, or recovery authorization.

Completion: the candidate is valid JSON at the declared path, cites only host-supplied immutable evidence, contains no secret material, and gives a fresh Coach enough context to affirm, revise, or reject the preceding strategy.
