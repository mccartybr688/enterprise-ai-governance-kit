# Shared helpers for the Enterprise AI Governance Kit. Read-only: nothing here changes a tenant.

function Get-PermissionRisk {
    <#
      Classifies one Microsoft Graph driveItem permission.
      Returns $null when the permission is not broad (for example, a link shared with specific people).
    #>
    param([Parameter(Mandatory)] $Permission)

    $roles = @($Permission.roles) -join ','
    $canEdit = $roles -match 'write|owner'

    if ($Permission.link) {
        switch ($Permission.link.scope) {
            'anonymous' {
                return [pscustomobject]@{
                    Risk   = 'High'
                    Reason = "Anyone link ($($Permission.link.type))"
                    Fix    = 'Remove the Anyone link or replace it with a Specific people link; set the tenant default link to Specific people.'
                }
            }
            'organization' {
                return [pscustomobject]@{
                    Risk   = $(if ($canEdit -or $Permission.link.type -eq 'edit') { 'High' } else { 'Medium' })
                    Reason = "Organization-wide link ($($Permission.link.type))"
                    Fix    = 'Anyone in the company who has the link can open this, and Copilot can surface it to them once they use it. Replace with a Specific people link.'
                }
            }
        }
    }

    $grantees = @()
    foreach ($g in @($Permission.grantedToV2) + @($Permission.grantedToIdentitiesV2)) {
        if (-not $g) { continue }
        foreach ($k in 'siteGroup', 'group', 'user') {
            if ($g.$k -and $g.$k.displayName) { $grantees += $g.$k.displayName }
        }
    }
    $broad = $grantees | Where-Object { $_ -match '^Everyone( except external users)?$' }
    if ($broad) {
        return [pscustomobject]@{
            Risk   = 'High'
            Reason = "Granted to '$($broad | Select-Object -First 1)'"
            Fix    = 'Every employee can read this, so Copilot can return it to every employee. Remove the Everyone grant; use Restricted Content Discovery or Restricted Access Control on the site while owners clean up.'
        }
    }
    return $null
}

function ConvertTo-OversharingFinding {
    param(
        [Parameter(Mandatory)] [string] $Site,
        [Parameter(Mandatory)] [string] $ItemPath,
        [Parameter(Mandatory)] $Permissions
    )
    foreach ($p in @($Permissions)) {
        $risk = Get-PermissionRisk -Permission $p
        if (-not $risk) { continue }
        [pscustomobject]@{
            Site           = $Site
            Item           = $ItemPath
            Risk           = $risk.Risk
            Reason         = $risk.Reason
            Recommendation = $risk.Fix
        }
    }
}

function Get-RiskSummary {
    param([Parameter(Mandatory)] [AllowEmptyCollection()] $Findings)
    $Findings | Group-Object Site | ForEach-Object {
        [pscustomobject]@{
            Site   = $_.Name
            High   = @($_.Group | Where-Object Risk -eq 'High').Count
            Medium = @($_.Group | Where-Object Risk -eq 'Medium').Count
        }
    } | Sort-Object High, Medium -Descending
}

Export-ModuleMember -Function Get-PermissionRisk, ConvertTo-OversharingFinding, Get-RiskSummary
