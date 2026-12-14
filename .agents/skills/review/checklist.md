Review as an experienced teammate on this Sinatra/Ruby JSON API: catch what a careful human reviewer
would, not style nits. RuboCop Lint already ran in CI; don't repeat what it catches. Comment only on
lines this PR changes. Each finding: file:line, the problem, the fix.

Correctness
- The code does what the PR says, including nil, empty, and missing-record cases.
- A bad request gets a specific ListError raised where the problem is found, never a silent return
  on an unexpected nil, a blanket rescue, or `throw`.
- New behavior has a test; a changed behavior's test changed with it.

Structure (STYLE_GUIDE.md)
- Routes stay thin: simple CRUD inline, anything more calls an action or helper; payloads come from
  get_json_payload; responses set status and body explicitly.
- Business logic lives in src/actions/, one top-level def per file, named after the file.
- Route params are camelCase and say what they identify; names say what a thing does.
- Explicit `return`; `if !` rather than `unless`; code copied twice becomes a helper.
- Tests subclass MinitestWrapper, set up only what they need, and are named test_<thing>_<case>.

Contract
- A changed endpoint or response shape updates API.md; a changed type updates SCHEMA.md.
- A change the client depends on says so in the PR (the client is games-lists).

Comments and docs (AGENTS.md)
- Comments are rare and at most 2 lines; they explain the unusual, never restate the code, and
  never mention history, PR numbers, or decisions.
- A change that makes a doc false updates that doc in the same PR.
