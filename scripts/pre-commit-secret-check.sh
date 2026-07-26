#!/bin/sh
#
# Blocks a commit that contains credentials, and warns about likely member data.
#
# This is the local stand-in for GitHub's push protection, which we don't get on private
# repositories. It runs the same checks as the guard-key-material job in CI, except it runs
# before the commit exists — which is the cheapest possible moment to fix the problem.
#
# Install into a repo with:
#   curl -fsSL https://raw.githubusercontent.com/Colorado-Bears/.github/main/scripts/pre-commit-secret-check.sh \
#     -o .git/hooks/pre-commit && chmod +x .git/hooks/pre-commit
#
# Or, from a local clone of the .github repo:
#   cp scripts/pre-commit-secret-check.sh <repo>/.git/hooks/pre-commit
#   chmod +x <repo>/.git/hooks/pre-commit
#
# Hooks live in .git/hooks/, which git does not track — so this is a per-person, per-clone
# setup step, not something that arrives with the repo. If you ever need to bypass it for a
# genuine false positive, commit with --no-verify, and be certain you're right.

set -eu

staged=$(git diff --cached --name-only --diff-filter=ACM)
[ -z "$staged" ] && exit 0

fail=0

# 1. Key files. These are LeagueApps private API keys; a leaked one grants access to member
#    PII and is expensive to remediate.
keys=$(printf '%s\n' "$staged" | grep -Ei '\.(p12|pfx|pem|key)$' || true)
if [ -n "$keys" ]; then
  echo "BLOCKED: key material is staged for commit."
  printf '%s\n' "$keys" | sed 's/^/  /'
  echo "  Unstage it (git restore --staged <file>) and keep keys in ~/.leagueapps/."
  fail=1
fi

# 2. Real .env files. The .env.example template holds no real values and is allowed.
envs=$(printf '%s\n' "$staged" | grep -E '(^|/)\.env' | grep -v '\.env\.example$' || true)
if [ -n "$envs" ]; then
  echo "BLOCKED: an environment file is staged for commit."
  printf '%s\n' "$envs" | sed 's/^/  /'
  echo "  These hold live credentials. Commit .env.example instead."
  fail=1
fi

# 3. Private keys pasted inline, into code or a README rather than as a file.
if git diff --cached -U0 | grep -qE '^\+.*-----BEGIN [A-Z ]*PRIVATE KEY-----'; then
  echo "BLOCKED: an inline private key block is being added."
  echo "  Remove it. If it was ever real, rotate the key in the LeagueApps console."
  fail=1
fi

# 4. Long hex or token-shaped strings assigned to something key-ish. Catches a credential
#    pasted into a config file or a test.
if git diff --cached -U0 \
  | grep -qEi '^\+.*(api[_-]?key|secret|token|password|client[_-]?secret)[";: =]+[A-Za-z0-9/+_-]{20,}'; then
  echo "BLOCKED: something that looks like a credential is being added."
  echo "  If it is a real value, move it to .env. If it is a placeholder, make it obviously"
  echo "  fake (e.g. YOUR_KEY_HERE) so this check stops flagging it."
  fail=1
fi

# 5. Data files. Not blocked — plenty are legitimate — but exports of registrations and
#    members are the single worst thing we could publish, so make the author look.
data=$(printf '%s\n' "$staged" | grep -Ei '\.(csv|xlsx|xls|tsv)$' || true)
if [ -n "$data" ]; then
  echo "WARNING: a data file is staged for commit."
  printf '%s\n' "$data" | sed 's/^/  /'
  echo "  If this contains real registrations, members, rosters, or payments, do not commit"
  echo "  it — that is personal information about minors. Commit only fabricated data."
  echo
fi

if [ "$fail" -ne 0 ]; then
  echo
  echo "Commit stopped. Nothing has been committed; your changes are still staged."
  echo "See SECURITY.md for what to do if one of these was already pushed somewhere."
  exit 1
fi

exit 0
