#!/usr/bin/env bash
# Type-checks a strict copy of the source against Roblox's API definitions and prints only
# messages that usually mean a real mistake. See docs/ARCHITECTURE.md for the known noise.
set -euo pipefail
cd "$(dirname "$0")/.."
VERSION=1.71.0
TYPES="${ROBLOX_TYPES:-tests/.types/globalTypes.d.luau}"
if [ ! -s "$TYPES" ]; then
	mkdir -p "$(dirname "$TYPES")"
	curl -fsSL "https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/$VERSION/scripts/globalTypes.None.d.luau" -o "$TYPES"
fi
TYPES="$(cd "$(dirname "$TYPES")" && pwd)/$(basename "$TYPES")"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cp -r src default.project.json "$WORK/"
cd "$WORK"
grep -rl -- '--!nonstrict' src | while read -r f; do
	sed 's/^--!nonstrict/--!strict/' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
done
rojo sourcemap default.project.json -o sourcemap.json > /dev/null
{ luau-lsp analyze --platform=roblox --defs="$TYPES" --sourcemap=sourcemap.json src 2>&1 || true; } > report.txt
if ! grep -q "TypeError\|SyntaxError\|Lint" report.txt; then
	echo "The checker produced no normal report. Its output was:"; head -20 report.txt; exit 1
fi
grep -E "Unknown global|not found in external type|SyntaxError|Invalid (service|class|enum)|EnumItem|UnknownType|DuplicateLocal|UnbalancedAssignment|MisleadingAndOr|FormatString|UnreachableCode|Uninitialized" report.txt | sort -u || echo "No suspicious messages."
