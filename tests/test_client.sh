#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
CLIENT="$ROOT/scripts/client.sh"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
[ -x "$CLIENT" ] || { echo 'client.sh must be executable' >&2; exit 1; }
"$CLIENT" --help >/dev/null
if NEURALDEEP_CONFIRM_BILLED=0 "$CLIENT" run generate --file /no/such.png --state "$TMP/state" --output "$TMP/out" >/dev/null 2>&1; then
  echo 'missing file must block' >&2; exit 1
fi
[ ! -e "$TMP/state" ] || { echo 'blocked input must not create state' >&2; exit 1; }
result="$TMP/check.json"
set +e
"$CLIENT" check generate >"$result"
rc=$?
set -e
[ "$rc" -eq 1 ] || { echo "credential-free preflight exit code must be 1, got $rc" >&2; exit 1; }
[ "$(jq -r '.status' "$result")" = blocked ] || { echo 'credential-free preflight must remain blocked' >&2; exit 1; }
echo 'images shell tests: OK'
