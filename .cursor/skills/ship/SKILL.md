---
name: ship
description: Self-describing Ship compiler entrypoint (`ship skill`, `ship --help`, `ship book`). Use whenever reading, searching, creating topics, editing, testing, or linking Ship code.
---

# Ship

## Non-Negotiable CAD Rules

1. **NEVER `Read`, `Grep`, or raw-edit `.sexp` files.** Always use `ship symbols`, `ship inspect`, `ship outline`, `ship query`, and `ship edit` with explicit `-t @<topic>`.
2. **NEVER resend whole modules or hand-indent giant heredocs.** Formatting is automatic on save — send surgical one-line edits or `ship edit apply --batch=@/tmp/batch.sexp`.
3. **NEVER use `git worktree`.** Use native CAD topics (`ship topic`, `ship diff`, `ship merge`, `ship op log|undo`).
4. **Contract-First on One `@topic`:** Seal `(contract ...)` + `(#todo "...")` stubs on one `@topic`, verify with `ship check -t @<topic>`, and list stubs with `ship query <scope> @todos -t @<topic>`.

## Live Sources of Truth (Run Instead of Guessing)

```sh
ship --help                     # all commands (`ship help <cmd> [subcmd]`)
ship book search <terms>        # search The Ship Book offline (`ship book list`, `ship book read <slug>`)
ship query --help               # live AST query operators derived from Std.Query.Schema
ship edit --help                # all edit subcommands (`ship help edit apply`)
ship render '<form>'            # preview Surface <-> Tree syntax
ship skill emit --check         # verify SKILL.md matches compiler (--write to sync)
```