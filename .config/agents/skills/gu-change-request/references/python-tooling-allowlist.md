# Allowed inherited Python tooling

This allowlist is the sole exception to the change-request skill's Python-free project constraint. It permits an agent to preserve an existing external tool; it does not approve Python application code, project-authored scripts, package dependencies, build steps, test runners, or runtime dependencies.

| Tool | Permitted existing use | Boundary |
| --- | --- | --- |
| `yq` | YAML editing from existing Makefiles and CI release/package targets | The command is invoked as `yq`; its implementation may be Python-backed. Do not add direct `python` invocations, Python packages, or new `yq` uses without separate approval. |

When an existing Python dependency is encountered, compare its executable and use against this table. Preserve an allowlisted use without asking for an unrelated migration. Treat every other Python dependency as a conflict: identify it and ask how to resolve it before editing.
