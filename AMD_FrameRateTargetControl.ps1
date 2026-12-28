# # AMD Frame Rate Target Control (FRTC)
# # !!! REBOOT REQUIRED !!!

# Ensure script is run as Administrator
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Please run this script as an Administrator!" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit
}

# Enable and start WMI
Set-Service -Name "Winmgmt" -StartupType Automatic
Start-Service -Name "Winmgmt" -ErrorAction SilentlyContinue

# Helper function to find GPU Class registry paths
function Get-GpuClassPaths {
    $paths = @()
    $videoControllers = Get-CimInstance -ClassName Win32_VideoController | Where-Object { $_.PNPDeviceID -like "*PCI\VEN_*" }
    foreach ($controller in $videoControllers) {
        $enumPath = "HKLM:\SYSTEM\ControlSet001\Enum\$($controller.PNPDeviceID)"
        if (Test-Path $enumPath) {
            $driverSubKey = (Get-ItemProperty -Path $enumPath -Name "Driver" -ErrorAction SilentlyContinue).Driver
            if ($driverSubKey -match "\{.*\}") {
                $guid = $Matches[0]
                $paths += "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$guid"
            }
        }
    }
    return $paths | Select-Object -Unique
}

# Helper function to update FRTC registry values
function Set-FrtcRegistry {
    param (
        [string]$ValueName,
        [int]$ValueData
    )
    $classPaths = Get-GpuClassPaths
    if ($classPaths.Count -eq 0) {
        Write-Host "No matching GPU class registry paths found." -ForegroundColor Yellow
        return
    }

    foreach ($path in $classPaths) {
        if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
        Set-ItemProperty -Path $path -Name $ValueName -Value $ValueData -Type DWord

        $umdPath = "$path\UMD"
        if (-not (Test-Path $umdPath)) { New-Item -Path $umdPath -Force | Out-Null }
        Set-ItemProperty -Path $umdPath -Name $ValueName -Value $ValueData -Type DWord
    }
}

# --- Menu 1: FRTC State ---
Write-Host ""
Write-Host "AMD Frame Rate Target Control (FRTC)"
Write-Host ""
Write-Host "1. FRTC ON"
Write-Host "2. FRTC OFF"
Write-Host "C. Cancel"
Write-Host ""
$choice1 = Read-Host "Choose an option"

switch ($choice1.ToUpper()) {
    '1' {
        Write-Host "User chose FRTC ON"
        Set-FrtcRegistry -ValueName "KMD_FRTEnabled" -ValueData 1
    }
    '2' {
        Write-Host "User chose FRTC OFF"
        Set-FrtcRegistry -ValueName "KMD_FRTEnabled" -ValueData 0
    }
    'C' {
        Write-Host "User chose to cancel."
        exit
    }
    default {
        Write-Host "User bailed out."
        exit
    }
}

# --- Menu 2: Frame Rate Limit ---
Write-Host ""
Write-Host "FRAME RATE LIMIT"
Write-Host ""
Write-Host "1. 30 FPS"
Write-Host "2. 60 FPS"
Write-Host "3. 100 FPS"
Write-Host "4. 120 FPS"
Write-Host "5. 144 FPS"
Write-Host "6. 999 FPS (USE WITH FRTC OFF)"
Write-Host "C. Cancel"
Write-Host ""
$choice2 = Read-Host "Choose an option"

# FPS Hex values converted to decimal for PowerShell:
# 999FPS = 0x3E7 (1001) -> Wait, batch script uses 0x3E7 which is 999 in decimal? 0x3E7 hex is 3*256 + 14*16 + 7 = 768 + 224 + 7 = 999. Correct.
$fpsValue = switch ($choice2.ToUpper()) {
    '1' { 0x1E; Write-Host "User chose 30 FPS"; break }
    '2' { 0x3C; Write-Host "User chose 60 FPS"; break }
    '3' { 0x64; Write-Host "User chose 100 FPS"; break }
    '4' { 0x78; Write-Host "User chose 120 FPS"; break }
    '5' { 0x90; Write-Host "User chose 144 FPS"; break }
    '6' { 0x3E7; Write-Host "User chose 999 FPS (USE WITH FRTC OFF)"; break }
    'C' { Write-Host "User chose to cancel."; exit }
    default { Write-Host "User bailed out."; exit }
}

if ($null -ne $fpsValue) {
    Set-FrtcRegistry -ValueName "KMD_MaxFrameRateRequested" -ValueData $fpsValue
}

Write-Host ""
Write-Host "!!! REBOOT REQUIRED !!!" -ForegroundColor Red
Write-Host ""
Read-Host "Press Enter to exit"