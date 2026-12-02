# Working on this repository

This repo ships agent skills. The product is the text and tools under `skills/`.

- `skills/<name>/SKILL.md` stays short. Detail goes in `references/`.
- Frontmatter uses only `name`, `description` and `license`, so the same file works in Claude Code, claude.ai and Codex.
- Rule IDs (`SL-`, `CL-`, `PL-`) are shared by the catalog, the linter and the audit. Change them together and never reuse one.
- No dependencies in `bin/` or `scripts/`. Node 18 or later.
- The kit is Luau with `--!strict`, no frameworks, no literal style values outside `Theme.luau`.
- `examples/slop-vs-fixed/before.client.luau` is bad on purpose. Do not fix it.
- Keep versions equal in `package.json` and `.claude-plugin/plugin.json`.
- Do not claim anything was tested unless it was. Record untested areas in `CHANGELOG.md`.
