# AMD Adrenalin VSYNC Enabled
# SET MONITOR REFRESH RATE TO 60Hz TO FIX BUGGY GAMES

# Enable and start WMI
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Winmgmt" -Name "Start" -Value 2 -Type DWord
Set-Service -Name "Winmgmt" -StartupType Automatic
Start-Service -Name "Winmgmt" -ErrorAction SilentlyContinue

# Query video controllers and apply registry configuration
$pnpDeviceIds = Get-CimInstance Win32_VideoController | Select-Object -ExpandProperty PNPDeviceID | Where-Object { $_ -match "PCI\VEN_" }

foreach ($pnpId in $pnpDeviceIds) {
    $enumPath = "HKLM:\SYSTEM\ControlSet001\Enum\$pnpId"
    if (Test-Path $enumPath) {
        $driver = (Get-ItemProperty -Path $enumPath -Name "Driver" -ErrorAction SilentlyContinue).Driver
        if ($driver -match '\{[0-9a-fA-F-]+\}\\[0-9]+') {
            $classSubKey = $Matches[0]

            $targetPaths = @(
                "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$classSubKey",
                "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$classSubKey\UMD"
            )

            foreach ($targetPath in $targetPaths) {
                if (-not (Test-Path $targetPath)) {
                    New-Item -Path $targetPath -Force | Out-Null
                }

                Set-ItemProperty -Path $targetPath -Name "VSyncControl" -Value ([byte[]](0x34, 0x00)) -Type Binary
                Set-ItemProperty -Path $targetPath -Name "VSyncControl_DEF" -Value "4" -Type String
                Set-ItemProperty -Path $targetPath -Name "VSyncControl_NA" -Value "0" -Type String
            }
        }
    }
}

Read-Host "Press Enter to exit"