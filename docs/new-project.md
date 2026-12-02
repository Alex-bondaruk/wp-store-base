# Starting a new store from this base

## 1. Create the repository
On GitHub: **Use this template** -> new (private) repository. Clone it. Enable the git hook: `npm install` (it sets
`core.hooksPath`).

## 2. Name the project
Edit `project.conf`: `PROJECT_SLUG`, `PROJECT_NAME`, `PHP_NAMESPACE`, `CODE_PREFIX`, `CSS_PREFIX`, the languages,
country, currency, timezone. Then:

```bash
scripts/init-project.sh            # dry run: what would change
scripts/init-project.sh --apply    # renames identifiers, folders and files
composer update --lock && npm install --package-lock-only
```

Replace `README.md` with the project's own and delete anything you do not use (for example Polylang or Secure Custom Fields rows in
`docs/plugins.md` and `scripts/configure.sh`, if the store is single-language or needs no custom fields).

## 3. Bring it up
```bash
cp .env.example .env     # change the passwords
docker compose up -d --wait
scripts/install.sh
scripts/seed-demo.sh
composer lint && composer test && composer phpstan && npm run lint && scripts/check-specs.sh && npm run test:e2e
```

## 4. Phase 0: questions for the owner (do not invent answers)
Market and languages; currency and tax; assortment; legal entity and texts (offer, privacy, returns, warranty);
delivery services and API keys; payment acquirer; hosting and budget; domain and email; photos and logo; whether a
second language needs translated products (paid Polylang add-on). Record answers in `docs/` and as ADRs.

## 5. Then follow `docs/lifecycle.md`
Design first (tokens into `assets/css/main.css`), then slices through `wp-feature-flow`: spec -> tests -> code -> checks -> commit.
Add plugins only through `wp-plugin-vetting`. Set the statuses in `docs/lifecycle.md` as phases complete.

## 6. Improving the base
A lesson learned in a project (a better agent rule, a CI check, a skill) goes back into the base repository first, then
is pulled into running projects. Keep project-specific facts out of `.claude/` so that stays possible.
