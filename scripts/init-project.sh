#!/usr/bin/env bash
# Turns a fresh copy of the base repository into a new project.
#
# 1. Edit project.conf: set PROJECT_SLUG, PROJECT_NAME, PHP_NAMESPACE, CODE_PREFIX, CSS_PREFIX and the market.
# 2. Dry run (default): lists what would change.   scripts/init-project.sh
# 3. Apply:                                         scripts/init-project.sh --apply
#
# It renames the base identifiers (store-base, Store Base, StoreBase, storebase, sb-) in every text file and
# renames the plugin/theme folders and files. It never touches .git, vendor, node_modules or .env.
# Run it once, right after creating the repository from the template.
set -euo pipefail
cd "$(dirname "$0")/.."

APPLY=0
[ "${1:-}" = "--apply" ] && APPLY=1

# Identifiers used by the base itself.
OLD_SLUG="store-base"
OLD_NAME="Store Base"
OLD_NS="StoreBase"
OLD_PREFIX="storebase"
OLD_CSS="sb"

. ./project.conf

if [ "$PROJECT_SLUG" = "$OLD_SLUG" ] && [ "$PROJECT_NAME" = "$OLD_NAME" ] && [ "$PHP_NAMESPACE" = "$OLD_NS" ] \
	&& [ "$CODE_PREFIX" = "$OLD_PREFIX" ] && [ "$CSS_PREFIX" = "$OLD_CSS" ]; then
	echo "project.conf still holds the base values. Edit it first (slug, name, namespace, prefixes)." >&2
	exit 1
fi

check() {
	local what="$1" value="$2" pattern="$3"
	if ! [[ "$value" =~ $pattern ]]; then
		echo "Invalid $what: '$value' (expected $pattern)" >&2
		exit 1
	fi
}
check PROJECT_SLUG "$PROJECT_SLUG" '^[a-z][a-z0-9]*(-[a-z0-9]+)*$'
check PHP_NAMESPACE "$PHP_NAMESPACE" '^[A-Z][A-Za-z0-9]*$'
check CODE_PREFIX "$CODE_PREFIX" '^[a-z][a-z0-9_]*$'
check CSS_PREFIX "$CSS_PREFIX" '^[a-z][a-z0-9]{0,5}$'

# Files to rewrite: text files outside generated/third-party/own directories.
mapfile -d '' FILES < <(find . -type f \
	-not -path './.git/*' -not -path './node_modules/*' -not -path './vendor/*' \
	-not -path './test-results/*' -not -path './.phpunit.cache/*' \
	-not -name '.env' -not -name '.phpcs-cache' \
	-not -path './scripts/init-project.sh' -not -path './project.conf' \
	-not -name '*.mo' -print0)

rewrite() {
	# Order matters: the longest identifiers first. The CSS prefix only matches "sb-" at a word start.
	OLD_SLUG="$OLD_SLUG" NEW_SLUG="$PROJECT_SLUG" OLD_NAME="$OLD_NAME" NEW_NAME="$PROJECT_NAME" \
	OLD_NS="$OLD_NS" NEW_NS="$PHP_NAMESPACE" OLD_PREFIX="$OLD_PREFIX" NEW_PREFIX="$CODE_PREFIX" \
	OLD_CSS="$OLD_CSS" NEW_CSS="$CSS_PREFIX" \
	perl -0pe '
		s/\Q$ENV{OLD_SLUG}\E/$ENV{NEW_SLUG}/g;
		s/\Q$ENV{OLD_NAME}\E/$ENV{NEW_NAME}/g;
		s/\Q$ENV{OLD_NS}\E/$ENV{NEW_NS}/g;
		s/\Q$ENV{OLD_PREFIX}\E/$ENV{NEW_PREFIX}/g;
		s/(?<![A-Za-z0-9])\Q$ENV{OLD_CSS}\E-/$ENV{NEW_CSS}-/g;
	' "$1"
}

changed=0
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
for f in "${FILES[@]}"; do
	grep -Iq . "$f" 2>/dev/null || continue # skip binary and empty files
	rewrite "$f" > "$tmp"
	if ! cmp -s "$tmp" "$f"; then
		changed=$((changed + 1))
		if [ "$APPLY" -eq 1 ]; then
			cp "$tmp" "$f" # cp onto an existing file keeps its mode
		else
			echo "would rewrite: $f"
		fi
	fi
done

# Rename folders and files that carry the slug (deepest first).
mapfile -t PATHS < <(find . -depth \( -name "*${OLD_SLUG}*" \) \
	-not -path './.git/*' -not -path './node_modules/*' -not -path './vendor/*')
for p in "${PATHS[@]}"; do
	dir="$(dirname "$p")"; base="$(basename "$p")"
	target="$dir/${base//$OLD_SLUG/$PROJECT_SLUG}"
	if [ "$APPLY" -eq 1 ]; then
		mv "$p" "$target"
		echo "renamed: $p -> $target"
	else
		echo "would rename: $p -> $target"
	fi
done

echo
if [ "$APPLY" -eq 1 ]; then
	echo "Done: $changed files rewritten."
	echo "Next steps:"
	echo "  1. composer update --lock && npm install --package-lock-only   (lock files carry the package names)"
	echo "  2. cp .env.example .env && docker compose up -d && scripts/install.sh && scripts/seed-demo.sh"
	echo "  3. composer lint && composer test && composer phpstan && npm run lint && scripts/check-specs.sh"
	echo "  4. Replace README.md, fill docs/ (see docs/new-project.md), reset docs/plugins.md rows you do not use."
else
	echo "Dry run: $changed files would be rewritten. Re-run with --apply."
fi
