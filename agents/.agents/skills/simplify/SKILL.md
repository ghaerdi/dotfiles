---
name: simplify
description: "Use before a PR to shrink and clean the diff."
version: 1.0.0
author: Lucy
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: ["code-quality", "simplify", "pre-commit"]
    category: code-quality
---

# Simplify

One command that runs the quality chain over a change, in a fixed order, and stops when the
change is minimal, correct and readable. Use it before opening or merging a PR.

## Order (do not reorder)

1. **thermo-nuclear-review** — structure first. Look for the code-judo move: a restructuring
   that deletes a layer, collapses an abstraction, or turns a special case into data. Ambition
   belongs here, before anything is polished.
2. **ponytail-review** — correctness, safety, load, tests, lean. Findings here outrank every
   style concern from step 1. A smaller design that breaks a caller is not a win.
3. **typescript-best-practices** — only if the diff touches `.ts` or `.tsx`. Types are how the
   simplification stays true later.
4. **no-comments** — delete narration, keep constraints, encode what can be encoded.
5. **unslop** — only the prose: PR body, commit message, any doc the change touched.

## Rules

- Behavior-preserving only. If a simplification needs a behavior change, stop, write the
  proposal in one paragraph, and hand it to the human. Do not ship it inside a cleanup.
- Every accepted finding gets the smallest fix that removes the cause. Never a guard bolted on
  the symptom.
- Delete before you add. If the diff grows while simplifying, something went wrong.
- One pass is not the answer. LLMs are non-deterministic: a second pass over the same diff
  finds simplifications the first pass missed. Run pass 2 when pass 1 produced three or more
  findings, or when the diff shrank. Stop when a pass produces nothing in `must fix` and
  nothing in `delete` / `reuse`.
- Report what you skipped. A cleanup that hides a known limit is worse than no cleanup.

## Exit criterion

The change is done when a second pass finds: no must-fix, no dead code, no unused option, no
duplicated helper, no comment that restates code, and no new dependency. Anything left goes in
the report as an explicit open item, not as silence.
