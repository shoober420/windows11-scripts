# Ensure script is run as Administrator
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Warning "Please run this script as an Administrator!"
    Pause
    exit
}

Write-Host "Checking CPU cores and GPU devices..." -ForegroundColor Cyan

# Get the number of CPU cores
$Cores = (Get-CimInstance Win32_Processor).NumberOfCores

# Get all GPU PNP Device IDs containing "VEN_"
$gpuIds = (Get-CimInstance Win32_VideoController | Where-Object { $_.PNPDeviceID -like "*VEN_*" }).PNPDeviceID

if (-not $gpuIds) {
    Write-Warning "No matching GPU devices found."
}

# If CPU cores are greater than 4, set the DevicePolicy affinity tweak
if ($Cores -gt 4) {
    foreach ($id in $gpuIds) {
        $path = "HKLM:\SYSTEM\CurrentControlSet\Enum\$id\Device Parameters\Interrupt Management\Affinity Policy"
        
        if (!(Test-Path $path)) {
            New-Item -Path $path -Force | Out-Null
        }
        
        Set-ItemProperty -Path $path -Name "DevicePolicy" -Value 3 -Type DWord
        Write-Host "Applied Affinity Policy (DevicePolicy=3) for: $id" -ForegroundColor Green
    }
}

# Enable MSI Mode for GPU and set DevicePriority
foreach ($id in $gpuIds) {
    # Enable MSI Mode
    $msiPath = "HKLM:\SYSTEM\CurrentControlSet\Enum\$id\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties"
    if (!(Test-Path $msiPath)) {
        New-Item -Path $msiPath -Force | Out-Null
    }
    Set-ItemProperty -Path $msiPath -Name "MSISupported" -Value 1 -Type DWord

    # Set Device Priority
    $affinityPath = "HKLM:\SYSTEM\CurrentControlSet\Enum\$id\Device Parameters\Interrupt Management\Affinity Policy"
    if (!(Test-Path $affinityPath)) {
        New-Item -Path $affinityPath -Force | Out-Null
    }
    Set-ItemProperty -Path $affinityPath -Name "DevicePriority" -Value 0 -Type DWord
    
    Write-Host "Enabled MSI Mode and set DevicePriority for: $id" -ForegroundColor Green
}

Write-Host "Tweak completed successfully!" -ForegroundColor Cyan
Write-Host "Press any key to exit..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")