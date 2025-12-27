# Configuration & Deployment Checklist

This file lists the tenant/site IDs, environment variables, and deployment settings used by this project. It is a **template** for teams to copy, fill, and store secrets securely (do not commit secrets to the repo).

## High-level notes
- Frontend is a Vite app (`pnpm dev`, `pnpm build`). Use `VITE_` env vars for values that must be baked into the client at build-time.
- Backend façade (recommended) lives as Azure Functions (Node/TS v4) under `/api` (not present in this repo by default). Use Managed Identity in production; for local runs you may use a service principal for Graph calls.
- Provisioning (Site Scripts, PnP JSON) should live under `/infra` and is used to enable Document Sets and create lists/libraries.

## Required configuration values (add to your environment store)
- AZURE_SUBSCRIPTION_ID: Azure subscription where Functions and infra are deployed
- AZURE_RESOURCE_GROUP: Resource group for Functions & infra
- AZURE_FUNCTIONAPP_NAME: Name of the Azure Functions App (used for deploy)
- AZURE_TENANT_ID: Tenant ID (used for service principal or local auth)
- AZURE_CLIENT_ID: Service principal client id (local/dev only; prefer Managed Identity)
- AZURE_CLIENT_SECRET: Service principal secret (local/dev only)
- STORAGE_ACCOUNT: Storage account for Function app (or AzureWebJobsStorage connection string)

- VITE_API_BASE: Base URL for backend façade (e.g., `https://<your-functions>.azurewebsites.net/api`)
- GRAPH_SITE_ID: (Optional) SharePoint site id used for Reviews/Packs operations
- REVIEWS_LIST_ID: (Optional) SharePoint list id for Document Reviews
- PACKS_LIBRARY_ID: (Optional) SharePoint library id used for Meeting Packs
- POWERAPPS_ENVIRONMENT_ID: (Optional) target Power Apps environment id for `pac code push`

## Local development tips
- Frontend: create `.env.local` in the project root and add `VITE_API_BASE=http://localhost:7071/api` (or your functions URL). Do NOT check `.env.local` into source control.
- Control service worker registration: add `VITE_ENABLE_SW=false` in `.env.local` to disable registering the service worker for Power Apps deployments; set to `true` (default) for public hosting where SW is desired. See `.env.example`.
- Azure Functions (local): use `local.settings.json` under your Functions project with keys like `AzureWebJobsStorage`, `FUNCTIONS_WORKER_RUNTIME= node`, and any Graph auth vars necessary for local service principal auth.
- To authenticate `pac` CLI for pushing to Power Apps: run `pac auth create --deviceCode` and follow the device code flow.

## Deployment checklist (before `pac code push` or Functions deploy)
- [ ] Confirm tenant/site IDs and list/library IDs are correct for target env
- [ ] Confirm least-privilege Graph permissions have been granted to the identity used (Managed Identity or service principal)
- [ ] Store secrets in Azure Key Vault / Azure DevOps variable group / GitHub secrets — do not store in repo
- [ ] Provision Document Set content types and lists using `/infra` Site Scripts or PnP templates
- [ ] Run smoke test: `pnpm build && pnpm preview` and verify key flows (Today, Reviews, Packs)

## Owner & Contacts
- Product & owner: Paul Murphy (repo owner; see `docs/PRD.md`) — ask for site IDs, tenant IDs, and any tenant-specific provisioning rules.

---

If you want, I can add a small `templates/local.settings.sample.json` and `.env.example` to the repo to make local setup copy-and-fill friendly.