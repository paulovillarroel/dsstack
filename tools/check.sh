#!/usr/bin/env bash
# Every manifest carries the same version, and the changelog has it.
# With a tag (tools/check.sh v0.1.0), the tag has to match too.
set -euo pipefail
cd "$(dirname "$0")/.."
files=(.claude-plugin/plugin.json .antigravity-plugin/plugin.json gemini-extension.json)
version() { sed -n 's/^ *"version": *"\([^"]*\)".*/\1/p' "$1" | head -1; }
v=$(version "${files[0]}")
bad=0
[ -n "$v" ] || { echo "error: no version in ${files[0]}" >&2; exit 1; }
fail() { echo "error: $*" >&2; bad=1; }
for f in "${files[@]}"; do
  [ "$(version "$f")" = "$v" ] || fail "$f has $(version "$f"), ${files[0]} has $v"
done
grep -q "^## ${v//./\\.} - " CHANGELOG.md || fail "CHANGELOG.md has no entry for $v"
[ -z "${1:-}" ] || [ "$1" = "v$v" ] || fail "the tag is $1 and the version is v$v"
for d in skills/*/; do
  n=$(basename "$d")
  grep -qx "name: $n" "$d/SKILL.md" || fail "$d/SKILL.md doesn't have 'name: $n'"
  grep -q "skills/$n/SKILL.md" README.md && grep -q "skills/$n/SKILL.md" README.es.md || fail "a README doesn't list $n"
done
[ $bad = 0 ] && echo "ok: version $v in ${#files[@]} manifests and the changelog"
exit $bad
