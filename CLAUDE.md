@AGENTS.md

## Claude Code

| Skill | Does |
|---|---|
| `/review-pr` | style + comment + doc review on the branch diff; applies clear fixes, reports the rest |
| `/comment-review` | audit comments on the branch diff (or a given path) against the code; keep/rewrite/cut, and suggest missing ones |
| `/doc-review` | check whether the branch diff needs doc updates, and review docs against the code and the writing rules |
| `/style-review` | check code structure on the branch diff (or a given path) against `STYLE_GUIDE.md` |
| `/api-docs` | update `API.md` where it drifted from the handlers; `--full` regenerates |

Next steps go in `../games-lists/NEXT.md` or an issue, never in memory.

A repeated task that needs judgment, not just a script, becomes a skill in `.claude/skills/`.
