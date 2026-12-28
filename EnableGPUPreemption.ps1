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

function Invoke-ForcePreemption {
    Write-Host "Force Enabling GPU Preemption..." -ForegroundColor Green

    $paths = @(
        "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers",
        "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Power",
        "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Scheduler"
    )

    foreach ($path in $paths) {
        if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
        
        Set-ItemProperty -Path $path -Name "EnablePreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $path -Name "ForcePreemptionAware" -Value 1 -Type DWord
        Set-ItemProperty -Path $path -Name "GPUPreemptionLevel" -Value 4 -Type DWord
        Set-ItemProperty -Path $path -Name "DisablePreemption" -Value 0 -Type DWord
        Set-ItemProperty -Path $path -Name "DisablePreemptionOnS3S4" -Value 0 -Type DWord
        Set-ItemProperty -Path $path -Name "ComputePreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $path -Name "ComputePreemptionLevel" -Value 4 -Type DWord
        Set-ItemProperty -Path $path -Name "DisableCudaContextPreemption" -Value 0 -Type DWord
        Set-ItemProperty -Path $path -Name "EnableAsyncMidBufferPreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $path -Name "EnableCEPreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $path -Name "EnableMidBufferPreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $path -Name "EnableMidBufferPreemptionForHighTdrTimeout" -Value 1 -Type DWord
        Set-ItemProperty -Path $path -Name "EnableMidGfxPreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $path -Name "EnableMidGfxPreemptionVGPU" -Value 1 -Type DWord
        Set-ItemProperty -Path $path -Name "EnableSCGMidBufferPreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $path -Name "PerfAnalyzeMidBufferPreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $path -Name "EnableVCNPreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $path -Name "KMD_EnableComputePreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $path -Name "KMD_EnableGfxMidCmdPreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $path -Name "KMD_EnablePreemptionLogging" -Value 0 -Type DWord
        Set-ItemProperty -Path $path -Name "KMD_EnableSDMAPreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $path -Name "KMD_PreemptionLevelLimit" -Value 4 -Type DWord
    }
}

function Invoke-DefaultPreemption {
    Write-Host "Restoring Default GPU Preemption..." -ForegroundColor Yellow

    $paths = @(
        "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers",
        "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Power",
        "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Scheduler"
    )

    $valuesToRemove = @(
        "EnablePreemption", "ForcePreemptionAware", "GPUPreemptionLevel", "DisablePreemption",
        "DisablePreemptionOnS3S4", "ComputePreemption", "ComputePreemptionLevel", "DisableCudaContextPreemption",
        "EnableAsyncMidBufferPreemption", "EnableCEPreemption", "EnableMidBufferPreemption",
        "EnableMidBufferPreemptionForHighTdrTimeout", "EnableMidGfxPreemption", "EnableMidGfxPreemptionVGPU",
        "EnableSCGMidBufferPreemption", "PerfAnalyzeMidBufferPreemption", "EnableVCNPreemption",
        "KMD_EnableComputePreemption", "KMD_EnableGfxMidCmdPreemption", "KMD_EnablePreemptionLogging",
        "KMD_EnableSDMAPreemption", "KMD_PreemptionLevelLimit"
    )

    foreach ($path in $paths) {
        if (Test-Path $path) {
            foreach ($val in $valuesToRemove) {
                Remove-ItemProperty -Path $path -Name $val -ErrorAction SilentlyContinue
            }
        }
    }
}

function Invoke-NvidiaPreemption {
    Write-Host "Enabling NVIDIA GPU Preemption..." -ForegroundColor Green
    $nvPath = "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm"
    if (Test-Path $nvPath) {
        Set-ItemProperty -Path $nvPath -Name "EnablePreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "ForcePreemptionAware" -Value 1 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "DisablePreemption" -Value 0 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "DisablePreemptionOnS3S4" -Value 0 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "GPUPreemptionLevel" -Value 4 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "ComputePreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "ComputePreemptionLevel" -Value 4 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "DisableCudaContextPreemption" -Value 0 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "EnableAsyncMidBufferPreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "EnableCEPreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "EnableMidBufferPreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "EnableMidBufferPreemptionForHighTdrTimeout" -Value 1 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "EnableMidGfxPreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "EnableMidGfxPreemptionVGPU" -Value 1 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "EnableSCGMidBufferPreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "PerfAnalyzeMidBufferPreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "EnableVCNPreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "KMD_EnableComputePreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "KMD_EnableGfxMidCmdPreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "KMD_EnablePreemptionLogging" -Value 0 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "KMD_EnableSDMAPreemption" -Value 1 -Type DWord
        Set-ItemProperty -Path $nvPath -Name "KMD_PreemptionLevelLimit" -Value 4 -Type DWord
    } else {
        Write-Warning "NVIDIA service path not found: $nvPath"
    }
}

function Invoke-AmdPreemption {
    Write-Host "Enabling Radeon GPU Preemption..." -ForegroundColor Green
    Set-Location $PSScriptRoot
    if (Test-Path "AMDGPU_Preemption_ENABLE.reg") {
        reg import "AMDGPU_Preemption_ENABLE.reg"
    } else {
        Write-Warning "AMDGPU_Preemption_ENABLE.reg not found in script directory."
    }
}

function Invoke-DefaultZz {
    Write-Host "Restoring NVIDIA Default Preemption..." -ForegroundColor Yellow
    $nvPath = "HKLM:\SYSTEM\CurrentControlSet\Services\nvlddmkm"
    $valuesToRemove = @(
        "EnablePreemption", "ForcePreemptionAware", "DisablePreemption", "DisablePreemptionOnS3S4",
        "GPUPreemptionLevel", "ComputePreemption", "ComputePreemptionLevel", "DisableCudaContextPreemption",
        "EnableAsyncMidBufferPreemption", "EnableCEPreemption", "EnableMidBufferPreemption",
        "EnableMidBufferPreemptionForHighTdrTimeout", "EnableMidGfxPreemption", "EnableMidGfxPreemptionVGPU",
        "EnableSCGMidBufferPreemption", "PerfAnalyzeMidBufferPreemption", "EnableVCNPreemption",
        "KMD_EnableComputePreemption", "KMD_EnableGfxMidCmdPreemption", "KMD_EnablePreemptionLogging",
        "KMD_EnableSDMAPreemption", "KMD_PreemptionLevelLimit"
    )

    if (Test-Path $nvPath) {
        foreach ($val in $valuesToRemove) {
            Remove-ItemProperty -Path $nvPath -Name $val -ErrorAction SilentlyContinue
        }
    }
}

# --- Direct Choice Prompts ---
Write-Host "=== GPU Preemption Configuration ===" -ForegroundColor Cyan
$mainChoice = Read-Host "Choose action: [1] Force Enable GPU Preemption, [2] Defaults, [C] Cancel"

switch ($mainChoice.ToUpper()) {
    '1' { Invoke-ForcePreemption }
    '2' { Invoke-DefaultPreemption }
    'C' { 
        Write-Host "User chose to cancel." -ForegroundColor Yellow
        exit 
    }
    default { 
        Write-Host "Invalid choice. Exiting." -ForegroundColor Red
        exit 
    }
}

Write-Host ""
Write-Host "=== Vendor-Specific GPU Preemption ===" -ForegroundColor Cyan
$gpuChoice = Read-Host "Choose GPU option: [1] NVIDIA, [2] Radeon, [3] Defaults, [4] Skip, [C] Cancel"

switch ($gpuChoice.ToUpper()) {
    '1' { Invoke-NvidiaPreemption }
    '2' { Invoke-AmdPreemption }
    '3' { Invoke-DefaultZz }
    '4' { Write-Host "User chose SKIP." -ForegroundColor Yellow }
    'C' { Write-Host "User chose to cancel." -ForegroundColor Yellow }
    default { Write-Host "Invalid choice or user bailed out." -ForegroundColor Red }
}

Write-Host "Completed Successfully" -ForegroundColor Green