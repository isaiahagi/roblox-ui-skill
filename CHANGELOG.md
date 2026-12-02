# Changelog

## 0.2.0

Not yet run: the linter, runtime audit, UI kit, examples, plugin manifests and installer have not been executed or tested in Studio.

### Added
- Six-gate workflow with hard budgets and instant fails.
- Anti-slop catalog with rule IDs (visual, code and process).
- References: art direction, visual system, layout, input and accessibility, motion, components, screen blueprints, architecture, performance, debugging, Studio MCP, engine API notes.
- Eight genre style guides.
- `slop-lint` static linter and `audit-ui.luau` runtime audit.
- Luau UI kit and templates (design brief, report, project rules).
- `roblox-ui-review` skill with a scoring rubric.
- Codex `agents/openai.yaml` metadata.
- Claude Code plugin and marketplace manifests, and a critic subagent.
- Shop demo and before/after examples.

### Changed
- Skills moved to `skills/<name>/`.
- Installer installs both skills, supports `--all` and `--project`, and backs up instead of deleting.
- Upload ZIPs are now `roblox-ui.zip` and `roblox-ui-review.zip`, with `SKILL.md` spelled in capitals.
- Repository links point to `isaiahagi/roblox-ui-skill`.

## 0.1.0

Initial skill, rules, style presets and installer.
