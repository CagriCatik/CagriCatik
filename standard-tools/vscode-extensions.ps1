#Requires -Version 5.1
[CmdletBinding()]
param([switch]$PlanOnly)
$ErrorActionPreference = 'Stop'
$extensions = @(Get-Content (Join-Path $PSScriptRoot 'extensions.json') -Raw | ConvertFrom-Json)
if ($PlanOnly) { $extensions; return }

$command = Get-Command code.cmd -ErrorAction SilentlyContinue
if ($command) {
    $codePath = $command.Source
} else {
    $codePath = @(
        (Join-Path $env:LOCALAPPDATA 'Programs\Microsoft VS Code\bin\code.cmd')
        (Join-Path $env:ProgramFiles 'Microsoft VS Code\bin\code.cmd')
    ) | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
}
if (-not $codePath) { throw 'Install VS Code first, then open a new terminal.' }
$installed = @(& $codePath --list-extensions)
if ($LASTEXITCODE -ne 0) { throw 'Could not list installed VS Code extensions.' }
$failed = @()
foreach ($id in $extensions) {
    if ($id -in $installed) { Write-Host "Skipped: $id"; continue }
    & $codePath --install-extension $id
    if ($LASTEXITCODE -ne 0) { $failed += $id; Write-Warning "Failed: $id" }
}
if ($failed.Count -gt 0) {
    Write-Warning ("Failed extensions: " + ($failed -join ', '))
    exit 1
}
