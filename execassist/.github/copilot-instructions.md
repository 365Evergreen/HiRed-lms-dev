# Copilot instructions for execassist

Purpose: Help AI coding agents be productive in this repo by documenting the app architecture, key files, commands, and concrete examples for common edits.

## Quick facts ✅
- Tech: React + TypeScript + Vite + Fluent UI v9 (PWA)
- Package manager: pnpm (preferred), Node >= 18
- Dev server: `pnpm dev` (Vite on http://localhost:3000)
- Build: `pnpm build` / `pnpm preview`

## High-level architecture (big picture) 🔧
- Single-page React app with client-side routing in `src/router.tsx` (routes: `/today`, `/inbox`, `/tasks`, `/settings`).
- UI components live in `src/components/*`. Page containers live in `src/pages/*` and compose those components.
- Data access layer is a thin, replaceable service layer in `src/services/*` (demo implementations live in `outlook.ts` and `planner.ts`). These return Promises and use types in `src/services/types.ts`.
- PWA support: service worker at `public/sw.js` and registration in `src/pwa/register-sw.ts`. Manifest at `public/manifest.webmanifest`.
- Theming: `src/theme.ts` exports `appTheme` / `darkTheme`; FluentProvider is applied in `src/main.tsx`.

## Project-specific developer workflows ⚙️
- Install & run locally: `pnpm i && pnpm dev` (or `yarn` if needed).
- Replace demo data: update `src/services/outlook.ts` and `src/services/planner.ts` to call your backend or connectors. Prefer a backend façade (Azure Functions) to keep secrets server-side, following README guidance. See `docs/config.md` for environment names and tenant/site IDs the deploy process expects.
- Deploy as a Code App via Power Platform CLI: `pac auth create --deviceCode` then `pac code push` (see README for details).

## Conventions & patterns to follow 🧭
- Keep services small and promise-based; return shapes matching `src/services/types.ts`.
- Components are functional React components using Fluent UI `makeStyles` and `tokens` (see `src/App.tsx`).
- Use lazy loading and skeleton loaders for heavier panels (Today/Docs) to meet performance goals.
- Don’t add secrets or connector credentials to client code — use an Azure Functions façade with Managed Identity (put function code under `/api`).
- Provisioning artifacts (Site Scripts, content type JSON, PnP templates) should live in `/infra`.
- Maintain small offline cache: `public/sw.js` is cache-first for assets and network-first for navigation (see README PWA notes).

## Product intent & integration notes 🧭
- Main user-facing tabs: **Today** (calendar, urgent mail, top recent docs via Insights), **Docs** (Recent/Shared/Trending), **Reviews** (Document Reviews list with `AssignedTo` and `DueDate` fields), **Packs** (meeting packs from SharePoint libraries + event attachments).
- Graph usage patterns (follow PRD): prefer **Insights API** for recent docs (`/me/insights/used`), **Search API** for scoped file queries, and use `$select` and `$top` to reduce payloads.
- For review data use list items with `$expand=fields(select=DocumentUrl,AssignedTo,DueDate,ReviewStatus,Source)`.
- Event attachments are the primary source for pack files (`/me/events/{id}/attachments`); open links should resolve to OneDrive/SharePoint `webUrl`.
- Implement a request limiter (max 3 concurrent Graph requests) and retry/backoff on 429 (honour `Retry-After`); use Graph batching where helpful.
- Client-side caching: small datasets should be cached with a TTL ≈ 60s to balance freshness and performance.

## Backend & infra notes 🔧
- Backend façade: Azure Functions (Node/TS v4) is preferred for Graph calls; use Managed Identity where possible. Place function handlers under `/api` and tests under `/api/tests`.
- Provisioning: store Site Scripts, PnP provisioning JSON, and Document Set configuration under `/infra`.
- Automation: Power Automate flows for pack creation (triggers: Meetings list item, calendar category); flows and runbooks should be documented under `/infra/flows`.
- CI/CD: expect Azure DevOps YAML pipelines for Functions (e.g., `AzureFunctionApp@2` for deploy). Share pipeline examples or variables in repo if available.
- Security: follow least-privilege Graph delegated permissions (e.g., `Sites.Read.All`, `Files.Read`, `Calendars.Read`, `Mail.ReadBasic`, Planner/To Do scopes only as needed).

## Performance, QA & Accessibility ✅
- Performance targets from PRD: initial Today render < 2s; deferred panels should show skeletons and be ready in 3–4s.
- Accessibility: follow WCAG 2.1 AA (keyboard navigation, focus order, ARIA roles, contrast). Add automated checks (axe, jest-axe) and manual keyboard/screen reader spot checks.
- Testing: add unit tests (Vitest/Jest), integration tests, and E2E (Playwright) for critical flows (Today, Packs, Reviews). Include performance smoke tests and accessibility audits in CI where possible.

## Concrete examples (copyable) ✍️
- Replace important mail source:
  - Edit `src/services/outlook.ts` → replace demo array in `getImportantMail()` with a fetch to your backend endpoint that returns the `MailItem[]` shape (see `src/services/types.ts`).
- Add a new route/page:
  - Create `src/pages/MyPage.tsx`, add import & route to `src/router.tsx` as `<Route path="/my" element={<MyPage/>} />`.
- Theme change:
  - Modify `src/theme.ts` to export a different Fluent theme and verify `FluentProvider` in `src/main.tsx` picks it up.

## When to ask the repo owner ❓
- If you need environment variables or secrets for Graph, Power Platform, or Azure Functions (tenant IDs, client IDs, service principal credentials, Managed Identity setup) — these are not stored in the repo.
- For SharePoint/tenant specifics: request site IDs, list IDs, library names, and any tenant-level provisioning steps (Document Sets feature enablement).
- If you want to change how the app is published to Power Apps or M365 (packaging/ALM), ask for existing pipeline conventions, service connections (Azure DevOps), and DLP requirements.
- For Power Automate flows and PnP provisioning: confirm owners and the environment where flows run; ask for PnP/DevOps credentials or service accounts if provisioning will be automated.

## Merge guidance (if file exists) 🔁
- If updating an existing `.github/copilot-instructions.md`, preserve any local/organization-specific notes and append new sections under sensible headings.

If any parts are unclear or you want more examples (e.g., connector examples, preferred CI, or testing guidelines), tell me which area to expand. Thanks! ✅