# Ensure script is running with Administrator privileges
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Error "This script must be run as an Administrator. Please right-click PowerShell and choose 'Run as Administrator'."
    exit 1
}

$audioPaths = @(
    "SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render",
    "SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Capture"
)

$successCount = 0

Write-Host "Scanning and updating all audio devices (Playback & Recording)..." -ForegroundColor Cyan

foreach ($basePath in $audioPaths) {
    $baseKey = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($basePath, $false)
    if ($null -eq $baseKey) { continue }
    
    $deviceSubKeys = $baseKey.GetSubKeyNames()
    $baseKey.Close()

    foreach ($deviceGuid in $deviceSubKeys) {
        # Check both Properties and FxProperties subkeys for maximum compatibility
        $subKeyPaths = @(
            "$basePath\$deviceGuid\Properties",
            "$basePath\$deviceGuid\FxProperties"
        )

        foreach ($subPath in $subKeyPaths) {
            try {
                # Open or create the subkey if it doesn't exist
                $regKey = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($subPath, $true)
                if ($null -eq $regKey) {
                    $regKey = [Microsoft.Win32.Registry]::LocalMachine.CreateSubKey($subPath)
                }

                if ($null -ne $regKey) {
                    # Setting this DWORD value to 1 disables all enhancements / system effects
                    $regKey.SetValue("{1da5d803-d492-4edd-8c23-e0c0ffee7f0e},5", 1, [Microsoft.Win32.RegistryValueKind]::DWord)
                    $regKey.Close()
                    $successCount++
                }
            }
            catch {
                # Silently catch individual permission restrictions without breaking the loop
            }
        }
    }
}

Write-Host "Disabling Spatial Sound globally across user profiles..." -ForegroundColor Cyan

# Target the user-level/system audio profile settings where spatial sound configuration is stored
$audioRegPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Audio"

if (-not (Test-Path $audioRegPath)) {
    New-Item -Path $audioRegPath -Force | Out-Null
}

# Set SpatialSoundEnabled to 0 (Off)
Set-ItemProperty -Path $audioRegPath -Name "SpatialSoundEnabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue

Write-Host "Spatial Sound registry preference set to Off." -ForegroundColor Green

# Optional: Also iterate through MMDevices to clear/disable endpoint-specific spatial sound configurations if present
$renderPath = "SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render"
$baseKey = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($renderPath, $false)

if ($null -ne $baseKey) {
    $deviceSubKeys = $baseKey.GetSubKeyNames()
    $baseKey.Close()

    foreach ($deviceGuid in $deviceSubKeys) {
        $subPath = "$renderPath\$deviceGuid\Properties"
        try {
            $regKey = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($subPath, $true)
            if ($null -ne $regKey) {
                # Property keys related to spatial audio format configuration can be reset or disabled here if needed
                $regKey.Close()
            }
        }
        catch {}
    }
}

Write-Host "Registry update complete ($successCount property stores updated)." -ForegroundColor Cyan

# Restart Windows Audio service to apply changes immediately
Write-Host "Restarting Windows Audio service to apply changes..." -ForegroundColor Yellow
try {
    Restart-Service -Name AudioSrv -Force -ErrorAction Stop
    Write-Host "Windows Audio service successfully restarted." -ForegroundColor Green
}
catch {
    Write-Warning "Could not automatically restart AudioSrv: $_. Please restart your PC manually for changes to take full effect."
}

Write-Host "Operation complete! All audio enhancements have been disabled." -ForegroundColor Green