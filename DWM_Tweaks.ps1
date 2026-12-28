# Ensure the script is run as Administrator
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Error "This script must be run as an Administrator! Please restart PowerShell as Administrator."
    Exit
}

# Prompt user for action choice
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "         DWM POWERSHELL SCRIPT          " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "1. Disable DWM"
Write-Host "2. Enable DWM"
$choice = Read-Host "Please select an option (1 or 2)"

$actionRemove = $false
$valueToSet = "0"

if ($choice -eq '1') {
    Write-Host "[+] Applying DisableDWM settings..." -ForegroundColor Green
} elseif ($choice -eq '2') {
    $actionRemove = $true
    Write-Host "[-] Removing DisableDWM settings..." -ForegroundColor Yellow
} else {
    Write-Error "Invalid selection. Exiting."
    Exit
}

# Find all active video controller PNP Device IDs
$videoControllers = Get-CimInstance -ClassName Win32_VideoController | 
    Select-Object -ExpandProperty PNPDeviceID | 
    Where-Object { $_ -like "*PCI\VEN_*" }

$count = 0

foreach ($pnpId in $videoControllers) {
    $enumPath = "HKLM:\SYSTEM\ControlSet001\Enum\$pnpId"
    
    if (Test-Path $enumPath) {
        $driverValue = (Get-ItemProperty -Path $enumPath -Name "Driver" -ErrorAction SilentlyContinue).Driver
        
        if ($driverValue) {
            $classPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$driverValue"
            $umdPath   = "$classPath\UMD"

            if ($actionRemove) {
                # Remove the registry values if they exist
                if (Test-Path $classPath) {
                    Remove-ItemProperty -Path $classPath -Name "DisableDWM" -ErrorAction SilentlyContinue
                }
                if (Test-Path $umdPath) {
                    Remove-ItemProperty -Path $umdPath -Name "DisableDWM" -ErrorAction SilentlyContinue
                }
                Write-Host "Removed from: $classPath" -ForegroundColor Gray
            } 
            else {
                # Add/Set the registry values
                if (Test-Path $classPath) {
                    Set-ItemProperty -Path $classPath -Name "DisableDWM" -Value $valueToSet -Type String -Force
                }
                
                # Ensure UMD subkey exists before setting
                if (-not (Test-Path $umdPath)) {
                    New-Item -Path $umdPath -Force | Out-Null
                }
                Set-ItemProperty -Path $umdPath -Name "DisableDWM" -Value $valueToSet -Type String -Force
                
                Write-Host "Updated: $classPath" -ForegroundColor Green
            }
            $count++
        }
    }
}

Write-Host "Operation complete. Processed $count video controller driver entries." -ForegroundColor Cyan