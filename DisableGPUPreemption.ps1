# Enable and start WMI
Write-Host "Configuring WMI service..." -ForegroundColor Cyan
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Winmgmt" -Name "Start" -Value 2 -Type DWord
Set-Service -Name "winmgmt" -StartupType Automatic
Start-Service -Name "winmgmt"

# Helper function to get video controller driver class GUIDs
function Get-VideoClassGuids {
    $guids = @()
    $pnpDevices = Get-CimInstance Win32_VideoController | Where-Object { $_.PNPDeviceID -like "PCI\VEN_*" }
    foreach ($dev in $pnpDevices) {
        $pnpId = $dev.PNPDeviceID
        $enumPath = "HKLM:\SYSTEM\ControlSet001\Enum\$pnpId"
        if (Test-Path $enumPath) {
            $driverKey = (Get-ItemProperty -Path $enumPath -Name "Driver" -ErrorAction SilentlyContinue).Driver
            if ($driverKey -match '\{[0-9a-fA-F-]+\}') {
                $guids += $matches[0]
            }
        }
    }
    return $guids | Select-Object -Unique
}

# Apply global disable preemption settings
Write-Host "Applying global disable preemption settings..." -ForegroundColor Cyan
$graphicsDriverPaths = @(
    "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers",
    "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Power",
    "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Scheduler"
)

foreach ($path in $graphicsDriverPaths) {
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    
    Set-ItemProperty -Path $path -Name "EnablePreemption" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "ForcePreemptionAware" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "GPUPreemptionLevel" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "DisablePreemption" -Value 1 -Type DWord
    Set-ItemProperty -Path $path -Name "DisablePreemptionOnS3S4" -Value 1 -Type DWord
    Set-ItemProperty -Path $path -Name "ComputePreemption" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "ComputePreemptionLevel" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "DisableCudaContextPreemption" -Value 1 -Type DWord
    Set-ItemProperty -Path $path -Name "EnableAsyncMidBufferPreemption" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "EnableCEPreemption" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "EnableMidBufferPreemption" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "EnableMidBufferPreemptionForHighTdrTimeout" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "EnableMidGfxPreemption" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "EnableMidGfxPreemptionVGPU" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "EnableSCGMidBufferPreemption" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "PerfAnalyzeMidBufferPreemption" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "EnableVCNPreemption" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "KMD_EnableComputePreemption" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "KMD_EnableGfxMidCmdPreemption" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "KMD_EnablePreemptionLogging" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "KMD_EnableSDMAPreemption" -Value 0 -Type DWord
    Set-ItemProperty -Path $path -Name "KMD_PreemptionLevelLimit" -Value 0 -Type DWord
}

# Vendor-Specific Menu
Write-Host ""
Write-Host "1. DISABLE NVIDIA GPU PREEMPTION"
Write-Host "2. DISABLE RADEON GPU PREEMPTION"
Write-Host "3. SKIP"
Write-Host "C. Cancel"
$choice = Read-Host "Choose an option"

switch ($choice.ToUpper()) {
    '1' {
        Write-Host "User chose DISABLE NVIDIA GPU PREEMPTION" -ForegroundColor Green
        $nvPath = "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm"
        if (Test-Path $nvPath) {
            Set-ItemProperty -Path $nvPath -Name "EnablePreemption" -Value 0 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "ForcePreemptionAware" -Value 0 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "DisablePreemption" -Value 1 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "DisablePreemptionOnS3S4" -Value 1 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "GPUPreemptionLevel" -Value 0 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "ComputePreemption" -Value 0 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "ComputePreemptionLevel" -Value 0 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "DisableCudaContextPreemption" -Value 1 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "EnableAsyncMidBufferPreemption" -Value 0 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "EnableCEPreemption" -Value 0 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "EnableMidBufferPreemption" -Value 0 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "EnableMidBufferPreemptionForHighTdrTimeout" -Value 0 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "EnableMidGfxPreemption" -Value 0 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "EnableMidGfxPreemptionVGPU" -Value 0 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "EnableSCGMidBufferPreemption" -Value 0 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "PerfAnalyzeMidBufferPreemption" -Value 0 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "EnableVCNPreemption" -Value 0 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "KMD_EnableComputePreemption" -Value 0 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "KMD_EnableGfxMidCmdPreemption" -Value 0 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "KMD_EnablePreemptionLogging" -Value 0 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "KMD_EnableSDMAPreemption" -Value 0 -Type DWord
            Set-ItemProperty -Path $nvPath -Name "KMD_PreemptionLevelLimit" -Value 0 -Type DWord
        } else {
            Write-Warning "NVIDIA service path not found: $nvPath"
        }
    }
    '2' {
        Write-Host "User chose DISABLE RADEON GPU PREEMPTION" -ForegroundColor Green
        
        Set-Location $PSScriptRoot
        reg import "AMDGPU_Preemption_DISABLE.reg"
    }
    '3' {
        Write-Host "User chose SKIP"
    }
    'C' {
        Write-Host "User chose to cancel."
    }
    default {
        Write-Host "Invalid choice or user bailed out."
    }
}

Write-Host "Completed Successfully"