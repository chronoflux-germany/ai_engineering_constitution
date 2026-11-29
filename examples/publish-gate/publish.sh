#!/usr/bin/env bash
# Publish gate — copy a private repository's main branch into a public repository as ONE
# commit, but only if nothing internal leaks. Every stage aborts the run:
#   1. positive control  the scan must find its own canary (line 1 of TERMS) — else "0 hits" proves nothing
#   2. exclusion check   PRIVATE_DIR must really be absent from the export, not assumed absent
#   3. leak scan         no TERMS pattern in the exported tree or in the commit message
#   4. extra gate        optional command, run inside the export, must exit 0
#   5. read-back         after the push, the public main must point at exactly the new commit
# History and branches of the private repository never leave it.
#
# Usage, from a clone of the private repository (remote "origin"):
#   PUBLIC_REPO=<url> publish.sh        "<message>"   dry run: shows what would go out
#   PUBLIC_REPO=<url> publish.sh --push "<message>"   publishes
# Environment:
#   PUBLIC_REPO  required   URL or path of the public repository
#   TERMS        internal terms, one ERE per line, case-insensitive; line 1 is a literal canary token
#                (default: <repo>/$PRIVATE_DIR/leak-terms.txt — the list itself is a leak, keep it private)
#   PRIVATE_DIR  never published (default: internal)
#   SOURCE_REF   what to publish (default: origin/main)
#   EXTRA_GATE   optional shell command run inside the export, e.g. a parity check
set -euo pipefail
push=0; [ "${1:-}" = "--push" ] && { push=1; shift; }
msg=${1:?usage: PUBLIC_REPO=<url> publish.sh [--push] "<commit message>"}
: "${PUBLIC_REPO:?PUBLIC_REPO is required}"
root=$(git rev-parse --show-toplevel)
PRIVATE_DIR=${PRIVATE_DIR:-internal}
TERMS=${TERMS:-$root/$PRIVATE_DIR/leak-terms.txt}
SOURCE_REF=${SOURCE_REF:-origin/main}
die() { echo "ABORT: $*" >&2; exit 1; }

[ -s "$TERMS" ] || die "terms file missing or empty: $TERMS"
canary=$(head -n1 "$TERMS")
printf 'x %s x\n' "$canary" | grep -qiEf "$TERMS" || die "positive control failed: the scan does not find its own canary"

git -C "$root" fetch -q origin main
tmp=$(mktemp -d "${TMPDIR:-/tmp}/publish-gate.XXXXXX"); trap 'rm -rf "$tmp"' EXIT
git clone -q "$PUBLIC_REPO" "$tmp/pub" 2>/dev/null
git -C "$tmp/pub" rm -rq --ignore-unmatch .
git -C "$root" archive "$SOURCE_REF" -- . ":!$PRIVATE_DIR" | tar -x -C "$tmp/pub"
[ ! -e "$tmp/pub/$PRIVATE_DIR" ] || die "$PRIVATE_DIR/ would have been published"
git -C "$tmp/pub" add -A

set +e
git -C "$tmp/pub" grep --cached -nIiE -f "$TERMS" > "$tmp/hits"; rc1=$?
printf '%s\n' "$msg" | grep -iE -f "$TERMS" | sed 's/^/COMMIT MESSAGE: /' >> "$tmp/hits"; rc2=${PIPESTATUS[1]}
set -e
{ [ "$rc1" -le 1 ] && [ "$rc2" -le 1 ]; } || die "the leak scan itself failed (rc $rc1/$rc2)"
[ ! -s "$tmp/hits" ] || { cat "$tmp/hits" >&2; die "internal terms found (above)"; }
echo "leak scan: 0 hits (positive control passed)"

if [ -n "${EXTRA_GATE:-}" ]; then
  (cd "$tmp/pub" && bash -c "$EXTRA_GATE") > "$tmp/extra.log" 2>&1 || { tail -n 20 "$tmp/extra.log" >&2; die "extra gate failed: $EXTRA_GATE"; }
  echo "extra gate: passed"
fi

if git -C "$tmp/pub" diff --cached --quiet; then echo "nothing to publish"; exit 0; fi
git -C "$tmp/pub" diff --cached --stat
[ "$push" = 1 ] || { echo "DRY RUN — nothing published; repeat with --push"; exit 0; }

git -C "$tmp/pub" commit -q -m "$msg"
want=$(git -C "$tmp/pub" rev-parse HEAD)
git -C "$tmp/pub" push -q origin HEAD:main
got=$(git ls-remote "$PUBLIC_REPO" refs/heads/main | cut -f1)
[ "$got" = "$want" ] || die "public main is $got, expected $want"
echo "PUBLISHED: $want"
