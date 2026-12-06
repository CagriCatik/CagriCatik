#Requires -Version 5.1
[CmdletBinding()]
param([switch]$CreateWorkspace)

$ErrorActionPreference = 'Stop'
$root = 'C:\Workspace'
$folders = @(
    'Development\Personal',
    'Development\Work',
    'Development\ThirdParty',
    'Development\Sandbox',
    'AI\Models\Ollama',
    'AI\Runtimes',
    'AI\Benchmarks',
    'Engineering\Simulation\Unity',
    'Engineering\Embedded\STM32'
)

if ($CreateWorkspace) {
    foreach ($folder in $folders) {
        New-Item -ItemType Directory -Path (Join-Path $root $folder) -Force | Out-Null
    }
    Write-Host "Workspace directories created (where missing): $root"
}

Write-Host '=== Workstation CLI inventory (read-only by default) ==='
$commands = @('winget','pwsh','git','gh','code','python','py','uv','uvx','node','npm.cmd','cmake','ninja','docker','ollama','nvcc','nvidia-smi','ffmpeg','adb','az','terraform','kubectl','helm','arm-none-eabi-gcc','arm-none-eabi-gdb','openocd','codex','claude','dotnet','wsl')
foreach ($cmd in $commands) {
    $found = Get-Command $cmd -ErrorAction SilentlyContinue
    [pscustomobject]@{
        Tool = $cmd
        Status = if ($found) { 'OK' } else { 'MISSING' }
        Source = if ($found) { $found.Source } else { '' }
    }
}

Write-Host '=== Persistent PATH presence (no changes) ==='
$user = [Environment]::GetEnvironmentVariable('Path','User')
$process = $env:Path
foreach ($p in @(
    "$env:LOCALAPPDATA\Microsoft\WindowsApps",
    "$env:LOCALAPPDATA\Microsoft\WinGet\Links",
    "$env:LOCALAPPDATA\Programs\Microsoft VS Code\bin",
    "$env:LOCALAPPDATA\Programs\Ollama",
    "$env:APPDATA\npm"
)) {
    [pscustomobject]@{
        Directory = $p
        Exists = Test-Path -LiteralPath $p
        InUserPath = ($user -split ';') -contains $p
        InProcessPath = ($process -split ';') -contains $p
    }
}

Write-Host 'Note: CLI detection is not a functional smoke test.'
