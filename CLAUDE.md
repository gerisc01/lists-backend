@AGENTS.md

## Claude Code

| Skill | Does |
|---|---|
| `/review` | before a PR: runs `scripts/check.sh`, then the branch diff against `checklist.md`; fixes what's clear, reports the rest |
| `/api-docs` | update `API.md` where it drifted from the handlers; `--full` regenerates |

Next steps go in `../games-lists/NEXT.md` or an issue, never in memory.

A repeated task that needs judgment, not just a script, becomes a skill in `.agents/skills/`.
