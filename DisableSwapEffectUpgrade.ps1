# Find video controller PNP Device IDs containing 'PCI\VEN_'
$pnpDeviceIds = Get-CimInstance -ClassName Win32_VideoController | 
    Select-Object -ExpandProperty PNPDeviceID | 
    Where-Object { $_ -match 'PCI\VEN_' }

foreach ($pnpId in $pnpDeviceIds) {
    $enumPath = "HKLM:\SYSTEM\ControlSet001\Enum\$pnpId"
    
    if (Test-Path $enumPath) {
        $driver = (Get-ItemProperty -Path $enumPath -Name "Driver" -ErrorAction SilentlyContinue).Driver
        
        # Extract the Class GUID enclosed in brackets {guid}
        if ($driver -match '(\{.*?\})') {
            $guid = $Matches[1]
            
            # Target both the main class path and its UMD subkey
            $targetPaths = @(
                "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$guid",
                "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$guid\UMD"
            )

            foreach ($path in $targetPaths) {
                # Ensure the registry path exists before writing
                if (-not (Test-Path $path)) {
                    New-Item -Path $path -Force | Out-Null
                }

                # Base Swapeffect values (Binary 3000 translates to hex bytes 0x30, 0x00)
                Set-ItemProperty -Path $path -Name "Swapeffect" -Type Binary -Value ([byte[]](0x30, 0x00)) -Force
                Set-ItemProperty -Path $path -Name "Swapeffect_DEF" -Type String -Value "0" -Force
                Set-ItemProperty -Path $path -Name "Swapeffect_NA" -Type String -Value "0" -Force

                # Swapeffect_D3D values
                Set-ItemProperty -Path $path -Name "Swapeffect_D3D" -Type Binary -Value ([byte[]](0x30, 0x00)) -Force
                Set-ItemProperty -Path $path -Name "Swapeffect_D3D_DEF" -Type String -Value "0" -Force
                Set-ItemProperty -Path $path -Name "Swapeffect_D3D_NA" -Type String -Value "0" -Force

                # Swapeffect_OGL values
                Set-ItemProperty -Path $path -Name "Swapeffect_OGL" -Type Binary -Value ([byte[]](0x30, 0x00)) -Force
                Set-ItemProperty -Path $path -Name "Swapeffect_OGL_DEF" -Type String -Value "0" -Force
                Set-ItemProperty -Path $path -Name "Swapeffect_OGL_NA" -Type String -Value "0" -Force
            }
        }
    }
}

Write-Host "Registry tweaks applied successfully!" -ForegroundColor Green