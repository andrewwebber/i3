# Conventional Commits

Use this reference whenever the requested work includes creating a Git commit.

## Prepare the commit

1. Inspect `git status` and the staged diff. Stage only files that implement the requested change; leave unrelated or pre-existing work untouched.
2. Keep each commit to one independently reviewable purpose. Split unrelated changes before committing.
3. Select the Conventional Commits type that best describes that purpose:
   - `feat` for a user-facing capability;
   - `fix` for a defect correction;
   - `docs` for documentation or skill guidance only;
   - `test` for tests only;
   - `refactor` for behavior-preserving restructuring;
   - `perf` for performance improvement;
   - `build` for build system or dependency changes;
   - `ci` for continuous-integration changes; and
   - `chore` for maintenance that fits no other type.

## Write the message

Use this header:

```text
<type>[optional scope][!]: <imperative summary>
```

Write a concise, lowercase imperative summary without a trailing period. Use a scope only when it makes the affected subsystem clearer. For a breaking change, add `!` after the type or scope and include a `BREAKING CHANGE: <impact and migration>` footer. Add a body when it explains why the change was necessary or records material compatibility consequences.

Examples:

```text
feat(factory): persist checkpoint artifacts
fix(store): reject invalid event sequence
docs(skills): require conventional commit messages
refactor(domain)!: replace legacy command identifiers

BREAKING CHANGE: clients must send the new identifier format.
```

## Verify

Before finalizing, compare the commit subject and staged diff. They must describe the same single purpose and the subject must match the required header. Report the resulting commit hash and message with the work summary.
