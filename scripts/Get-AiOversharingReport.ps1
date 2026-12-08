<#
.SYNOPSIS
  Read-only report of SharePoint and OneDrive files that Microsoft 365 Copilot could surface too widely.

.DESCRIPTION
  Copilot answers from content the signed-in user can already open. Files shared with "Anyone" links,
  organization-wide links, or the "Everyone" / "Everyone except external users" groups can therefore show
  up in Copilot answers for people who were never meant to see them.

  This script lists those permissions so site owners can clean them up before (or while) Copilot is rolled out.
  It only reads. It never changes a permission, a label, or a site setting.

.PARAMETER SampleDataPath
  Run against a JSON file instead of a tenant (no sign-in needed). See samples/sample-sites.json.

.PARAMETER SiteSearch
  Live mode: search text used to find sites (default '*', all sites the signed-in account can read).

.PARAMETER MaxItemsPerDrive
  Live mode: stop after this many files and folders per document library, to keep a first run short.

.PARAMETER OutputPath
  Folder for the CSV report. Created if missing.

.EXAMPLE
  ./scripts/Get-AiOversharingReport.ps1 -SampleDataPath ./samples/sample-sites.json

.EXAMPLE
  ./scripts/Get-AiOversharingReport.ps1 -SiteSearch 'Finance' -MaxItemsPerDrive 500
#>
[CmdletBinding()]
param(
    [string] $SampleDataPath,
    [string] $SiteSearch = '*',
    [int]    $MaxItemsPerDrive = 2000,
    [string] $OutputPath = (Join-Path $PSScriptRoot '..' 'reports')
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '..' 'src' 'AiGovernanceKit.psm1') -Force

function Get-GraphPaged([string] $Uri) {
    while ($Uri) {
        $page = Invoke-MgGraphRequest -Method GET -Uri $Uri -OutputType PSObject
        if ($page.value) { $page.value }
        $Uri = $page.'@odata.nextLink'
    }
}

$findings = [System.Collections.Generic.List[object]]::new()

if ($SampleDataPath) {
    Write-Host "Sample mode: reading $SampleDataPath (no tenant connection)" -ForegroundColor Cyan
    $data = Get-Content $SampleDataPath -Raw | ConvertFrom-Json
    foreach ($site in $data.sites) {
        foreach ($item in $site.items) {
            ConvertTo-OversharingFinding -Site $site.name -ItemPath $item.path -Permissions $item.permissions |
                ForEach-Object { $findings.Add($_) }
        }
    }
}
else {
    # Delegated, read-only scopes. The report only covers what the signed-in account can see,
    # so run it with an account that can read the sites you want to review.
    Connect-MgGraph -Scopes 'Sites.Read.All', 'Files.Read.All' -NoWelcome
    $sites = Get-GraphPaged "https://graph.microsoft.com/v1.0/sites?search=$([uri]::EscapeDataString($SiteSearch))"
    foreach ($site in $sites) {
        Write-Host "Scanning $($site.displayName)" -ForegroundColor Gray
        foreach ($drive in Get-GraphPaged "https://graph.microsoft.com/v1.0/sites/$($site.id)/drives") {
            $queue = [System.Collections.Generic.Queue[object]]::new()
            $queue.Enqueue(@{ Id = 'root'; Path = '' })
            $seen = 0
            while ($queue.Count -gt 0 -and $seen -lt $MaxItemsPerDrive) {
                $folder = $queue.Dequeue()
                $children = Get-GraphPaged "https://graph.microsoft.com/v1.0/drives/$($drive.id)/items/$($folder.Id)/children?`$select=id,name,folder"
                foreach ($child in $children) {
                    $seen++
                    $path = "$($drive.name)$($folder.Path)/$($child.name)"
                    if ($child.folder) { $queue.Enqueue(@{ Id = $child.id; Path = "$($folder.Path)/$($child.name)" }) }
                    $perms = Get-GraphPaged "https://graph.microsoft.com/v1.0/drives/$($drive.id)/items/$($child.id)/permissions"
                    ConvertTo-OversharingFinding -Site $site.displayName -ItemPath $path -Permissions $perms |
                        ForEach-Object { $findings.Add($_) }
                    if ($seen -ge $MaxItemsPerDrive) { Write-Warning "Stopped at $MaxItemsPerDrive items in $($drive.name)"; break }
                }
            }
        }
    }
}

New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null
$csv = Join-Path $OutputPath ("ai-oversharing-{0:yyyyMMdd-HHmm}.csv" -f (Get-Date))
$findings | Export-Csv -Path $csv -NoTypeInformation

Write-Host ""
Write-Host "Findings: $($findings.Count)  (High: $(@($findings | Where-Object Risk -eq 'High').Count), Medium: $(@($findings | Where-Object Risk -eq 'Medium').Count))"
Get-RiskSummary -Findings $findings | Format-Table -AutoSize | Out-Host
Write-Host "Full report: $csv"
