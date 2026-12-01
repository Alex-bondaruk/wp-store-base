#!/usr/bin/env bash
# Regenerates the .pot templates and compiles the .po files into .mo.
# Source strings are English; translations live in the .po files, which are edited by hand.
# Usage: scripts/i18n.sh
set -euo pipefail
cd "$(dirname "$0")/.."
. ./project.conf

wp() {
	docker compose run --rm -T --user "$(id -u):$(id -g)" wpcli wp "$@"
}

P="wp-content/plugins/${PROJECT_SLUG}-core"
T="wp-content/themes/${PROJECT_SLUG}"
wp i18n make-pot "$P" "$P/languages/${PROJECT_SLUG}-core.pot" --domain="${PROJECT_SLUG}-core"
wp i18n make-pot "$T" "$T/languages/${PROJECT_SLUG}.pot" --domain="${PROJECT_SLUG}"
wp i18n make-mo "$P/languages"
wp i18n make-mo "$T/languages"
