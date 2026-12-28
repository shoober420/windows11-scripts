Write-Host ""
Write-Host "1. Enable AMD SwapEffect (DXGI_SWAP_EFFECT_FLIP_DISCARD)"
Write-Host "2. SKIP"
Write-Host "C. Cancel"
Write-Host ""

$choice = Read-Host "Choose an option"

switch ($choice.ToUpper()) {
    '1' {
        Write-Host "User chose Enable AMD SwapEffect (DXGI_SWAP_EFFECT_FLIP_DISCARD)"
        
        # Find video controllers matching PCI\VEN_
        $videoControllers = Get-CimInstance Win32_VideoController | Where-Object { $_.PNPDeviceID -like "*PCI\VEN_*" }
        
        foreach ($vc in $videoControllers) {
            $enumPath = "HKLM:\SYSTEM\ControlSet001\Enum\$($vc.PNPDeviceID)"
            
            if (Test-Path $enumPath) {
                $driverVal = (Get-ItemProperty -Path $enumPath -Name "Driver" -ErrorAction SilentlyContinue).Driver
                
                if ($driverVal -match '\{.*\}') {
                    $classGuid = $Matches[0]
                    $targetPaths = @(
                        "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$classGuid",
                        "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$classGuid\UMD"
                    )
                    
                    # Binary value equivalent to "3100" (Hex bytes 0x31, 0x00)
                    $binaryVal = [byte[]]@(0x31, 0x00)

                    foreach ($path in $targetPaths) {
                        # Ensure the registry path exists
                        if (-not (Test-Path $path)) {
                            New-Item -Path $path -Force | Out-Null
                        }

                        # Apply Registry Values
                        Set-ItemProperty -Path $path -Name "Swapeffect" -Value $binaryVal -Type Binary -Force
                        Set-ItemProperty -Path $path -Name "Swapeffect_DEF" -Value "1" -Type String -Force
                        Set-ItemProperty -Path $path -Name "Swapeffect_NA" -Value "0" -Type String -Force

                        Set-ItemProperty -Path $path -Name "Swapeffect_D3D" -Value $binaryVal -Type Binary -Force
                        Set-ItemProperty -Path $path -Name "Swapeffect_D3D_DEF" -Value "1" -Type String -Force
                        Set-ItemProperty -Path $path -Name "Swapeffect_D3D_NA" -Value "0" -Type String -Force

                        Set-ItemProperty -Path $path -Name "Swapeffect_OGL" -Value $binaryVal -Type Binary -Force
                        Set-ItemProperty -Path $path -Name "Swapeffect_OGL_DEF" -Value "1" -Type String -Force
                        Set-ItemProperty -Path $path -Name "Swapeffect_OGL_NA" -Value "0" -Type String -Force
                    }
                }
            }
        }
        Write-Host "AMD SwapEffect registry keys applied successfully." -ForegroundColor Green
    }
    '2' {
        Write-Host "User chose to skip."
    }
    'C' {
        Write-Host "User chose to cancel."
    }
    default {
        Write-Host "User bailed out or entered an invalid option." -ForegroundColor Yellow
    }
}