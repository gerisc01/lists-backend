#!/usr/bin/env bash
# Static checks on what changed since <base> (default main): commits and working tree.
# CI runs this on each PR; run it yourself before pushing.
#
#   scripts/check.sh [base]

base=${1:-main}
fork=$(git merge-base "$base" HEAD) || exit 1

ruby=$( { git diff --name-only --diff-filter=ACMR "$fork"; git ls-files --others --exclude-standard; } |
    grep -E '\.rb$' | sort -u)

if [ -z "$ruby" ]; then echo "▸ rubocop: no changed Ruby"; exit 0; fi
echo "▸ rubocop (Lint only)"
bundle exec rubocop --force-exclusion $ruby
