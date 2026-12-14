# Contributing

lists-backend is half of a two-repo project, cloned side by side:

```
dev/
  games-lists/     the React Native app, NEXT.md, and every issue — start there
  lists-backend/   this repo: the Ruby/Sinatra API
```

[games-lists CONTRIBUTING.md](https://github.com/gerisc01/games-lists/blob/main/CONTRIBUTING.md) is
the front door. Backend issues live in
[games-lists](https://github.com/gerisc01/games-lists/issues?q=label%3Abe) with the `be` label.

## Start

1. Clone both repos into the same folder.
2. Run and test: [README.md](README.md).
3. Pick work: [NEXT.md](https://github.com/gerisc01/games-lists/blob/main/NEXT.md), or a `be` issue.
4. Before a PR: the [rules](AGENTS.md#rules), then [PR_GUIDE.md](PR_GUIDE.md), then `scripts/check.sh`.

## Guides

| When | Read |
|---|---|
| Finding where something lives | [§ Map](#map) below |
| How a request flows, the model | [README.md § How it works](README.md#how-it-works) |
| Adding or changing an endpoint | [API.md](API.md) — every endpoint; refresh it with the `api-docs` skill in `.agents/skills/` |
| Touching a type | [SCHEMA.md](SCHEMA.md) |
| Writing code | [STYLE_GUIDE.md](STYLE_GUIDE.md) |

## Map

One line per folder: what goes there and what doesn't.

| Folder | Holds |
|---|---|
| `.agents/` | Skills for any agent tool: `review` (its `checklist.md` also drives PR-Agent) and `api-docs`. |
| `.claude/` | `skills` links to `.agents/skills` for Claude Code. On Windows, clone with `core.symlinks=true`. |
| `.github/` | CI: `checks.yml` runs the tests and `scripts/check.sh` on each PR; `pr-review.yml` runs PR-Agent. |
| `api_seeds/` | Sample seed data. |
| `bin/` | Data migrations and `reconcile_loop.sh`. Each script's header says how to run it. |
| `scenarios/` | The scenario server and its `checkpoints/`, restored on boot. |
| `scripts/` | Dev tooling: `check.sh`, `doc_check.rb`, `instance_loop.rb`, `comment_audit.rb`. The API never loads it. |
| `src/` | The API. Boot is `BaseApi.start` in `base_api.rb`; errors map to statuses in `exceptions*.rb`. |
| `src/actions/` | Business logic. Register in `item_actions.rb` only if an Action step should call it. |
| `src/api/` | Routes, one `<resource>_api.rb` each; `*_api.rb` files load automatically. |
| `src/api/helpers/` | Route helpers, including the generated CRUD (`list_api_framework.rb`). |
| `src/filter/` | The older filter expression matcher. Search is `src/query/`. |
| `src/query/` | Search: `parser.rb` → `evaluator.rb` → `search.rb`. |
| `src/type/` | One `Schema` per type, its fields and validation. A new type models on `item.rb`. |
| `src/type/template_types/` | Template field types, required in `src/base_api.rb`. |
| `test/` | Minitest, one folder per `src/` folder. |

## Checks

| Command | Checks |
|---|---|
| `./test.sh` | all tests, one file, or one test — always via `bundle exec` |
| `scripts/check.sh` | what CI checks on each PR: RuboCop Lint on changed Ruby, dead references in docs |
| `ruby scripts/comment_audit.rb --leads` | comments naming things that no longer exist |
