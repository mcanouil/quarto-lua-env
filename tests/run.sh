#!/usr/bin/env bash
# Render the fixtures and check the `enabled` switch of the lua-env extension.
# Run from any directory: bash tests/run.sh
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
rsync -a --delete ../_extensions/ _extensions/
rm -f enabled-json.json disabled-json.json
QUARTO_SCHEMA_STRICT=1 quarto render . --quiet

failures=0
fail() {
  echo "FAIL $1" >&2
  failures=$((failures + 1))
}

# A page with the switch on prints the value.
grep -q 'Before html after' _site/enabled-inline.html || fail "enabled-inline: value missing"
grep -Eq '<p>[0-9]+\.[0-9]+' _site/enabled-block.html || fail "enabled-block: value missing"

# A page with the switch off prints nothing, in block and inline context.
grep -q 'Before after' _site/disabled-inline.html || fail "disabled-inline: text not left empty"
for file in disabled-block disabled-inline; do
  grep -q '?lua-env' "_site/${file}.html" && fail "${file}: placeholder left behind"
  grep -q '<p></p>' "_site/${file}.html" && fail "${file}: empty paragraph left behind"
done
grep -q '<p>After.</p>' _site/disabled-block.html || fail "disabled-block: following text lost"

# The switch controls the JSON export too.
[ -e enabled-json.json ] || fail "enabled-json: file not exported"
[ -e disabled-json.json ] && fail "disabled-json: file exported"

[ "${failures}" -eq 0 ] && echo "OK"
exit "${failures}"
