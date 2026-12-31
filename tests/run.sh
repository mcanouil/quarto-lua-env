#!/usr/bin/env bash
# Render the fixtures and check the `enabled` switch of the lua-env extension.
# Run from any directory: bash tests/run.sh
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
rsync -a --delete ../_extensions/ _extensions/
rm -f enabled-json.json disabled-json.json
rm -rf _site/no-arguments.html _site/no-arguments_files
QUARTO_SCHEMA_STRICT=1 quarto render . --quiet
# The call without arguments breaks the schema on purpose, so strict mode would stop it.
quarto render no-arguments.qmd --quiet
[ ! -e no-arguments.html ] || mv no-arguments.html _site/no-arguments.html
if [ -d no-arguments_files ]; then
  rm -rf _site/no-arguments_files
  mv no-arguments_files _site/no-arguments_files
fi

failures=0
fail() {
  echo "FAIL $1" >&2
  failures=$((failures + 1))
}

# A JSON export that cannot be written warns, and the page is still written.
rm -rf _site/failed-json.html _site/failed-json_files
if log=$(quarto render failed-json.qmd 2>&1); then
  grep -q '(W).*Failed to write JSON file' <<<"${log}" || fail "failed-json: no warning for the export"
  mv failed-json.html _site/failed-json.html
  if [ -d failed-json_files ]; then
    mv failed-json_files _site/failed-json_files
  fi
else
  fail "failed-json: render stopped"
fi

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

# A variable that does not exist, or a call without arguments, leaves the text around it alone.
for file in missing-variable no-arguments; do
  grep -q 'Before marker' "_site/${file}.html" || fail "${file}: text before the call lost"
  grep -q 'After marker' "_site/${file}.html" || fail "${file}: text after the call lost"
  grep -q '?lua-env' "_site/${file}.html" && fail "${file}: placeholder left behind"
  grep -q '<p></p>' "_site/${file}.html" && fail "${file}: empty paragraph left behind"
done

# The page with the version in the meta shortcode renders without aborting.
[ -e _site/meta-version.html ] || fail "meta-version: page not rendered"

[ "${failures}" -eq 0 ] && echo "OK"
exit "${failures}"
