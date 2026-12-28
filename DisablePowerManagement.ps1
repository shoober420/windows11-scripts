# Disable Power Management for all devices
# Disable "Allow the computer to turn off this device to save power"
# Disable "Allow this device to wake the computer"

# https://www.elevenforum.com/members/pseymour.23912/
# https://www.elevenforum.com/t/disable-waking-up-from-hibernation-for-good.27700/#post-487462

# Set-CimInstance -Query 'SELECT InstanceName FROM MSPower_DeviceWakeEnable WHERE (Enable = True)' -Namespace 'root\WMI' -Property @{Enable = $false}

# Set-CimInstance -Query 'SELECT InstanceName FROM MSPower_DeviceEnable WHERE (Enable = True)' -Namespace 'root\WMI' -Property @{Enable = $false}



# Ensure the script is running with Administrator privileges
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Error "Access Denied. Please right-click PowerShell and select 'Run as administrator'."
    pause
    exit
}

Write-Host "Disabling 'Allow this device to wake the computer'..." -ForegroundColor Cyan
try {
    Get-CimInstance -Query 'SELECT * FROM MSPower_DeviceWakeEnable WHERE Enable = True' -Namespace 'root\WMI' | 
        Set-CimInstance -Property @{Enable = $false}
    Write-Host "Successfully updated wake settings." -ForegroundColor Green
} catch {
    Write-Warning "Could not update wake settings: $_"
}

Write-Host "Disabling 'Allow the computer to turn off this device to save power'..." -ForegroundColor Cyan

try {
    $devices = Get-CimInstance -Query 'SELECT * FROM MSPower_DeviceEnable WHERE Enable = True' -Namespace 'root\WMI'
    
    foreach ($device in $devices) {
        try {
            Set-CimInstance -InputObject $device -Property @{Enable = $false}
            Write-Host "Successfully updated: $($device.InstanceName)" -ForegroundColor Green
        } catch {
            Write-Verbose "Skipped or unable to update: $($device.InstanceName)"
        }
    }
    
    Write-Host "Finished processing power-saving settings." -ForegroundColor Green
} catch {
    Write-Warning "Could not query power-saving settings: $_"
}

Write-Host "Press any key to exit..." -ForegroundColor Yellow