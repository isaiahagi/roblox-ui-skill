# Contributing

## What helps most

- A screenshot of slop the skill allowed, with the prompt that produced it.
- A false positive or a miss from `slop-lint` or `audit-ui`, with the smallest code that shows it.
- Engine behavior that changed.

## Adding a rule

1. Add it to [anti-slop.md](skills/roblox-ui/references/anti-slop.md) with the next free ID: tell, why, instead, caught by.
2. If a tool can detect it, add it to `slop-lint.mjs` (and to `RULES`) or `audit-ui.luau` under the same ID.
3. Put an example in [before.client.luau](examples/slop-vs-fixed/before.client.luau) if it is a lint rule.

IDs are never reused.

## Writing standard

- A rule must be checkable. "Make it nicer" is not a rule.
- Say what to do instead, not only what to avoid.
- Short sentences. This text is read by agents on every task, so every line costs context.
- Keep `SKILL.md` short and put detail in `references/`.

## Facts

- Check engine APIs against the [creator docs](https://create.roblox.com/docs/reference/engine) and note the date in `api-notes.md`.
- Label behavior you only observed as observed.
- Do not copy art, text or code from games or other projects.

## Checks before a pull request

```powershell
node skills/roblox-ui/scripts/slop-lint.mjs skills/roblox-ui/assets/kit examples/shop-demo
```

Say what you ran, and what you did not.
