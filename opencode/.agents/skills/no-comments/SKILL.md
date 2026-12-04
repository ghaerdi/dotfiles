---
name: no-comments
description: "Use to delete comments that restate the code."
version: 1.0.0
author: Lucy
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: ["comments", "cleanup", "code-quality"]
    category: code-quality
---

# No comments

The default state of a line of code is no comment. A comment is a claim that the code cannot
carry the information itself. Most claims are false.

## Kill on sight

- The comment restates the line: `// increment i`, `// return the user`, `// set loading to true`.
- The comment narrates the change: `// added null check`, `// fix for bug 412`, `// new`.
- The comment marks a section that a function boundary should mark: `// validation`, `// helpers`.
- The comment explains a name that should be renamed instead.
- `// TODO` with no owner and no trigger. A TODO without a condition is a lie about intent.
- JSDoc that repeats the signature: `@param name The name`.

## Keep, and make it earn its place

A comment survives only if it states something the code cannot show:

- **Why, not what.** A non-obvious trade-off, an ordering that looks wrong but is required.
- **A constraint from outside the repo.** An API quirk, a vendor bug, a legal or hardware limit.
- **A known limit with its trigger.** Use exactly this form: `shortcut: <the limit>, <when to upgrade>`.

Constraint comments that say "do not remove", "do not change this wording" or "ask X before
changing" are load-bearing. Never delete one to make a diff look cleaner.

## Encode before you keep

Before accepting a comment as the only carrier of a rule, look for something that fails when
the rule breaks:

1. A type that makes the wrong value unrepresentable.
2. A test that fails when the behavior changes.
3. A lint rule or CI check.
4. A named constant or function that says it in the code.

If one of those is cheap, add it and delete the comment. If the constraint genuinely cannot be
encoded (a vendor's bug, a person's decision), keep the comment and say why in it.

## Report

For each file: comments deleted, comments kept with the reason, constraints encoded and how.
If a comment revealed a real bug, that is a finding, not a comment to keep.
