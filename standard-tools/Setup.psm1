function Get-InstallPlan {
    param([Parameter(Mandatory)]$Catalog, [Parameter(Mandatory)][string[]]$Profile)
    $seen = @{}
    foreach ($group in $Profile) {
        if ($group -ne 'All' -and $group -notin $Catalog.PSObject.Properties.Name) {
            throw "Unknown profile: $group"
        }
    }
    foreach ($group in $Catalog.PSObject.Properties) {
        if ('All' -notin $Profile -and $group.Name -notin $Profile) { continue }
        foreach ($id in $group.Value) {
            if ($id -notmatch '^[A-Za-z0-9][A-Za-z0-9.+_-]+$') {
                throw "Invalid package ID: $id"
            }
            if ($seen.ContainsKey($id)) { continue }
            $seen[$id] = $true
            [pscustomobject]@{ Profile = $group.Name; Id = $id }
        }
    }
}

function Get-InstallStatus {
    param([int]$ExitCode)
    switch ('{0:X8}' -f $ExitCode) {
        '00000000' { 'OK' }
        '8A15002B' { 'Skipped' }
        '8A150061' { 'Skipped' }
        '8A15010D' { 'Skipped' }
        '8A150109' { 'RestartRequired' }
        '8A15010A' { 'RetryAfterRestart' }
        default { 'Failed' }
    }
}

Export-ModuleMember -Function Get-InstallPlan, Get-InstallStatus
