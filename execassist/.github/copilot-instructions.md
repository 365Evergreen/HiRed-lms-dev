# Copilot instructions for ExecAssist

Purpose: Short, actionable guidance for AI agents working on this repo — architecture, build/deploy, important patterns, and gotchas.

## Quick facts ✅
- Tech: React + TypeScript + Vite + Fluent UI v9 (PWA)
- Package manager: pnpm (preferred), Node >= 18
- Start dev server: `pnpm i && pnpm dev` (Vite on http://localhost:3000)
- Build: `pnpm build` and `pnpm preview` for local verification
- Code App deploy: `pac code push` (project scaffolded with `power.config.json`), UAT environment id is set in `power.config.json`.

## Architecture & key files 🔧
- Routes: `src/router.tsx` (Today, Inbox, Tasks, Settings).
- UI: `src/components/*`, pages in `src/pages/*`, theming in `src/theme.ts` (Fluent Provider in `src/main.tsx`).
- Services: `src/services/*` are thin, promise-based adapters that return typed shapes from `src/services/types.ts`.
- PWA: `public/sw.js` and registration in `src/pwa/register-sw.ts`.

## Important gotcha — Power Apps & service workers ⚠️
- When the app is hosted inside Power Apps (host domains like `powerapps.powerplatformusercontent.com`), service worker registration may be blocked and will fail to fetch `sw.js` (400/403). To avoid load failures, the app detects Power Apps host and **skips SW registration** (see `src/pwa/register-sw.ts`).
- You can also control SW registration at build time with the `VITE_ENABLE_SW` env flag (set `VITE_ENABLE_SW=false` when deploying inside Power Apps). See `.env.example` and `docs/config.md`.
- If you see `SW registration failed` or `Code app failed to load` errors in the Power Apps player, confirm the host detection and skip behavior rather than attempting to force registration.

## Deployment notes 🔁
- `power.config.json` was scaffolded by `pac code init` and committed; set `environmentId` there (we use UAT for default). To push to a different environment: `pac code push --environment <env-id>`.
- Use `docs/config.md` for required tenant/site IDs and env var names; keep secrets out of the repo (use Key Vault or pipeline variable groups).

## Patterns & performance from PRD 🧭
- Use Insights API for recent docs (`/me/insights/used`), Search API for scoped queries, and `$select`/`$top` to keep payloads lean.
- Implement a request limiter (max 3 concurrent Graph calls), retry/backoff on 429 (honour `Retry-After`), and small client-side caching (TTL ~60s).

## Tests & QA
- Add unit tests (Vitest/Jest), accessibility checks (axe/jest-axe), and E2E (Playwright) for critical flows (Today, Reviews, Packs). Include performance smoke tests in CI where possible.

If anything above is unclear, tell me which section to expand (examples: CI YAML, local.settings sample, `fetchWithThrottleRetry` helper). Thanks!