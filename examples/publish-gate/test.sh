#!/usr/bin/env bash
# Proves the publish gate bites: each case plants a known fault and expects the gate to stop it.
# Hermetic — local repositories only, no network, no host git config.
# Run: bash examples/publish-gate/test.sh   (exit 0 = every case behaved as expected)
set -euo pipefail   # any setup failure aborts — the test creates commits and must never touch another repository
gate="$(cd "$(dirname "$0")" && pwd)/publish.sh"
unset PUBLIC_REPO TERMS PRIVATE_DIR SOURCE_REF EXTRA_GATE   # the caller's gate settings must not leak into the cases
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=gate-test GIT_AUTHOR_EMAIL=gate-test@example.invalid
export GIT_COMMITTER_NAME=gate-test GIT_COMMITTER_EMAIL=gate-test@example.invalid
t=$(mktemp -d "${TMPDIR:-/tmp}/publish-gate-test.XXXXXX")
[ -n "$t" ] && [ -d "$t" ] || { echo "SETUP FAILED: no temp directory"; exit 2; }
trap 'rm -rf "$t"' EXIT
fails=0

# run <name> <expected exit code> <text the output must contain> <command…>
run() {
  local name=$1 want_rc=$2 want_text=$3 out rc; shift 3
  out=$("$@" 2>&1) && rc=0 || rc=$?
  if [ "$rc" = "$want_rc" ] && grep -qF -- "$want_text" <<<"$out"; then
    echo "PASS  $name"
  else
    echo "FAIL  $name — got exit $rc, expected $want_rc with \"$want_text\""; sed 's/^/      /' <<<"$out"; fails=$((fails + 1))
  fi
}
assert() { if eval "$2"; then echo "PASS  $1"; else echo "FAIL  $1"; fails=$((fails + 1)); fi; }

# A public repository and a private one with an internal directory.
git init -q --bare -b main "$t/public.git"
git init -q --bare -b main "$t/private.git"
git clone -q "$t/public.git" "$t/seed" 2>/dev/null
echo "# Public docs" > "$t/seed/README.md"
git -C "$t/seed" add -A
git -C "$t/seed" commit -qm init
git -C "$t/seed" push -q origin HEAD:main
# A public repository that accepts every push and then silently puts main back:
# the push reports success but never lands — only the read-back can notice.
git clone -q --bare "$t/public.git" "$t/sink.git"
printf '%s\n' '#!/bin/sh' 'while read old new ref; do [ "$ref" = refs/heads/main ] && git update-ref refs/heads/main "$old"; done' 'exit 0' > "$t/sink.git/hooks/post-receive"
chmod +x "$t/sink.git/hooks/post-receive"
git clone -q "$t/private.git" "$t/work" 2>/dev/null
cd "$t/work"
case "$(git rev-parse --show-toplevel)" in "$(cd "$t" && pwd -P)"/*) ;; *) echo "SETUP FAILED: not inside the temp directory"; exit 2 ;; esac
git checkout -q -b main
mkdir internal
printf '%s\n' 'canary-4d1e' 'secret-host' '(^|[^a-z])acme-corp([^a-z]|$)' > internal/leak-terms.txt
echo "# Public docs" > README.md
git add -A
git commit -qm init
git push -q origin HEAD:main
export PUBLIC_REPO="$t/public.git"
on_branch() {   # on_branch <branch> <file> <content> — one commit on a new branch off main
  git checkout -q -b "$1" main
  mkdir -p "$(dirname "$2")"
  printf '%s\n' "$3" > "$2"
  git add -A
  git commit -qm "$1"
  git checkout -q main
}
on_branch clean     docs/guide.md "How to run a gated release."
on_branch leak-file docs/guide.md "Deployed on secret-host every night."
on_branch leak-word docs/about.md "Built for ACME-Corp."
public_head=$(git ls-remote "$t/public.git" refs/heads/main | cut -f1)

run "dry run shows a clean change"            0 "DRY RUN"                env SOURCE_REF=clean "$gate" "Add guide"
assert "dry run published nothing"             '[ "$(git ls-remote "$t/public.git" refs/heads/main | cut -f1)" = "$public_head" ]'
run "leak in a file is stopped"               1 "secret-host"            env SOURCE_REF=leak-file "$gate" --push "Add guide"
run "leak as a word, any case, is stopped"    1 "ACME-Corp"              env SOURCE_REF=leak-word "$gate" --push "Add about"
run "leak in the commit message is stopped"   1 "COMMIT MESSAGE"         env SOURCE_REF=clean "$gate" --push "Fix for secret-host"
printf '%s\n' '[unclosed' > "$t/broken-terms.txt"
run "broken term list fails the control"      1 "positive control failed" env SOURCE_REF=clean TERMS="$t/broken-terms.txt" "$gate" --push "Add guide"
run "failing extra gate is stopped"           1 "extra gate failed"      env SOURCE_REF=clean EXTRA_GATE=false "$gate" --push "Add guide"
run "push that never lands is caught"         1 "public main is"         env SOURCE_REF=clean PUBLIC_REPO="$t/sink.git" "$gate" --push "Add guide"
assert "no stopped case reached the public repo" '[ "$(git ls-remote "$t/public.git" refs/heads/main | cut -f1)" = "$public_head" ]'
run "clean change is published and read back" 0 "PUBLISHED"              env SOURCE_REF=clean EXTRA_GATE=true "$gate" --push "Add guide"
git clone -q "$t/public.git" "$t/check" 2>/dev/null
assert "public got the change as one commit"   '[ "$(git -C "$t/check" rev-list --count HEAD)" = 2 ] && [ -f "$t/check/docs/guide.md" ]'
assert "private directory stayed private"      '[ ! -e "$t/check/internal" ]'
run "same state again: nothing to publish"    0 "nothing to publish"     env SOURCE_REF=clean "$gate" --push "Add guide"

[ "$fails" = 0 ] && echo "ALL CASES PASS" || { echo "$fails CASE(S) FAILED"; exit 1; }
