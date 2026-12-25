# AGENTS.md

## NON-NEGOTIABLE CAD RULES (READ FIRST)

1. **NEVER `Read`, `Grep`, or raw-edit `.sexp` files** with file tools, text editors, `sed`, `perl`, Python, or shell redirects — ALWAYS use `ship symbols`, `ship inspect`, `ship outline`, `ship query`, and `ship edit` over `ship-serve`.
2. **NEVER resend whole modules/files or hand-indent giant heredocs.** Formatting is automatic — compact one-liners are parsed into canonical CAD AST and auto-formatted on save. Send small, surgical one-line edits (`ship edit patch`, `replace`, `insert`, `delete`, `rewrite`, small `def add --into=...` / `def set`).
3. **NEVER use `git worktree`.** ALWAYS use native CAD workspace topics (`ship topic`, `ship diff`, `ship merge`, `ship op`).
4. **Always pass explicit `-t @<topic>`** (e.g. `-t @live`, `-t @feat/my-change`; topic is never defaulted).

This is a Ship workspace (`workspace.sexp`). See `.cursor/skills/ship/SKILL.md` and `ship skill` for full live guidance.

## Self-Discovery
- `ship --help`, `ship help <cmd>`, `ship edit --help`
- `ship syntax [section]`, `ship guide [topic]`, `ship skill [topic]`, `ship render '<form>'`

## Core Loop
- **Read**: `ship symbols apps/<name> -t @live --query=<name>`, `ship inspect 'ship:apps/<name>@live#App/main' -t @live --syntax=both --annotations=paths`, `ship outline apps/<name> -t @live`, `ship query apps/<name> @outline -t @live`
- **Topic**: `ship topic new @feat/change --from=@live --why="..."`
- **Edit (one-line surgical, auto-formatted)**: `ship edit patch apps/<name> -t @feat/change App.main --old='(old)' --new='(new)' --why="..."`, `ship edit replace`, `ship edit insert`, `ship edit delete`, `ship edit rewrite`, `ship edit def add apps/<name> -t @feat/change --into=App --form='(fn ...)' --why="..."`, `ship edit def set`
- **Verify**: `ship check apps/<name> -t @feat/change`, `ship test apps/<name> -t @feat/change --mode=both`, `ship run apps/<name> -t @feat/change`
- **Ship**: `ship diff -t @feat/change`, `ship merge @feat/change --into=@live --strategy=squash --after=delete --why="..."`, `ship fmt --mode=check .`

## Linking Ship Symbols (`ship:` URIs)
Link symbols with `ship:` URIs instead of `.sexp` line numbers:
- Format: `ship:<codebase>[:<library>]@<topic>[#<symbol>]`
- Examples: `ship:apps/<name>@live#App/main`, `ship:apps/<name>@feat/change#App/`, `ship:Std@live#Wire/Derive/flaw`
- Look up with `ship symbols [<scope>] -t @<topic> --query=<name>` and inspect with `ship inspect <uri> -t @<topic>`.
