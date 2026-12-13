#!/usr/bin/env bash
# Every static check, on what changed since <base> (default main): commits and working tree.
# CI runs this on each PR; run it yourself before pushing.
#
#   scripts/check.sh [base]

base=${1:-main}
fork=$(git merge-base "$base" HEAD) || exit 1
fail=0
run() { echo "▸ $*"; "$@" || fail=1; }

ruby=$( { git diff --name-only --diff-filter=ACMR "$fork"; git ls-files --others --exclude-standard; } |
    grep -E '\.rb$' | sort -u)

if [ -n "$ruby" ]; then run bundle exec rubocop --force-exclusion $ruby; else echo "▸ rubocop: no changed Ruby"; fi
run ruby scripts/doc_check.rb

exit $fail
