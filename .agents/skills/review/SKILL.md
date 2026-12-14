---
name: review
description: "Review the branch diff before a PR: run the checks, then read the change against checklist.md. Fixes what's clear, lists the rest. The PR-Agent review in CI uses the same checklist."
---

# Review

1. **Checks.** Run `scripts/check.sh` and fix what it reports.
2. **Read.** `git diff $(git merge-base main HEAD)` for the change; open each changed file in full,
   since a finding often depends on the code around the hunk.
3. **Checklist.** Go through [checklist.md](checklist.md) against the lines this branch changed.
   Problems in lines it didn't touch go in a `be` issue in games-lists, not this review.
4. **Fix** what's clear and stays inside the changed files: a param name, a stale path in a doc, a
   comment that restates the code. Anything that adds (a new comment, doc, or issue) or moves code
   is a suggestion. If you changed code, run `./test.sh <test_file>` for the tests covering it.
5. **Report.**

```
Fixed
  src/type/placement.rb:40 | cut a comment that restated the next line
Needs you
  src/api/placements_api.rb:30 | logic in the route | move it to src/actions/
```

Empty sections are omitted; a clean branch is one line.
