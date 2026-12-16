---
name: gu-change-request
description: Handle feature requests and incremental changes, including stack restrictions and implementation workflow selection.
---

# Change Request

## Select the stack before editing

Inspect the request, project instructions, existing code, dependencies, scripts, and verification commands. Use Rust or TypeScript for application code; prefer tests in the application's language. For supporting scripts, choose fish or bash based on clarity, maintainability, and the project's available tooling; use a Makefile where it provides a useful entry point or composes steps.

The project must not require or depend on Python, including for builds, tests, scripts, or runtime, except for existing external tools explicitly listed in [`references/python-tooling-allowlist.md`](references/python-tooling-allowlist.md). Check direct and transitive tooling and dependency requirements as well as project-authored files. Preserve an allowlisted existing tool without an unrelated migration. If any other existing project, request, or required tooling conflicts with this restriction, identify the conflict and ask how to resolve it before editing; do not silently migrate unrelated functionality or claim compliance.

## Route the implementation

For a Rust backend feature request or incremental Rust backend change, load [`gu-rust-feature-development`](../gu-rust-feature-development/SKILL.md) and follow its workflow. Record the request's expected behavior and verification evidence there. For other changes, select the applicable implementation skills.

## Verify the stack

After implementation, inspect the changed files, dependency manifests and lockfiles, build and test commands, and required tooling for Python requirements. Run the relevant project checks and report the evidence, including any dependency or tooling requirements that could not be verified.

## Commit when requested

When the requested work includes creating a Git commit, load [`references/conventional-commits.md`](references/conventional-commits.md) after verification and follow it before committing.
