# MSI Mode support and Power Savings configuration for USB Controllers

# Find all USB Controller PNP Device IDs containing 'PCI\VEN_'
$usbControllers = Get-CimInstance -ClassName Win32_USBController | Select-Object -ExpandProperty PNPDeviceID | Where-Object { $_ -like "*PCI\VEN_*" }

foreach ($device in $usbControllers) {
    # Define registry paths
    $interruptPropPath  = "HKLM:\SYSTEM\CurrentControlSet\Enum\$device\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties"
    $affinityPolicyPath = "HKLM:\SYSTEM\CurrentControlSet\Enum\$device\Device Parameters\Interrupt Management\Affinity Policy"
    $deviceParamPath    = "HKLM:\SYSTEM\CurrentControlSet\Enum\$device\Device Parameters"

    # Ensure paths exist before adding registry keys
    if (!(Test-Path $interruptPropPath)) { New-Item -Path $interruptPropPath -Force | Out-Null }
    if (!(Test-Path $affinityPolicyPath)) { New-Item -Path $affinityPolicyPath -Force | Out-Null }
    if (!(Test-Path $deviceParamPath)) { New-Item -Path $deviceParamPath -Force | Out-Null }

    # MSI Mode Support
    Set-ItemProperty -Path $interruptPropPath  -Name "MSISupported"   -Value 1 -Type DWord
    Set-ItemProperty -Path $affinityPolicyPath -Name "DevicePriority"  -Value 0 -Type DWord

    # Disable USB Power Savings
    Set-ItemProperty -Path $deviceParamPath -Name "AllowIdleIrpInD3"             -Value 0 -Type DWord
    Set-ItemProperty -Path $deviceParamPath -Name "D3ColdSupported"              -Value 0 -Type DWord
    Set-ItemProperty -Path $deviceParamPath -Name "DeviceSelectiveSuspended"     -Value 0 -Type DWord
    Set-ItemProperty -Path $deviceParamPath -Name "EnableSelectiveSuspend"       -Value 0 -Type DWord
    Set-ItemProperty -Path $deviceParamPath -Name "EnhancedPowerManagementEnabled" -Value 0 -Type DWord
    Set-ItemProperty -Path $deviceParamPath -Name "SelectiveSuspendEnabled"      -Value 0 -Type DWord
    Set-ItemProperty -Path $deviceParamPath -Name "SelectiveSuspendOn"           -Value 0 -Type DWord
}

# Disable USB Hub idle and power savings

# Find all USB Hub Device IDs containing 'VID_'
$usbHubs = Get-CimInstance -ClassName Win32_USBHub | Select-Object -ExpandProperty DeviceID | Where-Object { $_ -like "*VID_*" }

foreach ($device in $usbHubs) {
    $deviceParamPath = "HKLM:\SYSTEM\CurrentControlSet\Enum\$device\Device Parameters"

    # Ensure path exists before adding registry keys
    if (!(Test-Path $deviceParamPath)) { 
        New-Item -Path $deviceParamPath -Force | Out-Null 
    }

    # Apply power-saving and latency settings per device (suppressing missing key errors)
    $properties = @(
        "EnhancedPowerManagementEnabled",
        "AllowIdleIrpInD3",
        "DeviceSelectiveSuspended",
        "SelectiveSuspendEnabled",
        "SelectiveSuspendOn",
        "fid_D1Latency",
        "fid_D2Latency",
        "fid_D3Latency"
    )

    foreach ($prop in $properties) {
        Set-ItemProperty -Path $deviceParamPath -Name $prop -Value 0 -Type DWord -ErrorAction SilentlyContinue
    }
}

# Update global USB flags registry path
$usbFlagsPath = "HKLM:\SYSTEM\CurrentControlSet\Control\usbflags"
if (!(Test-Path $usbFlagsPath)) { 
    New-Item -Path $usbFlagsPath -Force | Out-Null 
}

foreach ($prop in @("fid_D1Latency", "fid_D2Latency", "fid_D3Latency")) {
    Set-ItemProperty -Path $usbFlagsPath -Name $prop -Value 0 -Type DWord -ErrorAction SilentlyContinue
}

Write-Host "Script finished successfully." -ForegroundColor Green
Read-Host -Prompt "Press Enter to exit"