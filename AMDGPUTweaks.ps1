Write-Host "AMD GPU Tweaks (PowerShell Version)" -ForegroundColor Cyan
Write-Host "Works on AMD/ATI GPUs ONLY. Also use on AMD/NVIDIA combo laptops." -ForegroundColor Yellow
Write-Host ""

# Enable and start WMI
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Winmgmt" -Name "Start" -Value 2 -Force
Set-Service -Name "winmgmt" -StartupType Automatic
Start-Service -Name "winmgmt" -ErrorAction SilentlyContinue

# Helper function to set registry keys
function Set-RegVal {
    param(
        [string]$Path,
        [string]$Name,
        [string]$Type,
        $Value
    )
    if (-not (Test-Path $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }
    try {
        switch ($Type) {
            "DWORD" {
                Set-ItemProperty -Path $Path -Name $Name -Value ([int]$Value) -Type DWord -Force -ErrorAction Stop
            }
            "SZ" {
                Set-ItemProperty -Path $Path -Name $Name -Value ([string]$Value) -Type String -Force -ErrorAction Stop
            }
            "BINARY" {
                $bytes = for ($i = 0; $i -lt $Value.Length; $i += 2) {
                    [Convert]::ToByte($Value.Substring($i, 2), 16)
                }
                Set-ItemProperty -Path $Path -Name $Name -Value $bytes -Type Binary -Force -ErrorAction Stop
            }
        }
    } catch {}
}

# Helper function to remove registry keys
function Remove-RegVal {
    param(
        [string]$Path,
        [string]$Name
    )
    if (Test-Path $Path) {
        Remove-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue
    }
}

# Find AMD video controller driver GUIDs
$videoControllers = Get-CimInstance Win32_VideoController | Where-Object { $_.PNPDeviceID -like "PCI\VEN_*" }
$driverGuids = foreach ($controller in $videoControllers) {
    $enumPath = "HKLM:\SYSTEM\ControlSet001\Enum\$($controller.PNPDeviceID)"
    if (Test-Path $enumPath) {
        $driverKey = Get-ItemProperty -Path $enumPath -Name "Driver" -ErrorAction SilentlyContinue
        if ($driverKey -and $driverKey.Driver) {
            $driverKey.Driver
        }
    }
}
$driverGuids = $driverGuids | Where-Object { $_ -match "\{" } | Select-Object -Unique

foreach ($guid in $driverGuids) {
    $classPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$guid"
    $umdPath = "$classPath\UMD"
    $dxaPath = "$umdPath\DXVA"
    $dxcPath = "$umdPath\DXC"
    $dxxPath = "$umdPath\DXX"
    $oglPath = "$classPath\OpenGL\Private"

    Set-RegVal $classPath "DisableDMACopy" "DWORD" 1
    Set-RegVal $umdPath "DisableDMACopy" "DWORD" 1
    Set-RegVal $classPath "DisableBlockWrite" "DWORD" 0
    Set-RegVal $umdPath "DisableBlockWrite" "DWORD" 0

    foreach ($p in @($classPath, $umdPath)) {
        Set-RegVal $p "FlipQueueSize" "BINARY" "3100"
        Set-RegVal $p "FlipQueueSize_SET" "BINARY" "3100"
        Set-RegVal $p "FlipQueueSize_DEF" "SZ" "1"
        Set-RegVal $p "FlipQueueSize_NA" "SZ" "0"
        Set-RegVal $p "Main3D" "BINARY" "3000"
        Set-RegVal $p "Main3D_DEF" "SZ" "0"
        Set-RegVal $p "Main3D_NA" "SZ" "0"
        Set-RegVal $p "ShaderCache" "BINARY" "3200"
        Set-RegVal $p "ShaderCache_DEF" "SZ" "2"
        Set-RegVal $p "ShaderCache_NA" "SZ" "0"
        Set-RegVal $p "AntiStuttering" "BINARY" "3000"
        Set-RegVal $p "AntiStuttering_DEF" "SZ" "0"
        Set-RegVal $p "AntiStuttering_NA" "SZ" "0"
    }

    $latencyKeys = @(
        "LTRSnoopL1Latency", "LTRSnoopL0Latency", "LTRNoSnoopL1Latency", "LTRMaxNoSnoopLatency",
        "KMD_RpmComputeLatency", "DalUrgentLatencyNs", "memClockSwitchLatency",
        "PP_RTPMComputeF1Latency", "PP_DGBMMMaxTransitionLatencyUvd", "PP_DGBPMMaxTransitionLatencyGfx",
        "DalNBLatencyForUnderFlow", "BGM_LTRSnoopL1Latency", "BGM_LTRSnoopL0Latency",
        "BGM_LTRNoSnoopL1Latency", "BGM_LTRNoSnoopL0Latency", "BGM_LTRMaxSnoopLatencyValue",
        "BGM_LTRMaxNoSnoopLatencyValue"
    )
    foreach ($key in $latencyKeys) {
        Set-RegVal $classPath $key "DWORD" 1
        Set-RegVal $umdPath $key "DWORD" 1
    }

    foreach ($p in @($classPath, $umdPath)) {
        Set-RegVal $p "3D_Refresh_Rate_Override_DEF" "SZ" "0"
        Set-RegVal $p "3D_Refresh_Rate_Override_NA" "SZ" "0"
        Set-RegVal $p "3to2Pulldown_DEF" "SZ" "0"
        Set-RegVal $p "3to2Pulldown_NA" "SZ" "0"
        Set-RegVal $p "Adaptive De-interlacing" "DWORD" 1
        Set-RegVal $p "AllowRSOverlay" "SZ" "false"
        Set-RegVal $p "AllowSkins" "SZ" "false"
        Set-RegVal $p "AllowSnapshot" "DWORD" 0
        Set-RegVal $p "AllowSubscription" "DWORD" 0
        Set-RegVal $p "DisableSAMUPowerGating" "DWORD" 1
        Set-RegVal $p "DisableUVDPowerGatingDynamic" "DWORD" 1
        Set-RegVal $p "DisableVCEPowerGating" "DWORD" 1
        Set-RegVal $p "EnableAspmL0s" "DWORD" 0
        Set-RegVal $p "EnableAspmL1" "DWORD" 0
        Set-RegVal $p "EnableUlps" "DWORD" 0
        Set-RegVal $p "EnableUlps_DEF" "SZ" "0"
        Set-RegVal $p "EnableUlps_NA" "SZ" "0"
        Set-RegVal $p "StutterMode" "DWORD" 0
        Set-RegVal $p "PP_SclkDeepSleepDisable" "DWORD" 1
        Set-RegVal $p "PP_ThermalAutoThrottlingEnable" "DWORD" 0
        Set-RegVal $p "DisableDrmdmaPowerGating" "DWORD" 1
        Set-RegVal $p "DisablePowerGating" "DWORD" 1
        Set-RegVal $p "EnableVceSwClockGating" "DWORD" 0
        Set-RegVal $p "EnableUvdClockGating" "DWORD" 0
        Set-RegVal $p "PP_GPUPowerDownEnabled" "DWORD" 0
        Set-RegVal $p "KMD_DVRSupport" "DWORD" 0
        Set-RegVal $p "DisableAspmL0s" "DWORD" 1
        Set-RegVal $p "DisableAspmL1" "DWORD" 1
        Set-RegVal $p "KMD_UseBestGPUPowerOption" "DWORD" 1
        Set-RegVal $p "PP_DisableAutoWattman" "DWORD" 1
        Set-RegVal $p "PP_Force3DPerformanceMode" "DWORD" 1
        Set-RegVal $p "PP_ForceHighDPMLevel" "DWORD" 1
        Set-RegVal $p "PP_ForceHighUVDState" "DWORD" 1
        Set-RegVal $p "PP_ForceMCLKHigh" "DWORD" 1
        Set-RegVal $p "PP_ForceSCLKHigh" "DWORD" 1
        Set-RegVal $p "KMD_OSControlsGPUPower" "DWORD" 0
        Set-RegVal $p "AsicOnLowPower" "DWORD" 0
        Set-RegVal $p "GCOOPTION_DisableGPIOPowerSaveMode" "DWORD" 1
        Set-RegVal $p "PP_DisableSQRamping" "DWORD" 1
        Set-RegVal $p "PP_DisablePowerContainment" "DWORD" 1
        Set-RegVal $p "KMD_EnableContextBasedPowerManagement" "DWORD" 0
        Set-RegVal $p "DisableAllClockGating" "DWORD" 1
        Set-RegVal $p "DisableBlocknv11" "DWORD" 0
        Set-RegVal $p "DisableFBCForFullScreenApp" "DWORD" 0
        Set-RegVal $p "DisableFBCSupport" "DWORD" 0
        Set-RegVal $p "DisableEarlySamuInit" "DWORD" 0
        Set-RegVal $p "DalAllowDirectMemoryAccessTrig" "DWORD" 1
        Set-RegVal $p "DalAllowDPrefSwitchingForGLSync" "DWORD" 0
        Set-RegVal $p "TVEnableOverscan" "DWORD" 0
        Set-RegVal $p "NoOSPowerOptions" "DWORD" 1
        Set-RegVal $p "KMD_EnableHsa" "DWORD" 1
        Set-RegVal $p "KMD_EnableHsaHws" "DWORD" 1
        Set-RegVal $p "CpuAffinityOptimization" "DWORD" 1
    }

    Set-RegVal $dxxPath "CpuAffinityOptimization" "SZ" "1"
    Set-RegVal $dxcPath "CpuAffinityOptimization" "SZ" "1"
    Set-RegVal $oglPath "CpuAffinityOptimization" "DWORD" 1

    Remove-RegVal $classPath "KMD_EnableHWCursor"
    Remove-RegVal $umdPath "KMD_EnableHWCursor"

    foreach ($p in @($classPath, $umdPath)) {
        Set-RegVal $p "RADEON_UPSCALING" "SZ" "0"
        Set-RegVal $p "RADEON_UPSCALING_DEF" "SZ" "0"
        Set-RegVal $p "RADEON_UPSCALING_NA" "SZ" "0"
        Set-RegVal $p "DynamicContrast" "BINARY" "3000"
        Set-RegVal $p "DynamicContrast_DEF" "SZ" "0"
        Set-RegVal $p "DynamicContrast_NA" "SZ" "0"
    }

    Set-RegVal $classPath "hotkeys_ui_component_na" "SZ" "true"
    Set-RegVal $umdPath "hotkeys_ui_component_def" "SZ" "false"
    Set-RegVal $classPath "imagesharpening_runtime_component_na" "SZ" "true"
    Set-RegVal $umdPath "imagesharpening_runtime_component_def" "SZ" "false"

    foreach ($p in @($classPath, $umdPath)) {
        Set-RegVal $p "KMD_ChillEnabled" "DWORD" 0
        Set-RegVal $p "KMD_DeLagEnabled" "DWORD" 0
        Set-RegVal $p "KMD_USUEnable" "DWORD" 0
        Set-RegVal $p "OverclockEnabled_DEF" "SZ" "True"
        Set-RegVal $p "OverclockEnabled_NA" "SZ" "False"
    }

    Set-RegVal $classPath "powermanagement_delag_component_na" "SZ" "true"
    Set-RegVal $umdPath "powermanagement_delag_component_def" "SZ" "false"

    foreach ($p in @($classPath, $umdPath)) {
        Set-RegVal $p "CameraShakeMotionDetect" "BINARY" "3000"
        Set-RegVal $p "CameraShakeMotionDetect_DEF" "SZ" "0"
        Set-RegVal $p "CameraShakeMotionDetect_NA" "SZ" "0"
    }

    Set-RegVal $classPath "chill_component_na" "SZ" "true"
    Set-RegVal $umdPath "chill_component_def" "SZ" "false"

    foreach ($p in @($classPath, $umdPath)) {
        Set-RegVal $p "AutoTuneRequest" "BINARY" "3000"
        Set-RegVal $p "AutoTuneRequest_DEF" "SZ" "0"
        Set-RegVal $p "AutoTuneRequest_NA" "SZ" "0"
        Set-RegVal $p "DDC2Disabled" "DWORD" 1
        Set-RegVal $p "DVRTrackingEnabledBuild" "SZ" "0"
        Set-RegVal $p "KMD_DisableVariableRefreshRate" "DWORD" 1
        Set-RegVal $p "KMD_EnableEventLog" "DWORD" 0
        Set-RegVal $p "KMD_TdrDelay" "DWORD" 0
    }

    Set-RegVal $classPath "freesync_runtime_component_na" "SZ" "true"
    Set-RegVal $umdPath "freesync_runtime_component_def" "SZ" "false"
    Set-RegVal $classPath "mobile_runtime_component_NA" "SZ" "false"
    Set-RegVal $umdPath "mobile_runtime_component_DEF" "SZ" "false"

    foreach ($p in @($classPath, $umdPath)) {
        Set-RegVal $p "MobileLinkOverCloudAuth_DEF" "DWORD" 0
        Set-RegVal $p "MobileLinkOverCloudAuth_NA" "DWORD" 1
    }

    Set-RegVal $classPath "ogltriplebuffering_ui_component_na" "SZ" "false"
    Set-RegVal $umdPath "ogltriplebuffering_ui_component_def" "SZ" "false"

    foreach ($p in @($classPath, $umdPath)) {
        Set-RegVal $p "PowerSaverAutoEnable_DEF" "DWORD" 0
        Set-RegVal $p "PowerSaverAutoEnable_NA" "DWORD" 0
        Set-RegVal $p "AllowDelag" "SZ" "0"
    }
    Set-RegVal $dxcPath "AllowDelag" "SZ" "0"

    $binConfigs = @(
        "LRTCEnable", "3to2Pulldown", "MosquitoNoiseRemoval_ENABLE", "MosquitoNoiseRemoval",
        "Deblocking_ENABLE", "Deblocking", "DemoMode", "OverridePA", "DynamicRange",
        "StaticGamma_ENABLE", "BlueStretch_ENABLE", "BlueStretch", "LRTCCoef",
        "DynamicContrast_ENABLE", "WhiteBalanceCorrection", "Fleshtone_ENABLE", "Fleshtone",
        "ColorVibrance_ENABLE", "ColorVibrance", "Detail_ENABLE", "Detail",
        "Denoise_ENABLE", "Denoise", "TrueWhite", "OvlTheaterMode", "StaticGamma", "InternetVideo"
    )
    foreach ($binKey in $binConfigs) {
        $val = switch ($binKey) {
            "MosquitoNoiseRemoval" { "350030000000" }
            "Deblocking"           { "350030000000" }
            "LRTCCoef"             { "3100300030000000" }
            "Fleshtone"            { "350030000000" }
            "ColorVibrance"        { "340030000000" }
            "Detail"               { "310030000000" }
            "Denoise"              { "360034000000" }
            "StaticGamma"          { "3100300030000000" }
            default                { "30000000" }
        }
        Set-RegVal $classPath $binKey "BINARY" $val
        Set-RegVal $umdPath $binKey "BINARY" $val
        Set-RegVal $dxaPath $binKey "BINARY" $val
    }

    foreach ($p in @($classPath, $umdPath)) {
        Set-RegVal $p "DisableSamuLightSleep" "DWORD" 1
        Set-RegVal $p "DisableVceLightSleep" "DWORD" 1
        Set-RegVal $p "DisableXdmaLightSleep" "DWORD" 1
        Set-RegVal $p "PP_DisableLightSleep" "DWORD" 1
        Set-RegVal $p "PP_EnableSclkDeepSleepAboveLow" "DWORD" 0
        Set-RegVal $p "DisableeRecord" "DWORD" 1
        Set-RegVal $p "EnableAmdLog" "DWORD" 0
        Set-RegVal $p "KMD_EVENT_LOG" "DWORD" 0
        Set-RegVal $p "PP_DisableULPS" "DWORD" 1
        Set-RegVal $p "KMD_FullScreenPowerManagement" "DWORD" 0
        Set-RegVal $p "FS_PWR_MGMT" "BINARY" "3000"
        Set-RegVal $p "FS_PWR_MGMT_DEF" "SZ" "0"
        Set-RegVal $p "FS_PWR_MGMT_NA" "SZ" "0"
        Set-RegVal $p "EnableGpuFirmware" "DWORD" 0
        Set-RegVal $p "enableMultiHeadsGpuScalingOnTiledMonitor" "DWORD" 0
        Set-RegVal $p "ENABLE_OCA_LOGGING" "DWORD" 0
        Set-RegVal $p "EnablePerformanceMode" "DWORD" 1
        Set-RegVal $p "EnableSystemMemoryTiling" "DWORD" 0
        Set-RegVal $p "EnableTiledDisplay" "DWORD" 0
        Set-RegVal $p "enableVrrDisplayValidation" "DWORD" 0
        Set-RegVal $p "FlipNoVsync" "DWORD" 1
        Set-RegVal $p "GlitchFreeMClk" "DWORD" 0
        Set-RegVal $p "KMD_EnableGDIAcceleration" "DWORD" 1
        Set-RegVal $p "MaxPerfWithPerfMon" "DWORD" 0
        Set-RegVal $p "NoFastLinkTrainingForeDP" "DWORD" 0
        Set-RegVal $p "NVDeviceSupportKFilter" "DWORD" 0
        Set-RegVal $p "NVFBCEnable" "DWORD" 1
        Set-RegVal $p "PCIEPowerControl" "DWORD" 0
        Set-RegVal $p "PCIEPowerControl_8086191f50001458" "DWORD" 0
        Set-RegVal $p "PciLatencyTimerControl" "DWORD" 0x00000020
        Set-RegVal $p "PreferSystemMemoryContiguous" "DWORD" 1
    }

    $rmKeys = @(
        "RMAllowECCPageRetirementSLI", "RMAsrWakeup", "RMAssertOnEccErrors", "RmBreak", "RmCacheLoc",
        "RmCeUseGen4Mapping", "RmCLFCDisable", "RmClkPowerOffDramPllWhenUnused", "RMClkSlowDown",
        "RMCtxswLog", "RMDeepL1EntryLatencyUsec", "RMDeepLlEntryLatencyUsec", "RmDisableACPI",
        "RMDisableAsyncMemScrub", "RMDisableEDC", "RMDisableFastScrubber", "RmDisableHdcp22",
        "RmDisableHwFaultBuffer", "RmDisableInforomNvlink", "RmDisableInst2Sys", "RMDisableNoncontigAlloc",
        "RMDisableOptimalPowerForPadlinkPll", "RMDisablePerIntrDPCQueueing", "RMDisablePostL2Compression",
        "RMDisableRamchainScrub", "RmDisableRegistryCaching", "RMDisableScrubOnFree",
        "RMDisableSwdxDirectCtxswScrub", "RmDwbMscg", "RMEnableASPMAtLoad", "RMEnableASPMDT",
        "RmEnableHda", "RMEnableL1ECC", "RmEnableNoiseAwarePll", "RMEnablePowerSupplyCapacity",
        "RMEnableSHMECC", "RMEnableSMECC", "RmFbsrPagedDMA", "RMFermiScreenTileRowOffset",
        "RmForceDisableIomapWC", "RMGpcTileMap", "RmGpsPowerSteeringEnable", "RmGpsPsEnablePerCpuCoreDpc",
        "RmGspcMaxFtuS", "RmGspcMinFtuS", "RmGspcPerioduS", "RMGuestECCState", "RMHdcpKeyglobZero",
        "RmIgnoreHulkErrors", "RMInitScrub", "RMLpwrEiIdleThresholdUs", "RMLpwrGrIdleThresholdUs",
        "RMLpwrGrRgIdleThresholdUs", "RMLpwrMsIdleThresholdUs", "RMMaximizeBattery", "RmMIONoPowerOff",
        "RmNdivSliding", "RMNoECCFBScrub", "RMNoECCFuseCheck", "RmRcWatchdog", "RmRobustChannels",
        "RMSbiosEnableASPMDT", "RMSkipACPIBattCap", "RMSkipHdcp22Init", "RMSupportUserdMapDma",
        "RMSystemCrashOnEccDBE", "RmWatchDogInterval", "RmWatchDogTimeOut", "RmWotHdcpEnable",
        "UseUncachedPCIMappings", "ValidateBlitSubRects", "VRDirectFlipDPCDelayUs",
        "VRDirectFlipTimingMarginUs", "VRDirectJITFlipMsHybridFlipDelayUs", "vrrCursorMarginUs",
        "vrrDeflickerMarginUs", "vrrDeflickerMaxUs", "DisableClockGating", "DisableDynamicClockGating",
        "DisableULPS", "EnableIdlePowerSavings", "EnablePowerThrottle", "EnableVoltageOptimizations",
        "RMDisableIntrIllegalCompstatAccess", "RmSec2EnableApm", "RMCBAllocVPR", "RmDisableFanDiag",
        "RmPerPllProgramming", "RmGpsPreferIntrinsicFuncs", "DISABLE_DSC", "RMAERRForceDisable",
        "RMDisableRCOnDBE", "RMAERRHandling"
    )
    foreach ($rmKey in $rmKeys) {
        $val = if ($rmKey -in @("RmLpwrFgRppg", "RMAsrWakeup", "RMAssertOnEccErrors", "RmBreak", "RmCacheLoc", "RmClkPowerOffDramPllWhenUnused", "RMClkSlowDown", "RMCtxswLog", "RMEnableASPMAtLoad", "RMEnableASPMDT", "RmEnableHda", "RMEnableL1ECC", "RmEnableNoiseAwarePll", "RMEnableSHMECC", "RMEnableSMECC", "RMFermiScreenTileRowOffset", "RMGpcTileMap", "RmGpsPowerSteeringEnable", "RMGuestECCState", "RMInitScrub", "RMMaximizeBattery", "RmNdivSliding", "RmRcWatchdog", "RMSbiosEnableASPMDT", "RMSystemCrashOnEccDBE", "RmWatchDogInterval", "RmWatchDogTimeOut", "RmWotHdcpEnable", "EnableIdlePowerSavings", "EnablePowerThrottle", "EnableVoltageOptimizations", "RmSec2EnableApm", "RMCBAllocVPR", "RmPerPllProgramming", "RMAERRHandling")) { 0 } else { 1 }
        Set-RegVal $classPath $rmKey "DWORD" $val
    }
    Set-RegVal $classPath "RmLpwrFgRppg" "DWORD" 0
}

Set-RegVal "HKCU:\Software\AMD\CN" "AllowWebContent" "SZ" "false"
Set-RegVal "HKCU:\Software\AMD\CN" "AnimationEffect" "SZ" "false"
Set-RegVal "HKCU:\Software\AMD\CN" "AutoUpdate" "DWORD" 0
Set-RegVal "HKCU:\Software\AMD\CN" "AutoUpdateTriggered" "DWORD" 0
Set-RegVal "HKCU:\Software\AMD\CN" "CN_Hide_FeatureData" "SZ" "true"
Set-RegVal "HKCU:\Software\AMD\CN" "CN_Hide_Toast_Notification" "SZ" "true"
Set-RegVal "HKCU:\Software\AMD\CN" "SystemTray" "SZ" "false"
Set-RegVal "HKCU:\Software\AMD\CN\Performance" "MetricsOverlayState" "DWORD" 0
Set-RegVal "HKCU:\Software\AMD\DVR" "HotkeysDisabled" "DWORD" 1
Set-RegVal "HKCU:\Software\AMD\DVR" "DvrEnabled" "DWORD" 0
Set-RegVal "HKLM:\Software\AMD\DVR" "DvrEnabled" "DWORD" 0
Set-RegVal "HKLM:\SOFTWARE\ATI\ACE\Default\Settings\Runtime\Graphics\OverDrive5" "OverclockEnabled_NA" "SZ" "False"
Set-RegVal "HKLM:\SOFTWARE\ATI\ACE\Default\Settings\Runtime\Graphics\OverDrive5" "OverclockEnabled_DEF" "SZ" "True"
Set-RegVal "HKCU:\Software\AMD\AIM" "LaunchBugTool" "DWORD" 0
Set-RegVal "HKCU:\Software\AMD\CN" "BuildType" "DWORD" 1
Set-RegVal "HKCU:\Software\AMD\CN\OverlayNotification" "AlreadyNotified" "DWORD" 1
Set-RegVal "HKCU:\Software\AMD\CN\VirtualSuperResolution" "AlreadyNotified" "DWORD" 1
Set-RegVal "HKCU:\Software\AMD\SCENE\0" "CameraEnabled" "DWORD" 0
Set-RegVal "HKCU:\Software\AMD\SCENE\1" "CameraEnabled" "DWORD" 0
Set-RegVal "HKCU:\Software\AMD\DVR" "CameraEnabled" "DWORD" 0
Set-RegVal "HKLM:\SOFTWARE\AMD\DVR\DefaultScene" "CameraEnabled" "DWORD" 0
Set-RegVal "HKCU:\Software\AMD\DVR" "ShowRSOverlay" "SZ" "false"
Set-RegVal "HKCU:\Software\AMD\CN" "RSXBrowserUnavailable" "SZ" "true"
Set-RegVal "HKLM:\SOFTWARE\AMD\AMDAnalytics" "AnalyticsAccepted" "SZ" "false"
Set-RegVal "HKLM:\SOFTWARE\WOW6432Node\AMD\AMDAnalytics" "AnalyticsAccepted" "SZ" "false"
Set-RegVal "HKLM:\SOFTWARE\AMD\Chill" "ProfileEnableDefault" "DWORD" 0
Set-RegVal "HKLM:\SOFTWARE\AMD\Chill" "GlobalEnable" "DWORD" 0
Set-RegVal "HKLM:\SOFTWARE\WOW6432Node\AMD\Chill" "ProfileEnableDefault" "DWORD" 0
Set-RegVal "HKLM:\SOFTWARE\WOW6432Node\AMD\Chill" "GlobalEnable" "DWORD" 0

$amdServices = @("amdkmdag", "amdkmdap", "amdkmpfd", "amdwddmg", "amdgpuv", "atikmdag")
foreach ($srv in $amdServices) {
    $srvPath = "HKLM:\SYSTEM\CurrentControlSet\Services\$srv"
    Set-RegVal $srvPath "DisableSamuLightSleep" "DWORD" 1
    Set-RegVal $srvPath "DisableVceLightSleep" "DWORD" 1
    Set-RegVal $srvPath "DisableXdmaLightSleep" "DWORD" 1
    Set-RegVal $srvPath "PP_DisableLightSleep" "DWORD" 1
    Set-RegVal $srvPath "PP_EnableSclkDeepSleepAboveLow" "DWORD" 0
    Set-RegVal $srvPath "PP_SclkDeepSleepDisable" "DWORD" 1
    Set-RegVal $srvPath "DisableeRecord" "DWORD" 1
    Set-RegVal $srvPath "EnableAmdLog" "DWORD" 0
    Set-RegVal $srvPath "KMD_EVENT_LOG" "DWORD" 0
    Set-RegVal $srvPath "KMD_EnableEventLog" "DWORD" 0
    Set-RegVal $srvPath "EnableUlps_NA" "SZ" "0"
    Set-RegVal $srvPath "EnableUlps" "DWORD" 0
    Set-RegVal $srvPath "PP_DisableULPS" "DWORD" 1
    Set-RegVal $srvPath "KMD_FullScreenPowerManagement" "DWORD" 0
    Set-RegVal $srvPath "FS_PWR_MGMT" "SZ" "0"
    Set-RegVal $srvPath "FS_PWR_MGMT_NA" "SZ" "0"
    Set-RegVal $srvPath "FSAAPerfMode" "DWORD" 0
    Set-RegVal $srvPath "FSAAPerfMode_DEF" "SZ" "0"
    Set-RegVal $srvPath "FSAAPerfMode_NA" "SZ" "0"
    Set-RegVal $srvPath "KMD_DVRSupport" "DWORD" 0
    Set-RegVal $srvPath "StutterMode" "DWORD" 0
    Set-RegVal $srvPath "RADEON_UPSCALING" "SZ" "0"
    Set-RegVal $srvPath "RADEON_UPSCALING_NA" "SZ" "0"
    Set-RegVal $srvPath "DisableAspmL0s" "DWORD" 1
    Set-RegVal $srvPath "DisableAspmL1" "DWORD" 1
    Set-RegVal $srvPath "EnableAspmL0s" "DWORD" 0
    Set-RegVal $srvPath "EnableAspmL1" "DWORD" 0
    Set-RegVal $srvPath "KMD_UseBestGPUPowerOption" "DWORD" 1
    Set-RegVal $srvPath "PP_DisableAutoWattman" "DWORD" 1
    Set-RegVal $srvPath "PP_Force3DPerformanceMode" "DWORD" 1
    Set-RegVal $srvPath "PP_ForceHighDPMLevel" "DWORD" 1
    Set-RegVal $srvPath "PP_ForceHighUVDState" "DWORD" 1
    Set-RegVal $srvPath "PP_ForceMCLKHigh" "DWORD" 1
    Set-RegVal $srvPath "PP_ForceSCLKHigh" "DWORD" 1
    Set-RegVal $srvPath "KMD_OSControlsGPUPower" "DWORD" 0
    Set-RegVal $srvPath "KMD_EnableHWCursor" "DWORD" 0
    Set-RegVal $srvPath "CpuAffinityOptimization" "DWORD" 1
    Set-RegVal $srvPath "KMD_EnableHsa" "DWORD" 1
    Set-RegVal $srvPath "KMD_EnableHsaHws" "DWORD" 1

    Set-RegVal "$srvPath\UMD\DXX" "CpuAffinityOptimization" "SZ" "1"
    Set-RegVal "$srvPath\UMD\DXC" "CpuAffinityOptimization" "SZ" "1"

    for ($i = 0; $i -le 3; $i++) {
        Set-RegVal "$srvPath\Device$i\OpenGL\Private" "CpuAffinityOptimization" "DWORD" 1
    }
}

Set-RegVal "HKLM:\SYSTEM\CurrentControlSet\Services\Atierecord" "eRecordEnable" "DWORD" 0
Set-RegVal "HKLM:\SYSTEM\CurrentControlSet\Services\Atierecord" "eRecordEnablePopups" "DWORD" 0



cd "%~dp0"
powershell.exe ./AMD_ReBAR.ps1
cd "%~dp0"

Write-Host "Done." -ForegroundColor Green