Write-Host "=== NVIDIA GPU Tweaks ===" -ForegroundColor Cyan
Write-Host "Works only on NVIDIA GPUs (or AMD/NVIDIA combo laptops)[cite: 1]." -ForegroundColor Yellow
Write-Host "RECOMMENDED TO DISABLE ONBOARD INTEGRATED GPU IN BIOS AND DEVICE MANAGER AND USE DEDICATED GPU ONLY[cite: 1]" -ForegroundColor Yellow
Write-Host "IMPROVE LATENCY AT THE COST OF LITTLE LESS FPS[cite: 1]" -ForegroundColor Yellow
Read-Host "Press Enter to continue..."

# Enable and start WMI
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Winmgmt" -Name "Start" -Value 2 -Type DWord
Set-Service -Name "winmgmt" -StartupType Automatic
Start-Service -Name "winmgmt" -ErrorAction SilentlyContinue

# Find NVIDIA class GUIDs dynamically
Write-Host "Locating NVIDIA video controller class GUIDs..."
$pnpDeviceIDs = Get-CimInstance Win32_VideoController | Select-Object -ExpandProperty PNPDeviceID | Where-Object { $_ -like "*PCI\VEN_*" }
$classGuids = foreach ($id in $pnpDeviceIDs) {
    $enumPath = "HKLM:\SYSTEM\ControlSet001\Enum\$id"
    if (Test-Path $enumPath) {
        $driverStr = (Get-ItemProperty -Path $enumPath -Name "Driver" -ErrorAction SilentlyContinue).Driver
        if ($driverStr -match '(\{.*?\})') {
            $matches[1]
        }
    }
}
$classGuids = $classGuids | Select-Object -Unique

foreach ($guid in $classGuids) {
    $classPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$guid"
    if (Test-Path $classPath) {
        Write-Host "Applying tweaks to Class GUID path: $classPath" -ForegroundColor Green
        
        $regTweaks = @{
            "RMHdcpKeyglobZero"                    = 1
            "DisableOverlay"                       = 1
            "D3PCLatency"                          = 1
            "LOWLATENCY"                           = 1
            "Node3DLowLatency"                     = 1
            "PciLatencyTimerControl"               = 32 # 0x00000020
            "RmGspcMaxFtuS"                        = 1
            "RmGspcMinFtuS"                        = 1
            "RmGspcPerioduS"                       = 1
            "RMLpwrEiIdleThresholdUs"              = 1
            "RMLpwrGrIdleThresholdUs"              = 1
            "RMLpwrGrRgIdleThresholdUs"            = 1
            "RMLpwrMsIdleThresholdUs"              = 1
            "VRDirectFlipDPCDelayUs"               = 1
            "VRDirectFlipTimingMarginUs"           = 1
            "VRDirectJITFlipMsHybridFlipDelayUs"   = 1
            "vrrCursorMarginUs"                    = 1
            "vrrDeflickerMarginUs"                 = 1
            "vrrDeflickerMaxUs"                    = 1
            "PowerMizerEnable"                     = 0
            "PowerMizerLevel"                      = 0
            "PowerMizerLevelAC"                    = 0
            "TCCSupported"                         = 0
            "Acceleration.Level"                   = 0
            "DesktopStereoShortcuts"               = 0
            "NVDeviceSupportKFilter"               = 0
            "RmCacheLoc"                           = 0
            "RmFbsrPagedDMA"                       = 0 # Set to 0 later in script block
            "TrackResetEngine"                     = 0
            "ValidateBlitSubRects"                 = 0
            "AllowDeepCStates"                     = 0
            "NoFastLinkTrainingForeDP"             = 0
            "PreferSystemMemoryContiguous"         = 1
            "DisablePFonDP"                        = 1
            "AdaptiveVsyncEnable"                  = 0
            "BuffersInFlight"                      = 4096
            "DisableAcpPowerGating"                = 1
            "DisableAllClockGating"                = 1
            "DisableAsyncPstates"                  = 1
            "DisableBlockWrite"                    = 0
            "DisableCpPowerGating"                 = 1
            "DisableDMACopy"                       = 1
            "DisableDrmdmaPowerGating"             = 1
            "DisableDynamicPstate"                 = 1
            "DisableGDIAcceleration"               = 0
            "DisableGDSPowerGating"                = 1
            "DisableGfxCGPowerGating"              = 1
            "DisableGfxClockGating"                = 1
            "DisableGFXPipelinePowerGating"        = 1
            "DisableGmcPowerGating"                = 1
            "DisableHdpClockPowerGating"           = 1
            "DisableHdpMGClockGating"              = 1
            "DisableKmRender"                      = 0
            "DisableKmRenderBoost"                 = 0
            "DisableOverclockedPstates"            = 1
            "DisablePowerGating"                   = 1
            "DisableSamuClockGating"               = 1
            "DisableSysClockGating"                = 1
            "DisableUVDPowerGating"                = 1
            "DisableVceClockGating"                = 1
            "DisableWriteCombining"                = 1
            "DisableXdmaPowerGating"               = 1
            "DisableXdmaSclkGating"                = 1
            "Disable_OverlayDSQualityEnhancement"  = 1
            "DpiMapIommuContiguous"                = 1
            "EnableAggressivePStateBoost"          = 1
            "EnableAggressivePStateOnly"           = 1
            "EnableDirectFlip"                     = 1
            "EnableIndependentFlip"                = 1
            "EnablePerformanceMode"                = 1
            "EnableRuntimePowerManagement"         = 0
            "EnableUlps"                           = 0
            "FlTransitionLatency"                  = 1
            "MonitorLatencyTolerance"              = 1
            "MonitorRefreshLatencyTolerance"       = 1
            "PowerSavingTweaks"                    = 0
            "PP_SclkDeepSleepDisable"              = 1
            "PP_ThermalAutoThrottlingEnable"       = 0
            "PrimaryPushBufferSize"                = 1
            "RmClkPowerOffDramPllWhenUnused"       = 0
            "RMDeepLlEntryLatencyUsec"             = 1
            "RMDisablePostL2Compression"           = 1
            "RmDisableRegistryCaching"             = 1
            "RmGpsPsEnablePerCpuCoreDpc"           = 1
            "StutterMode"                          = 0
            "UseGpuTimer"                          = 1
            "EnableSystemMemoryTiling"             = 0
            "ENABLE_OCA_LOGGING"                   = 0
            "PCIEPowerControl"                     = 0
            "PCIEPowerControl_8086191f50001458"    = 0
            "RMClkSlowDown"                        = 0
            "RMDisableGpuASPMFlags"                = 1
            "RmDisableHdcp22"                      = 1
            "RMEnableASPMAtLoad"                   = 0
            "RMEnableASPMDT"                       = 0
            "RmMIONoPowerOff"                      = 1
            "RmPerfRatedTdpLimit"                  = 0
            "RMSkipHdcp22Init"                     = 1
            "RmWotHdcpEnable"                      = 0
            "RMDeepL1EntryLatencyUsec"             = 1
            "EnableCoreSlowdown"                   = 0
            "EnableMClkSlowdown"                   = 0
            "EnableNVClkSlowdown"                  = 0
            "RmDisableHwFaultBuffer"               = 1
            "KMD_EnableGDIAcceleration"            = 1
            "NVFBCEnable"                          = 1
            "DisableBugcheckCallback"              = 1
            "RmRcWatchdog"                         = 0
            "RMCtxswLog"                           = 0
            "EnableMidGfxpSharedBuffer"            = 1
            "RmEnableHda"                          = 0
            "EnableHDAudioD3Cold"                  = 0
        }

        foreach ($key in $regTweaks.Keys) {
            Set-ItemProperty -Path $classPath -Name $key -Value $regTweaks[$key] -Type DWord -ErrorAction SilentlyContinue
        }

        # NVIDIA HD audio power settings under class path
        $powerSettingsPath = "$classPath\PowerSettings"
        if (-not (Test-Path $powerSettingsPath)) { New-Item -Path $powerSettingsPath -Force | Out-Null }
        Set-ItemProperty -Path $powerSettingsPath -Name "ConservationIdleTime" -Value 0 -Type DWord -ErrorAction SilentlyContinue
        Set-ItemProperty -Path $powerSettingsPath -Name "IdlePowerState" -Value 0 -Type DWord -ErrorAction SilentlyContinue
        Set-ItemProperty -Path $powerSettingsPath -Name "PerformanceIdleTime" -Value 0 -Type DWord -ErrorAction SilentlyContinue
    }
}

# NVIDIA Service Tweaks (nvlddmkm)
Write-Host "Applying NVIDIA service tweaks..." -ForegroundColor Green
$nvlddmkmPath = "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm"
if (Test-Path $nvlddmkmPath) {
    $serviceTweaks = @{
        "NVFBCEnable"                         = 1
        "DisableWriteCombining"               = 1
        "RmGpsPsEnablePerCpuCoreDpc"          = 1
        "PreferSystemMemoryContiguous"        = 1
        "PrimaryPushBufferSize"               = 1
        "EnablePerformanceMode"               = 1
        "DisableBugcheckCallback"             = 1
        "EnableMidGfxpSharedBuffer"           = 1
        "RMHdcpKeyglobZero"                   = 1
        "DisableOverlay"                      = 1
        "DisableDynamicPstate"                = 1
        "D3PCLatency"                         = 1
        "F1TransitionLatency"                 = 1
        "LOWLATENCY"                          = 1
        "Node3DLowLatency"                    = 1
        "PciLatencyTimerControl"              = 32
        "RMDeepL1EntryLatencyUsec"            = 1
        "RmGspcMaxFtuS"                       = 1
        "RmGspcMinFtuS"                       = 1
        "RmGspcPerioduS"                      = 1
        "RMLpwrEiIdleThresholdUs"             = 1
        "RMLpwrGrIdleThresholdUs"             = 1
        "RMLpwrGrRgIdleThresholdUs"           = 1
        "RMLpwrMsIdleThresholdUs"             = 1
        "VRDirectFlipDPCDelayUs"              = 1
        "VRDirectFlipTimingMarginUs"          = 1
        "VRDirectJITFlipMsHybridFlipDelayUs"  = 1
        "vrrCursorMarginUs"                   = 1
        "vrrDeflickerMarginUs"                = 1
        "vrrDeflickerMaxUs"                   = 1
        "PowerMizerEnable"                    = 0
        "PowerMizerLevel"                     = 0
        "PowerMizerLevelAC"                   = 0
        "TCCSupported"                        = 0
        "DesktopStereoShortcuts"              = 0
        "NVDeviceSupportKFilter"              = 0
        "RmCacheLoc"                          = 0
        "RmFbsrPagedDMA"                      = 0
        "TrackResetEngine"                    = 0
        "ValidateBlitSubRects"                = 0
        "AllowDeepCStates"                    = 0
        "NoFastLinkTrainingForeDP"            = 0
        "DisablePFonDP"                       = 1
        "AdaptiveVsyncEnable"                 = 0
        "BuffersInFlight"                     = 4096
        "DisableAcpPowerGating"               = 1
        "DisableAllClockGating"               = 1
        "DisableAsyncPstates"                 = 1
        "DisableBlockWrite"                   = 0
        "DisableCpPowerGating"                = 1
        "DisableDMACopy"                      = 1
        "DisableDrmdmaPowerGating"            = 1
        "DisableGDIAcceleration"              = 0
        "DisableGDSPowerGating"               = 1
        "DisableGfxCGPowerGating"             = 1
        "DisableGfxClockGating"               = 1
        "DisableGFXPipelinePowerGating"       = 1
        "DisableGmcPowerGating"               = 1
        "DisableHdpClockPowerGating"          = 1
        "DisableHdpMGClockGating"             = 1
        "DisableKmRender"                     = 0
        "DisableKmRenderBoost"                = 0
        "DisableOverclockedPstates"           = 1
        "DisablePowerGating"                  = 1
        "DisableSamuClockGating"              = 1
        "DisableSysClockGating"               = 1
        "DisableUVDPowerGating"               = 1
        "DisableVceClockGating"               = 1
        "DisableXdmaPowerGating"              = 1
        "DisableXdmaSclkGating"               = 1
        "Disable_OverlayDSQualityEnhancement" = 1
        "DpiMapIommuContiguous"               = 1
        "EnableAggressivePStateBoost"         = 1
        "EnableAggressivePStateOnly"          = 1
        "EnableDirectFlip"                    = 1
        "EnableIndependentFlip"               = 1
        "EnableRuntimePowerManagement"        = 0
        "EnableUlps"                          = 0
        "MonitorLatencyTolerance"             = 1
        "MonitorRefreshLatencyTolerance"      = 1
        "PowerSavingTweaks"                   = 0
        "PP_SclkDeepSleepDisable"             = 1
        "PP_ThermalAutoThrottlingEnable"      = 0
        "RmClkPowerOffDramPllWhenUnused"      = 0
        "RMDeepLlEntryLatencyUsec"            = 1
        "RMDisablePostL2Compression"          = 1
        "RmDisableRegistryCaching"            = 1
        "StutterMode"                         = 0
        "UseGpuTimer"                         = 1
        "EnableSystemMemoryTiling"            = 0
        "ENABLE_OCA_LOGGING"                  = 0
        "PCIEPowerControl"                    = 0
        "PCIEPowerControl_8086191f50001458"   = 0
        "RMClkSlowDown"                       = 0
        "RMDisableGpuASPMFlags"               = 1
        "RmDisableHdcp22"                     = 1
        "RMEnableASPMAtLoad"                  = 0
        "RMEnableASPMDT"                      = 0
        "RmMIONoPowerOff"                     = 1
        "RmPerfRatedTdpLimit"                 = 0
        "RMSkipHdcp22Init"                    = 1
        "RmWotHdcpEnable"                     = 0
        "EnableCoreSlowdown"                  = 0
        "EnableMClkSlowdown"                  = 0
        "EnableNVClkSlowdown"                 = 0
        "RmDisableHwFaultBuffer"              = 1
        "KMD_EnableGDIAcceleration"           = 1
        "RmRcWatchdog"                        = 0
        "RMCtxswLog"                          = 0
        "RmEnableHda"                         = 0
        "EnableHDAudioD3Cold"                 = 0
        "AllowMaxPerf"                        = 1
        "EnableMemoryTiling"                  = 0
    }

    foreach ($key in $serviceTweaks.Keys) {
        Set-ItemProperty -Path $nvlddmkmPath -Name $key -Value $serviceTweaks[$key] -Type DWord -ErrorAction SilentlyContinue
    }
}

# Subkeys under nvlddmkm
$ftsPath = "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm\FTS"
if (-not (Test-Path $ftsPath)) { New-Item -Path $ftsPath -Force | Out-Null }
Set-ItemProperty -Path $ftsPath -Name "EnableRID61684" -Value 1 -Type DWord -ErrorAction SilentlyContinue
Set-ItemProperty -Path $ftsPath -Name "EnableRID73779" -Value 1 -Type DWord -ErrorAction SilentlyContinue
Set-ItemProperty -Path $ftsPath -Name "EnableRID73780" -Value 1 -Type DWord -ErrorAction SilentlyContinue
Set-ItemProperty -Path $ftsPath -Name "EnableRID74361" -Value 1 -Type DWord -ErrorAction SilentlyContinue
Set-ItemProperty -Path $ftsPath -Name "EnableGR535" -Value 0 -Type DWord -ErrorAction SilentlyContinue

$nvapiPath = "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm\NVAPI"
if (-not (Test-Path $nvapiPath)) { New-Item -Path $nvapiPath -Force | Out-Null }
Set-ItemProperty -Path $nvapiPath -Name "RmGpsPsEnablePerCpuCoreDpc" -Value 1 -Type DWord -ErrorAction SilentlyContinue

$nvtweakPath = "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm\Global\NVTweak"
if (-not (Test-Path $nvtweakPath)) { New-Item -Path $nvtweakPath -Force | Out-Null }
Set-ItemProperty -Path $nvtweakPath -Name "RmGpsPsEnablePerCpuCoreDpc" -Value 1 -Type DWord -ErrorAction SilentlyContinue
Set-ItemProperty -Path $nvtweakPath -Name "DisplayPowerSaving" -Value 0 -Type DWord -ErrorAction SilentlyContinue

$startupPath = "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm\Global\Startup"
if (-not (Test-Path $startupPath)) { New-Item -Path $startupPath -Force | Out-Null }
Set-ItemProperty -Path $startupPath -Name "SendTelemetryData" -Value 0 -Type DWord -ErrorAction SilentlyContinue

# Container Local System Plugin
$containerPluginPath = "HKLM:\SYSTEM\ControlSet001\Services\NVDisplay.ContainerLocalSystem\LocalSystem\NvcDispCorePlugin"
if (-not (Test-Path $containerPluginPath)) { New-Item -Path $containerPluginPath -Force | Out-Null }
Set-ItemProperty -Path $containerPluginPath -Name "DisableLoad" -Value 1 -Type DWord -ErrorAction SilentlyContinue
Set-ItemProperty -Path $containerPluginPath -Name "LogLevel" -Value 0 -Type DWord -ErrorAction SilentlyContinue

# NVIDIA Corporation Global FTS
$corpFtsPath = "HKLM:\SOFTWARE\NVIDIA Corporation\Global\FTS"
if (-not (Test-Path $corpFtsPath)) { New-Item -Path $corpFtsPath -Force | Out-Null }
Set-ItemProperty -Path $corpFtsPath -Name "EnableRID44231" -Value 0 -Type DWord -ErrorAction SilentlyContinue
Set-ItemProperty -Path $corpFtsPath -Name "EnableRID64640" -Value 0 -Type DWord -ErrorAction SilentlyContinue
Set-ItemProperty -Path $corpFtsPath -Name "EnableRID66610" -Value 0 -Type DWord -ErrorAction SilentlyContinue

# Disable NVIDIA Telemetry & Tray Icon / Run keys
Write-Host "Disabling NVIDIA Telemetry and Startup items..." -ForegroundColor Green
$runPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
if (Test-Path $runPath) {
    Remove-ItemProperty -Path $runPath -Name "NvBackend" -ErrorAction SilentlyContinue
}

$clientPath = "HKLM:\SOFTWARE\NVIDIA Corporation\NvControlPanel2\Client"
if (-not (Test-Path $clientPath)) { New-Item -Path $clientPath -Force | Out-Null }
Set-ItemProperty -Path $clientPath -Name "OptInOrOutPreference" -Value 0 -Type DWord -ErrorAction SilentlyContinue

# Disable Scheduled Tasks
$scheduledTasks = @(
    "NvTmRep_CrashReport1_{B2FE1952-0186-46C3-BAEC-A80AA35AC5B8}",
    "NvTmRep_CrashReport2_{B2FE1952-0186-46C3-BAEC-A80AA35AC5B8}",
    "NvTmRep_CrashReport3_{B2FE1952-0186-46C3-BAEC-A80AA35AC5B8}",
    "NvTmRep_CrashReport4_{B2FE1952-0186-46C3-BAEC-A80AA35AC5B8}",
    "NvDriverUpdateCheckDaily_{B2FE1952-0186-46C3-BAEC-A80AA35AC5B8}",
    "NVIDIA GeForce Experience SelfUpdate_{B2FE1952-0186-46C3-BAEC-A80AA35AC5B8}",
    "NvTmMon_{B2FE1952-0186-46C3-BAEC-A80AA35AC5B8}"
)

foreach ($task in $scheduledTasks) {
    Disable-ScheduledTask -TaskName $task -ErrorAction SilentlyContinue
}

# Graphics Drivers DPC Settings
$graphicsDriversPath = "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers"
if (Test-Path $graphicsDriversPath) {
    Set-ItemProperty -Path $graphicsDriversPath -Name "RmGpsPsEnablePerCpuCoreDpc" -Value 1 -Type DWord -ErrorAction SilentlyContinue
}

$graphicsPowerPath = "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Power"
if (-not (Test-Path $graphicsPowerPath)) { New-Item -Path $graphicsPowerPath -Force | Out-Null }
Set-ItemProperty -Path $graphicsPowerPath -Name "RmGpsPsEnablePerCpuCoreDpc" -Value 1 -Type DWord -ErrorAction SilentlyContinue

# Disable NVIDIA tray icon
$nvTrayPath = "HKLM:\SOFTWARE\NVIDIA Corporation\NvTray"
if (-not (Test-Path $nvTrayPath)) { New-Item -Path $nvTrayPath -Force | Out-Null }
Set-ItemProperty -Path $nvTrayPath -Name "StartOnLogin" -Value 0 -Type DWord -ErrorAction SilentlyContinue

# Use Advanced 3D Settings
$cuNvtweakPath = "HKCU:\Software\NVIDIA Corporation\Global\NVTweak"
if (-not (Test-Path $cuNvtweakPath)) { New-Item -Path $cuNvtweakPath -Force | Out-Null }
Set-ItemProperty -Path $cuNvtweakPath -Name "Gestalt" -Value 2 -Type DWord -ErrorAction SilentlyContinue

# Execute external DSC Tweak script if present
if (Test-Path ".\NV_DSCTweak.ps1") {
    & ".\NV_DSCTweak.ps1"
} elseif (Test-Path ".\NV_DSCTweak.bat") {
    & "cmd.exe" /c "NV_DSCTweak.bat"
}

Write-Host "=== NVIDIA GPU Tweaks Completed Successfully ===" -ForegroundColor Cyan
Read-Host "Press Enter to exit..."