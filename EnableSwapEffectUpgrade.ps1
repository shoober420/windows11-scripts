# Get PCI video controllers, explicitly filtering out integrated Intel graphics and basic display adapters
$controllers = Get-CimInstance Win32_VideoController | Where-Object { 
    $_.PNPDeviceID -like '*PCI*' -and 
    $_.Name -notmatch 'Intel\(R\)\s*(HD|UHD|Iris)\s*Graphics' -and
    $_.Name -notmatch 'Microsoft Basic Display Adapter'
}

$updated = $false

foreach ($controller in $controllers) {
    Write-Host "Targeting Dedicated GPU: $($controller.Name)" -ForegroundColor Cyan
    Write-Host "PNPDeviceID: $($controller.PNPDeviceID)" -ForegroundColor DarkGray

    # Split the PNPDeviceID using underscore and ampersand as delimiters
    $tokens = $controller.PNPDeviceID.Split('_&')

    if ($tokens.Count -ge 6) {
        $b = $tokens[1] # Vendor ID (VEN)
        $d = $tokens[3] # Device ID (DEV)
        $f = $tokens[5] # Subsystem ID (SUBSYS)

        $regPath = "HKCU:\Software\Microsoft\DirectX\UserGpuPreferences"
        
        if (-not (Test-Path $regPath)) {
            New-Item -Path $regPath -Force | Out-Null
        }

        $valData = "HighPerfAdapter=$b&$d&$f;AutoHDREnable=0;VRROptimizeEnable=0;SwapEffectUpgradeEnable=1"
        Set-ItemProperty -Path $regPath -Name "DirectXUserGlobalSettings" -Value $valData
        
        Write-Host "--> Success! Set DirectXUserGlobalSettings to: $valData" -ForegroundColor Green
        $updated = $true
        break # Stop after configuring the dedicated GPU
    } else {
        Write-Host "--> Skipped: Not enough tokens found in PNPDeviceID." -ForegroundColor Yellow
    }
}

if (-not $updated) {
    Write-Error "No dedicated GPU could be automatically matched."
}

# Turn On or Off Optimizations for Windowed Games
$graphicsSettingsPath = "HKCU:\Software\Microsoft\DirectX\GraphicsSettings"
if (-not (Test-Path $graphicsSettingsPath)) {
    New-Item -Path $graphicsSettingsPath -Force | Out-Null
}
Set-ItemProperty -Path $graphicsSettingsPath -Name "SwapEffectUpgradeCache" -Value 1 -Type DWord

# Disable HDR Video Streaming
$videoSettingsPath = "HKCU:\Software\Microsoft\Windows\CurrentVersion\VideoSettings"
if (-not (Test-Path $videoSettingsPath)) {
    New-Item -Path $videoSettingsPath -Force | Out-Null
}
Set-ItemProperty -Path $videoSettingsPath -Name "EnableHDRForPlayback" -Value 0 -Type DWord
Set-ItemProperty -Path $videoSettingsPath -Name "DisableHDROnBattery" -Value 1 -Type DWord

# Display Video Controller Info
Get-CimInstance Win32_VideoController | Select-Object PNPDeviceID, Name | Format-Table -AutoSize

# Pause equivalent
Write-Host "Press any key to continue..." -ForegroundColor Yellow
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")