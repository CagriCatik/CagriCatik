#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Import-Module (Join-Path $root 'Setup.psm1') -Force
function Assert-True($Condition, $Message) {
    if (-not $Condition) { throw $Message }
}
$catalog = Get-Content (Join-Path $root 'packages.json') -Raw | ConvertFrom-Json
$all = @(Get-InstallPlan $catalog @('All'))
$declared = @($catalog.PSObject.Properties.Value | ForEach-Object { $_ })
Assert-True ($all.Count -eq $declared.Count) 'Duplicate IDs in catalog'
Assert-True ($all.Id -contains 'Microsoft.VisualStudioCode') 'Missing VS Code'
$subset = @(Get-InstallPlan $catalog @('Development','Development'))
Assert-True ($subset.Count -eq $catalog.Development.Count) 'Repeated profile changed count'
$invalid = $false
try { Get-InstallPlan $catalog @('Unrecognized') | Out-Null } catch { $invalid = $true }
Assert-True $invalid 'Unknown profile accepted'
$duplicate = [pscustomobject]@{ First = @('Git.Git'); Second = @('git.git') }
Assert-True (@(Get-InstallPlan $duplicate @('All')).Count -eq 1) 'Duplicate not removed'
$invalid = $false
try { Get-InstallPlan ([pscustomobject]@{ Bad = @('-- bad') }) @('All') | Out-Null } catch { $invalid = $true }
Assert-True $invalid 'Invalid ID accepted'
Assert-True ((Get-InstallStatus 0) -eq 'OK') 'Success classification'
Assert-True ((Get-InstallStatus 0x8A15002B) -eq 'Skipped') 'Skip classification'
Assert-True ((Get-InstallStatus 0x8A150109) -eq 'RestartRequired') 'Restart classification'
Assert-True ((Get-InstallStatus 0x8A15010A) -eq 'RetryAfterRestart') 'Retry classification'
Assert-True ((Get-InstallStatus 1) -eq 'Failed') 'Failure classification'
Write-Host 'All plan tests passed.'
