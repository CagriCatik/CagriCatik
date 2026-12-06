#Requires -Version 5.1
$ErrorActionPreference = 'Stop'
Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, BuildNumber | Format-List
Get-CimInstance Win32_Processor | Select-Object Name, NumberOfCores, NumberOfLogicalProcessors | Format-List
Get-CimInstance Win32_PhysicalMemory | Select-Object Manufacturer, Capacity, ConfiguredClockSpeed | Format-List
Get-PhysicalDisk | Select-Object FriendlyName, MediaType, HealthStatus, OperationalStatus, Size | Format-List
Get-CimInstance Win32_VideoController | Select-Object Name, DriverVersion | Format-List
if (Get-Command nvidia-smi.exe -ErrorAction SilentlyContinue) {
    & nvidia-smi.exe
} else {
    Write-Warning 'nvidia-smi not found. Check the NVIDIA driver.'
}
