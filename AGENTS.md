# AGENTS.md

The HTTP API behind games-lists (Sinatra/Ruby). Two repos, cloned side by side: this one and
`../games-lists` ([GitHub](https://github.com/gerisc01/games-lists)), which holds `NEXT.md` and the
issues for both repos (`be` = backend).

**Finding things:** [CONTRIBUTING.md](CONTRIBUTING.md) has a one-line-per-folder map and says which
guide to read when. Read the map before searching; open a guide only when the task touches it.

## Rules

- **Next steps live in `../games-lists/NEXT.md`.** Backend work gets an issue there with the `be`
  label, a `Done when:` line, and a `loe:S/M/L` label.
- **Docs describe the current state only.** No history, no "we used to", no decision logs. When code
  changes what `README.md`, `SCHEMA.md`, `API.md`, or the map says, update them in the same PR.
- **Skills** live in `.agents/skills/` (`.claude/skills` links there). Where a skill starts an
  agent, names a model, or reports through `ReportFindings`, that's a Claude Code feature: without
  it, do the step yourself and report findings as `file:line | finding | fix`.
- **Comments are rare.** Only for the unusual or easy-to-miss, ≤ 2 lines. Never design rationale,
  refactor steps, PR numbers, or doc references. A script's header may run longer when it's the
  script's README.
- **Always `bundle exec`.** A bare `rake` picks up the wrong Sinatra and every API test fails with
  `400 Host not permitted`.
- Code follows [STYLE_GUIDE.md](STYLE_GUIDE.md): simple CRUD inline in routes, anything more in a
  helper or action.

## Writing

Applies to docs, plans, and options. Length is a cost.

- **Show the shape, then stop.** A table, diagram, or example beats the paragraph describing it.
- **Name the decision point; pick one.** Give the one reason. Don't survey the rest.
- **Explain once.** No restated caveats, no background the reader already has.
- **Trust the reader to ask.**

## Tooling

| Tool | Does |
|---|---|
| `test.sh` | run all tests, one file, or one test |
| `scripts/instance_loop.rb` | drive the instance loop end to end against the e2e server |
| `scripts/comment_audit.rb` | ranks comments against the rule; `--leads` finds comments naming things that no longer exist and methods nothing calls; `--verify` proves a comment-only diff changed no code |

Doing something for the third time? Make it a script in `scripts/` with a header comment saying why
it exists, and list it here.
