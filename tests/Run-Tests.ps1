# Plain PowerShell tests (no extra modules needed). Run: ./tests/Run-Tests.ps1
$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '..'
Import-Module (Join-Path $root 'src' 'AiGovernanceKit.psm1') -Force
$failed = 0
function Assert($name, $condition) {
    if ($condition) { Write-Host "PASS  $name" -ForegroundColor Green }
    else { Write-Host "FAIL  $name" -ForegroundColor Red; $script:failed++ }
}

$anyone = [pscustomobject]@{ roles = @('read'); link = [pscustomobject]@{ scope = 'anonymous'; type = 'view' } }
$orgView = [pscustomobject]@{ roles = @('read'); link = [pscustomobject]@{ scope = 'organization'; type = 'view' } }
$orgEdit = [pscustomobject]@{ roles = @('write'); link = [pscustomobject]@{ scope = 'organization'; type = 'edit' } }
$people = [pscustomobject]@{ roles = @('read'); link = [pscustomobject]@{ scope = 'users'; type = 'view' } }
$eeeu = [pscustomobject]@{ roles = @('read'); grantedToV2 = [pscustomobject]@{ siteGroup = [pscustomobject]@{ displayName = 'Everyone except external users' } } }
$user = [pscustomobject]@{ roles = @('write'); grantedToV2 = [pscustomobject]@{ user = [pscustomobject]@{ displayName = 'Jordan Lee' } } }

Assert 'Anyone link is High'                 ((Get-PermissionRisk $anyone).Risk -eq 'High')
Assert 'Org-wide view link is Medium'        ((Get-PermissionRisk $orgView).Risk -eq 'Medium')
Assert 'Org-wide edit link is High'          ((Get-PermissionRisk $orgEdit).Risk -eq 'High')
Assert 'Specific-people link is not flagged' ($null -eq (Get-PermissionRisk $people))
Assert 'Everyone except external users is High' ((Get-PermissionRisk $eeeu).Risk -eq 'High')
Assert 'Named user grant is not flagged'     ($null -eq (Get-PermissionRisk $user))

$f = @(ConvertTo-OversharingFinding -Site 'S' -ItemPath 'a.docx' -Permissions @($anyone, $people, $user))
Assert 'Only broad permissions become findings' ($f.Count -eq 1)

$out = Join-Path ([IO.Path]::GetTempPath()) "aigk-test-$(Get-Random)"
& (Join-Path $root 'scripts' 'Get-AiOversharingReport.ps1') -SampleDataPath (Join-Path $root 'samples' 'sample-sites.json') -OutputPath $out *> $null
$csv = Get-ChildItem $out -Filter *.csv | Select-Object -First 1
$rows = @(Import-Csv $csv.FullName)
Assert 'Sample run writes a CSV'             ($null -ne $csv)
Assert 'Sample run finds 4 broad permissions' ($rows.Count -eq 4)
Assert 'Sample run flags the Anyone link'    (@($rows | Where-Object Reason -like 'Anyone link*').Count -eq 1)
Remove-Item $out -Recurse -Force

Write-Host ""
if ($failed) { Write-Host "$failed test(s) failed" -ForegroundColor Red; exit 1 } else { Write-Host 'All tests passed' -ForegroundColor Green }
