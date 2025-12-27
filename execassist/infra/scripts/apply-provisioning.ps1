<#
  Apply provisioning templates for ExecAssist

  Usage examples:
    # Apply PnP template to a site
    ./apply-provisioning.ps1 -SiteUrl "https://contoso.sharepoint.com/sites/ExecAssist" -ApplyPnP

    # Register site script & site design (requires SharePoint admin privileges)
    ./apply-provisioning.ps1 -RegisterSiteScript

  Notes:
  - `Apply-PnPProvisioningTemplate` requires PnP.PowerShell (Install-Module PnP.PowerShell)
  - Registering site scripts/designs requires SharePoint Online admin permissions and SharePoint Online Management Shell cmdlets
#>
param(
  [Parameter(Mandatory=$true)]
  [string]$SiteUrl,

  [switch]$ApplyPnP,
  [switch]$RegisterSiteScript
)

if ($ApplyPnP) {
  Write-Host "Connecting to $SiteUrl and applying PnP provisioning template..."
  Connect-PnPOnline -Url $SiteUrl -Interactive
  Apply-PnPProvisioningTemplate -Path "$(Resolve-Path "$(Split-Path -Parent $MyInvocation.MyCommand.Path)/../pnp/provisioning.xml")"
  Write-Host "PnP provisioning applied."
}

if ($RegisterSiteScript) {
  Write-Host "Registering site script and design (requires SPO admin)..."
  # Load SharePoint Online Management Shell module
  # Example flow (these cmdlets require SPO admin context):
  # $script = Get-Content -Path "infra/site-scripts/meeting-pack-sitescript.json" -Raw
  # $scriptId = Add-SPOSiteScript -Title "ExecAssist Meeting Pack Script" -Content $script
  # Add-SPOSiteDesign -Title "ExecAssist Meeting Pack Design" -WebTemplate "64" -SiteScripts $scriptId -Description "Apply meeting pack lists and features"
  Write-Host "Site script registration steps are commented in this script. Inspect and run the commands in an admin shell."
}

Write-Host "Done."