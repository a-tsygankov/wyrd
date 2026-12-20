# wyrd — agent rules

Live state: `handoff.md` (one page, update when a phase changes or a URL/resource is added). Layout and commands: `README.md`. Architecture: `docs/architecture.md`. Plan: `docs/poc-plan.md`. **Gameplay is a browser/PWA app on iPhone and Android; never propose a native or Unity client.**

## Layout
- `packages/` TypeScript sources (grammar, content, resolver, simulation) imported by relative path; no build step of their own. Root `tsconfig.json` compiles them plus `apps/web` and `apps/duel-sim` into `dist/`.
- `apps/web/` static PWA (no framework, no bundler). `scripts/build_web.mjs` assembles `apps/web/dist`; `functions/api/[[path]].ts` proxies `/api/*` to the worker so the client stays single-origin.
- `apps/api/` Hono Worker `wyrd-api` on the shared D1 `feedme2-db` (since Dec 2026; also holds feedme2, moviecheck, feedme and howler), own `tsconfig.json` (workers types) and vitest workers pool. Migrations are hand-written numbered SQL in `apps/api/migrations/`; never edit one in place, add a new one. Every wyrd table, index and trigger there is prefixed `wyrd_` (`test/shared-db.test.ts` checks it); wrangler tracks wyrd migrations in `wyrd_d1_migrations`. `migrations/legacy/` holds the pre-consolidation history and is never applied.

## Versioning
Seven package tiers (grammar, content, resolver, simulation, duel-sim, web, worker) auto-bumped by `.githooks/pre-commit` (`scripts/bump_versions.py`) and enforced on PRs by `scripts/check_version_bump.py`; a package change cascades to every tier bundling it. Schema tier = a new file in `apps/api/migrations/`. Doc-only changes bump nothing. Rules in `scripts/version_rules.py`, tests next to them.

## Rules
- TDD: failing test first, then the minimal code. Comments explain *why*.
- Integers only in D1 (epoch-ms). UUID text primary keys.
- Never print secret values. `scripts/setup-secrets.ps1` is committed with placeholders; the real copy is `scripts/setup-secrets.local.ps1` (gitignored).
- Cloudflare account: the one whose workers.dev subdomain is `atsyg-feedme` (shared with gigsy and feedme2). Names: `wyrd-api`, `wyrd-web`; D1 `feedme2-db` (shared). The old `wyrd-db` is legacy, kept only until it is deleted.
- CI (`.github/workflows/deploy.yml`) is the deploy path; `scripts/deploy.*` are for one-offs.
- Commit messages: lowercase conventional style with scope (`feat(api): …`), ending with the Co-Authored-By line from the session reminder.
