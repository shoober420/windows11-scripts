# Network Tweaks Powershell Script

# Get the number of logical processors and physical cores
$logicalProcessors = (Get-CimInstance -ClassName Win32_Processor | Measure-Object -Property NumberOfLogicalProcessors -Sum).Sum
if (-not $logicalProcessors) { 
    $logicalProcessors = [Environment]::ProcessorCount 
}

$physicalCores = (Get-CimInstance -ClassName Win32_Processor | Measure-Object -Property NumberOfCores -Sum).Sum

$services = @("Ndis", "Tcpip")

foreach ($service in $services) {
    $registryPath = "HKLM:\SYSTEM\CurrentControlSet\Services\$service\Parameters"

    if (-not (Test-Path $registryPath)) {
        New-Item -Path $registryPath -Force | Out-Null
    }

    Set-ItemProperty -Path $registryPath -Name "MaxNumRssThreads" -Value $logicalProcessors -Type DWord

    Set-ItemProperty -Path $registryPath -Name "RssBaseCpu" -Value $physicalCores -Type DWord
}

Write-Host "RSS settings updated successfully!"

$Devices = Get-CimInstance Win32_NetworkAdapter | Where-Object { $_.PNPDeviceID -ne $null }
$DeviceIds = $Devices.PNPDeviceID
$Cores = (Get-CimInstance Win32_Processor).NumberOfCores

if ($Cores -gt 4) {
    foreach ($DeviceId in $DeviceIds) {
        $RegistryPath = "HKLM:\SYSTEM\CurrentControlSet\Enum\$DeviceId\Device Parameters\Interrupt Management\Affinity Policy"
        
        if (-not (Test-Path $RegistryPath)) {
            New-Item -Path $RegistryPath -Force | Out-Null
        }
        
        Set-ItemProperty -Path $RegistryPath -Name "DevicePolicy" -Value 5 -Type DWord -Force
        Write-Host "Successfully applied affinity policy to: $DeviceId" -ForegroundColor Green
    }
} else {
    Write-Host "Core count ($Cores) is not greater than 4. Optimization skipped."
}

# ==========================================
# 1. Configure TCP/IP and NetBT Interface Settings
# ==========================================
Write-Host "Configuring TCP/IP parameters for network adapters..." -ForegroundColor Cyan

$guids = (Get-CimInstance Win32_NetworkAdapter -Filter "GUID is not null").GUID

foreach ($guid in $guids) {
    $tcpipPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$guid"
    if (!(Test-Path $tcpipPath)) { New-Item -Path $tcpipPath -Force | Out-Null }
    
    Set-ItemProperty -Path $tcpipPath -Name "TCPNoDelay" -Value 1 -Type DWord
    Set-ItemProperty -Path $tcpipPath -Name "TcpNoDelay" -Value 1 -Type DWord
    Set-ItemProperty -Path $tcpipPath -Name "TcpDelAckTicks" -Value 0 -Type DWord
    Set-ItemProperty -Path $tcpipPath -Name "TcpAckFrequency" -Value 1 -Type DWord

    $netbtPath = "HKLM:\SYSTEM\CurrentControlSet\Services\NetBT\Parameters\Interfaces\Tcpip_$guid"
    if (!(Test-Path $netbtPath)) { New-Item -Path $netbtPath -Force | Out-Null }
    
    Set-ItemProperty -Path $netbtPath -Name "NetbiosOptions" -Value 2 -Type DWord
}

# ==========================================
# 2. Configure Network Adapter Class Settings
# ==========================================
Write-Host "Configuring physical network adapter parameters..." -ForegroundColor Cyan

$classPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4D36E972-E325-11CE-BFC1-08002bE10318}"
$subKeys = Get-ChildItem -Path $classPath | Where-Object { Test-Path "$($_.PSPath)\*SpeedDuplex" }

foreach ($key in $subKeys) {
    $path = $key.PSPath

    # RSS Queues & Speed/Duplex
    Set-ItemProperty -Path $path -Name "*NumRssQueues" -Value "4" -Type String
    Set-ItemProperty -Path $path -Name "*SpeedDuplex" -Value "0" -Type String
    
    # Power Saving & Features
    Set-ItemProperty -Path $path -Name "MIMOPowerSaveMode" -Value "3" -Type String
    Set-ItemProperty -Path $path -Name "*WakeOnMagicPacket" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "*WakeOnPattern" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "*PacketCoalescing" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "ThroughputBoosterEnabled" -Value "1" -Type String
    Set-ItemProperty -Path $path -Name "FatChannelIntolerant" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "*MiracastSupported" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "*DeviceSleepOnDisconnect" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "RoamAggressiveness" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "RoamingPreferredBandType" -Value "3" -Type String
    Set-ItemProperty -Path $path -Name "uAPSDSupport" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "RecommendedBeaconInterval" -Value 99999999 -Type DWord
    
    # Offloads and Moderation
    Set-ItemProperty -Path $path -Name "*InterruptModeration" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "*FlowControl" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "*RSS" -Value "1" -Type String
    Set-ItemProperty -Path $path -Name "*TCPConnectionOffloadIPv4" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "*TCPConnectionOffloadIPv6" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "*IPChecksumOffloadIPv4" -Value "3" -Type String
    Set-ItemProperty -Path $path -Name "*TCPChecksumOffloadIPv4" -Value "3" -Type String
    Set-ItemProperty -Path $path -Name "*TCPChecksumOffloadIPv6" -Value "3" -Type String
    Set-ItemProperty -Path $path -Name "*UDPChecksumOffloadIPv4" -Value "3" -Type String
    Set-ItemProperty -Path $path -Name "*UDPChecksumOffloadIPv6" -Value "3" -Type String
    Set-ItemProperty -Path $path -Name "*LsoV1IPv4" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "*LsoV2IPv4" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "*LsoV2IPv6" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "*TCPUDPChecksumOffloadIPv4" -Value "3" -Type String
    Set-ItemProperty -Path $path -Name "*TCPUDPChecksumOffloadIPv6" -Value "3" -Type String
    Set-ItemProperty -Path $path -Name "*PMARPOffload" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "Downshift" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "*EEE" -Value "0" -Type String
    
    # Buffers & Packets
    Set-ItemProperty -Path $path -Name "*JumboPacket" -Value "1514" -Type String
    Set-ItemProperty -Path $path -Name "LogLinkStateEvent" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "*QoS" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "*PriorityVLANTag" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "*ReceiveBuffers" -Value "4096" -Type String
    Set-ItemProperty -Path $path -Name "*RscIPv4" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "*RscIPv6" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "*TransmitBuffers" -Value "8184" -Type String
    Set-ItemProperty -Path $path -Name "WakeOnLink" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "WakeOnPing" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "WakeFromPowerOff" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "*PMNSOffload" -Value "0" -Type String
    
    # Delays & Throttling
    Set-ItemProperty -Path $path -Name "TxIntDelay" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "TxAbsIntDelay" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "RxIntDelay" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "RxAbsIntDelay" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "FlowControlCap" -Value "0" -Type String
    Set-ItemProperty -Path $path -Name "ITR" -Value "0" -Type String
    
    # Power Management / PNP Capabilities
    Set-ItemProperty -Path $path -Name "PnPCapabilities" -Value 0x118 -Type DWord
}

Write-Host "Network adapter and TCP/IP optimization script completed successfully!"

# MSI mode support and Affinity Policy for Network Adapters

$pnpDeviceIds = Get-CimInstance -ClassName Win32_NetworkAdapter | 
                Select-Object -ExpandProperty PNPDeviceID | 
                Where-Object { $_ -match "PCI\\VEN_" }

foreach ($pnpId in $pnpDeviceIds) {
    if (-not $pnpId) { continue }

    # 1. Set MSISupported = 1
    $path1 = "HKLM:\SYSTEM\CurrentControlSet\Enum\$pnpId\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties"
    if (-not (Test-Path $path1)) {
        New-Item -Path $path1 -Force | Out-Null
    }
    Set-ItemProperty -Path $path1 -Name "MSISupported" -Value 1 -Type DWord

    # 2. Set DevicePriority = 0
    $path2 = "HKLM:\SYSTEM\CurrentControlSet\Enum\$pnpId\Device Parameters\Interrupt Management\Affinity Policy"
    if (-not (Test-Path $path2)) {
        New-Item -Path $path2 -Force | Out-Null
    }
    Set-ItemProperty -Path $path2 -Name "DevicePriority" -Value 0 -Type DWord
}

Read-Host -Prompt "Press Enter to continue"