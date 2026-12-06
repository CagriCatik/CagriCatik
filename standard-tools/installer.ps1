#Requires -Version 5.1
[CmdletBinding()]
param(
    [ValidateSet('All','System','Development','Engineering','AI','Containers','Diagnostics','Utilities','Communication')]
    [string[]]$Profile = @('System','Development'),
    [switch]$PlanOnly
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'Setup.psm1') -Force
$catalog = Get-Content (Join-Path $PSScriptRoot 'packages.json') -Raw | ConvertFrom-Json
$plan = @(Get-InstallPlan -Catalog $catalog -Profile $Profile)
if ($PlanOnly) { $plan | Format-Table -AutoSize; return }

if (-not (Get-Command winget.exe -ErrorAction SilentlyContinue)) {
    throw 'WinGet is missing. Install/update App Installer from Microsoft Store.'
}

$logDir = Join-Path $PSScriptRoot 'logs'
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$csv = Join-Path $logDir "packages-$stamp.csv"
$results = @()
Start-Transcript -Path (Join-Path $logDir "packages-$stamp.txt") | Out-Null
try {
    & winget.exe source update --name winget --disable-interactivity
    if ($LASTEXITCODE -ne 0) { throw "WinGet source update failed: $LASTEXITCODE" }

    foreach ($item in $plan) {
        Write-Host "Installing $($item.Id) [$($item.Profile)]"
        $code = $null
        try {
            & winget.exe install --id $item.Id --exact --source winget --silent --no-upgrade --accept-package-agreements --accept-source-agreements --disable-interactivity
            $code = $LASTEXITCODE
            $status = Get-InstallStatus -ExitCode $code
        } catch {
            $status = 'Failed'
            Write-Warning $_.Exception.Message
        }
        $result = [pscustomobject]@{ Profile = $item.Profile; Id = $item.Id; Status = $status; ExitCode = $code }
        $results += $result
        $result | Export-Csv -Path $csv -NoTypeInformation -Append -Encoding UTF8
        if ($status -in @('Failed','RetryAfterRestart')) { Write-Warning "$($item.Id): $status ($code)" }
    }
    $results | Format-Table -AutoSize
    Write-Host "Results: $csv"
    if ($results.Status -contains 'RestartRequired' -or $results.Status -contains 'RetryAfterRestart') {
        Write-Warning 'Restart manually, then rerun the affected profile.'
    }
} finally {
    Stop-Transcript | Out-Null
}
if ($results.Status -contains 'Failed' -or $results.Status -contains 'RetryAfterRestart') { exit 1 }
