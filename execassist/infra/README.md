# Infra Provisioning (ExecAssist)

This folder contains templates and examples for provisioning SharePoint lists, Dataverse tables, and Power Automate flows required by ExecAssist.

Quick notes:
- Site Scripts: `/infra/site-scripts/meeting-pack-sitescript.json` - creates `Meetings` and `Document Reviews` lists and enables Document Sets feature.
- PnP: `/infra/pnp/provisioning.xml` - example provisioning template for lists and fields. Use PnP PowerShell `Apply-PnPProvisioningTemplate` to apply.
- SharePoint list templates: `/infra/sharepoint/*.json` - list definitions that can be applied via PnP or SharePoint REST.
- Convenience scripts:
  - `/infra/scripts/apply-provisioning.ps1` - PowerShell helper to apply PnP templates or register site scripts/designs (see comments for admin steps).
  - `/infra/scripts/create-and-provision-site.ps1` - Full flow to create a new site collection (tenant admin), enable Document Sets, and apply the PnP provisioning template. Run from a tenant admin account with `PnP.PowerShell` installed.
  - Supports three auth modes:
    1. Interactive tenant admin: omit `-ClientId` and `-ClientSecret` and run `Connect-PnPOnline -Interactive`.
    2. Delegated interactive with custom client id: pass `-ClientId <id>` (requires public client flows or proper redirect URIs and admin consent).
    3. App-only (recommended for automation): pass `-ClientId <id> -ClientSecret <secret> -Tenant <tenantId>` (requires Application permissions such as `Sites.FullControl.All` and admin consent). Use the client secret securely (env vars or secret stores).
  - Example (app-only, non-interactive):
    ```powershell
    $env:AZ_CLIENT_SECRET = '<secret>'
    .\create-and-provision-site.ps1 -TenantAdminUrl 'https://<tenant>-admin.sharepoint.com' -SiteUrl 'https://<tenant>.sharepoint.com/sites/ExecAssist' -Owner 'admin@tenant' -ClientId '<clientId>' -ClientSecret $env:AZ_CLIENT_SECRET -Tenant '<tenantId>' -ApplyTemplate
    ```
- Dataverse tables: `/infra/dataverse/*.table.json` - examples of table schemas; import via solutions or Power Platform CLI.
- API: `/api/graph-proxy` - sample Azure Functions proxy for Microsoft Graph. Replace token handling with Managed Identity retrieval in production.

Deployment hints
- Use `Connect-PnPOnline` + `Apply-PnPProvisioningTemplate` for PnP templates.
- For site scripts: use `Add-SPOSiteScript` and `Add-SPOSiteDesign` (or PowerShell `Invoke-SPOSiteDesign` in target tenant).
- For Dataverse tables: use Power Platform solution export/import or Power Platform CLI commands when available.

If you'd like, I can:
- Add a PowerShell script to apply the site script and provisioning template; or
- Generate a Power Platform solution export for the Dataverse tables.

Tell me which of the above you'd like me to implement next and provide any tenant/site/list IDs if you want me to customize the templates.