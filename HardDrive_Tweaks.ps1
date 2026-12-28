# Hard Drive tweaks
# https://www.youtube.com/watch?v=ajM7Nelf6Uc

# Enable TRIM for SSD / NVMe
fsutil behavior set DisableDeleteNotify 0

# Enable Write-Behind Caching & Cache Power Protection (0 = Disabled / 1 = Enabled)
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" -Name "UserWriteCacheSetting" -Value 1 -Type DWord

$enumKeys = Get-ChildItem -Path "HKLM:\SYSTEM\CurrentControlSet\Enum" -Recurse | Where-Object { $_.Name -like "*\{4d36e967-e325-11ce-bfc1-08002be10318}*" }
foreach ($key in $enumKeys) {
    $targetPath = "$($key.PSPath)\Device Parameters\Disk"
    if (-not (Test-Path $targetPath)) { New-Item -Path $targetPath -Force | Out-Null }
    Set-ItemProperty -Path $targetPath -Name "UserWriteCacheSetting" -Value 1 -Type DWord
}

# Low Latency Scaling Percentage
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Power" -Name "LowLatencyScalingPercentage" -Value 100 -Type DWord

# Disables power saving features
$idleStates = @(
    "HKLM:\SYSTEM\CurrentControlSet\Control\Power\EnergyEstimation\Storage\SD\IdleState\1",
    "HKLM:\SYSTEM\CurrentControlSet\Control\Power\EnergyEstimation\Storage\SSD\IdleState\1",
    "HKLM:\SYSTEM\CurrentControlSet\Control\Power\EnergyEstimation\Storage\SSD\IdleState\2",
    "HKLM:\SYSTEM\CurrentControlSet\Control\Power\EnergyEstimation\Storage\SSD\IdleState\3"
)

foreach ($path in $idleStates) {
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    Set-ItemProperty -Path $path -Name "IdleExitEnergyMicroJoules" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "IdleExitLatencyMs" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "IdlePowerMw" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "IdleTimeLengthMs" -Value 0xffffffff -Type DWord
}

for ($i = 0; $i -le 5; $i++) {
    $path = "HKLM:\SYSTEM\CurrentControlSet\services\iaStor\Parameters\Port$i"
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    Set-ItemProperty -Path $path -Name "LPM" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "LPMDSTATE" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "DIPM" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "HIPM" -Value 0 -Type DWord
}

# MSI mode support for IDE controller
$ideControllers = Get-CimInstance -ClassName Win32_IDEController | Where-Object { $_.PNPDeviceID -like "*PCI\VEN_*" }
foreach ($controller in $ideControllers) {
    $escapedPnpId = $controller.PNPDeviceID -replace '\\', '\'
    $baseEnum = "HKLM:\SYSTEM\CurrentControlSet\Enum\$escapedPnpId"
    
    $msiPath = "$baseEnum\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties"
    if (-not (Test-Path $msiPath)) { New-Item -Path $msiPath -Force | Out-Null }
    Set-ItemProperty -Path $msiPath -Name "MSISupported" -Value 1 -Type DWord

    $affinityPath = "$baseEnum\Device Parameters\Interrupt Management\Affinity Policy"
    if (-not (Test-Path $affinityPath)) { New-Item -Path $affinityPath -Force | Out-Null }
    Set-ItemProperty -Path $affinityPath -Name "DevicePriority" -Value 0 -Type DWord
}

# Disable disk power savings
foreach ($tweak in @("EnableHIPM", "EnableDIPM", "EnableHDDParking")) {
    $matchesReg = Get-ChildItem -Path "HKLM:\SYSTEM\CurrentControlSet\Services" -Recurse | Where-Object { $_.Property -contains $tweak }
    foreach ($regKey in $matchesReg) {
        Set-ItemProperty -Path $regKey.PSPath -Name $tweak -Value 0 -Type DWord -ErrorAction SilentlyContinue
    }
}

# Smartctl configuration (if applicable)
$smartctlPath = "resources\smartctl.exe"
if (Test-Path $smartctlPath) {
    $scans = & $smartctlPath --scan
    foreach ($line in $scans) {
        $drive = $line.Split(' ')[0]
        if ($drive) {
            & $smartctlPath -s apm,off $drive
            & $smartctlPath -s aam,off $drive
        }
    }
}

Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Storage" -Name "StorageD3InModernStandby" -Value 0 -Type DWord
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\stornvme\Parameters\Device" -Name "IdlePowerMode" -Value 0 -Type DWord

# Disable IoLatencyCap
$latencyKeys = Get-ChildItem -Path "HKLM:\System\CurrentControlSet\Services" -Recurse | Where-Object { $_.Property -contains "IoLatencyCap" }
foreach ($key in $latencyKeys) {
    Set-ItemProperty -Path $key.PSPath -Name "IoLatencyCap" -Value 0 -Type DWord -ErrorAction SilentlyContinue
}

# Disable StorPort idle
$storPortKeys = Get-ChildItem -Path "HKLM:\System\CurrentControlSet\Enum" -Recurse | Where-Object { $_.PSChildName -eq "StorPort" }
foreach ($key in $storPortKeys) {
    Set-ItemProperty -Path $key.PSPath -Name "EnableIdlePowerManagement" -Value 0 -Type DWord -ErrorAction SilentlyContinue
}

# Disable HIPM and DIPM
$iaStorAPath = "HKLM:\SYSTEM\CurrentControlSet\services\iaStorA\Parameters\Device"
if (-not (Test-Path $iaStorAPath)) { New-Item -Path $iaStorAPath -Force | Out-Null }
for ($i = 0; $i -le 1; $i++) {
    Set-ItemProperty -Path $iaStorAPath -Name "Controller0Phy${i}HIPM" -Value 0 -Type DWord
    Set-ItemProperty -Path $iaStorAPath -Name "Controller0Phy${i}DIPM" -Value 0 -Type DWord
}

foreach ($tweak in @("EnableHIPM", "EnableDIPM")) {
    $matchesReg = Get-ChildItem -Path "HKLM:\System\CurrentControlSet\Services" -Recurse | Where-Object { $_.Property -contains $tweak }
    foreach ($regKey in $matchesReg) {
        Set-ItemProperty -Path $regKey.PSPath -Name $tweak -Value 0 -Type DWord -ErrorAction SilentlyContinue
    }
}

# Disk Optimization
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Executive" -Name "MaxTimeSeparationBeforeCorrect" -Value 1 -Type DWord

# NVMe Tweaks
# Disable NVME Throttling
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Classpnp" -Name "NVMeDisablePerfThrottling" -Value 1 -Type DWord

$stornvmeParams = "HKLM:\SYSTEM\CurrentControlSet\Services\stornvme\Parameters"
if (-not (Test-Path $stornvmeParams)) { New-Item -Path $stornvmeParams -Force | Out-Null }

$stornvmeSettings = @{
    "StorNVMeAllowZeroLatency" = 1
    "ForceFlush" = 1
    "ImmediateData" = 1
    "ForceEagerWrites" = 1
    "QueueDepth" = 64
    "NvmeMaxReadSplit" = 4
    "NvmeMaxWriteSplit" = 4
    "MaxSegmentsPerCommand" = 256
    "MaxOutstandingCmds" = 256
    "MaxQueuedCommands" = 256
    "MaxOutstandingIORequests" = 256
    "NumberOfRequests" = 1500
    "IoSubmissionQueueCount" = 3
    "IoQueueDepth" = 64
    "HostMemoryBufferBytes" = 1500
    "ArbitrationBurst" = 256
}

foreach ($key in $stornvmeSettings.Keys) {
    Set-ItemProperty -Path $stornvmeParams -Name $key -Value $stornvmeSettings[$key] -Type DWord
}

$storNvmeDevice = "HKLM:\SYSTEM\CurrentControlSet\Control\StorNVMe\Parameters\Device"
if (-not (Test-Path $storNvmeDevice)) { New-Item -Path $storNvmeDevice -Force | Out-Null }

$deviceSettings = @{
    "StorNVMeAllowZeroLatency" = 1
    "ForceFlush" = 1
    "ImmediateData" = 1
    "ForceEagerWrites" = 1
    "QueueDepth" = 64
    "NvmeMaxReadSplit" = 4
    "NvmeMaxWriteSplit" = 4
    "MaxSegmentsPerCommand" = 0x00000100
    "MaxOutstandingCmds" = 0x00000100
    "MaxQueuedCommands" = 0x00000100
    "MaxOutstandingIORequests" = 0x00000100
    "NumberOfRequests" = 1500
    "IoSubmissionQueueCount" = 3
    "IoQueueDepth" = 64
    "HostMemoryBufferBytes" = 1500
    "ArbitrationBurst" = 256
}

foreach ($key in $deviceSettings.Keys) {
    Set-ItemProperty -Path $storNvmeDevice -Name $key -Value $deviceSettings[$key] -Type DWord
}

# Enable HMB (2 = Max / Default) / Host Memory Buffer
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\StorPort" -Name "HmbAllocationPolicy" -Value 2 -Type DWord

# Copy Buffer Size & Windows Tweaks
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "CopyBufferSize" -Value 0x00100000 -Type DWord
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "CopyFileChunkSize" -Value 0x00008000 -Type DWord
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "CopyFileOverlappedCount" -Value 0x00000020 -Type DWord
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "CopyFileBufferedSynchronousIo" -Value 0x00000040 -Type DWord

$ioSystemPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\I/O System"
if (-not (Test-Path $ioSystemPath)) { New-Item -Path $ioSystemPath -Force | Out-Null }
Set-ItemProperty -Path $ioSystemPath -Name "DisableDiskCounters" -Value 1 -Type DWord
Set-ItemProperty -Path $ioSystemPath -Name "RequireDeviceAccessCheck" -Value 0 -Type DWord
Set-ItemProperty -Path $ioSystemPath -Name "IoEnableSessionZeroAccessCheck" -Value 0 -Type DWord
Set-ItemProperty -Path $ioSystemPath -Name "IoBlockLegacyFsFilters" -Value 1 -Type DWord

# Offloaded Data Transfer (ODX) (0 = ODX ENABLED / 1 = ODX DISABLED)
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" -Name "FilterSupportedFeaturesMode" -Value 0 -Type DWord

# Enable NTFS Log File Upgrade & FileSystem Tweaks
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" -Name "NtfsDisableLfsDowngrade" -Value 1 -Type DWord
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" -Name "NtfsDisableLfsUpgrade" -Value 0 -Type DWord
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" -Name "NtfsQuotaNotifyRate" -Value 0xffffffff -Type DWord
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" -Name "ScrubMode" -Value 1 -Type DWord
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" -Name "SymlinkLocalToLocalEvaluation" -Value 1 -Type DWord
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" -Name "SymlinkLocalToRemoteEvaluation" -Value 0 -Type DWord
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" -Name "SymlinkRemoteToLocalEvaluation" -Value 0 -Type DWord
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem" -Name "SymlinkRemoteToRemoteEvaluation" -Value 0 -Type DWord

$storahciParams = "HKLM:\SYSTEM\CurrentControlSet\Services\storahci\Parameters"
if (-not (Test-Path $storahciParams)) { New-Item -Path $storahciParams -Force | Out-Null }
Set-ItemProperty -Path $storahciParams -Name "EnableDIPM" -Value 0 -Type DWord
Set-ItemProperty -Path $storahciParams -Name "EnableHDDParking" -Value 0 -Type DWord
Set-ItemProperty -Path $storahciParams -Name "EnableHIPM" -Value 0 -Type DWord

$storahciDevice = "HKLM:\SYSTEM\CurrentControlSet\Services\storahci\Parameters\Device"
if (-not (Test-Path $storahciDevice)) { New-Item -Path $storahciDevice -Force | Out-Null }
Set-ItemProperty -Path $storahciDevice -Name "DisableNCQ" -Value 1 -Type DWord
Set-ItemProperty -Path $storahciDevice -Name "EnableAggressiveLinkPowerManagement" -Value 0 -Type DWord
Set-ItemProperty -Path $storahciDevice -Name "IdleTimeoutInMS" -Value 0 -Type DWord
Set-ItemProperty -Path $storahciDevice -Name "SingleIO" -Value 1 -Type DWord

$diskParams = "HKLM:\SYSTEM\CurrentControlSet\Services\disk\Parameters"
if (-not (Test-Path $diskParams)) { New-Item -Path $diskParams -Force | Out-Null }
Set-ItemProperty -Path $diskParams -Name "EnableHighPerformanceMode" -Value 1 -Type DWord

$storagePolicies = "HKLM:\SYSTEM\CurrentControlSet\Control\StorageDevicePolicies"
if (-not (Test-Path $storagePolicies)) { New-Item -Path $storagePolicies -Force | Out-Null }
Set-ItemProperty -Path $storagePolicies -Name "WriteCache" -Value 1 -Type DWord
Set-ItemProperty -Path $storagePolicies -Name "WriteProtect" -Value 0 -Type DWord

Write-Host "Hard drive tweaks applied successfully." -ForegroundColor Green
Read-Host "Press Enter to exit"