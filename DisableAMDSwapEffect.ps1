Write-Host ""
Write-Host "AMD SwapEffect"
Write-Host ""
Write-Host "1. Disable AMD SwapEffect (DXGI_SWAP_EFFECT_FLIP_DISCARD)"
Write-Host "2. SKIP"
Write-Host "C. Cancel"
Write-Host ""

$choice = Read-Host "Choose an option [1, 2, C]"

switch ($choice) {
    '1' {
        Write-Host "User chose Disable AMD SwapEffect (DXGI_SWAP_EFFECT_FLIP_DISCARD)"
        
        # Get video controller PNP Device IDs containing PCI\VEN_
        $videoControllers = Get-CimInstance Win32_VideoController | Where-Object { $_.PNPDeviceID -like "*PCI\VEN_*" }
        
        if (-not $videoControllers) {
            Write-Host "[WARNING] No matching video controllers found." -ForegroundColor Yellow
            return
        }

        foreach ($controller in $videoControllers) {
            $enumPath = "HKLM:\SYSTEM\ControlSet001\Enum\$($controller.PNPDeviceID)"
            if (Test-Path $enumPath) {
                $driverValue = (Get-ItemProperty -Path $enumPath -Name "Driver" -ErrorAction SilentlyContinue).Driver
                
                if ($driverValue -match "\{") {
                    $classPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$driverValue"
                    $umdPath = "$classPath\UMD"
                    
                    # Ensure UMD subkey exists if needed
                    if (-not (Test-Path $umdPath)) {
                        New-Item -Path $umdPath -Force | Out-Null
                    }

                    # Registry entries to add
                    $binaryData = [byte[]](0x30, 0x00) # Equivalent to hex "3000" binary
                    
                    $registryEntries = @(
                        @{ Path = $classPath; Name = "Swapeffect"; Type = "Binary"; Value = $binaryData },
                        @{ Path = $classPath; Name = "Swapeffect_DEF"; Type = "String"; Value = "0" },
                        @{ Path = $classPath; Name = "Swapeffect_NA"; Type = "String"; Value = "0" },
                        @{ Path = $umdPath;    Name = "Swapeffect"; Type = "Binary"; Value = $binaryData },
                        @{ Path = $umdPath;    Name = "Swapeffect_DEF"; Type = "String"; Value = "0" },
                        @{ Path = $umdPath;    Name = "Swapeffect_NA"; Type = "String"; Value = "0" },

                        @{ Path = $classPath; Name = "Swapeffect_D3D"; Type = "Binary"; Value = $binaryData },
                        @{ Path = $classPath; Name = "Swapeffect_D3D_DEF"; Type = "String"; Value = "0" },
                        @{ Path = $classPath; Name = "Swapeffect_D3D_NA"; Type = "String"; Value = "0" },
                        @{ Path = $umdPath;    Name = "Swapeffect_D3D"; Type = "Binary"; Value = $binaryData },
                        @{ Path = $umdPath;    Name = "Swapeffect_D3D_DEF"; Type = "String"; Value = "0" },
                        @{ Path = $umdPath;    Name = "Swapeffect_D3D_NA"; Type = "String"; Value = "0" },

                        @{ Path = $classPath; Name = "Swapeffect_OGL"; Type = "Binary"; Value = $binaryData },
                        @{ Path = $classPath; Name = "Swapeffect_OGL_DEF"; Type = "String"; Value = "0" },
                        @{ Path = $classPath; Name = "Swapeffect_OGL_NA"; Type = "String"; Value = "0" },
                        @{ Path = $umdPath;    Name = "Swapeffect_OGL"; Type = "Binary"; Value = $binaryData },
                        @{ Path = $umdPath;    Name = "Swapeffect_OGL_DEF"; Type = "String"; Value = "0" },
                        @{ Path = $umdPath;    Name = "Swapeffect_OGL_NA"; Type = "String"; Value = "0" }
                    )

                    Write-Host "Applying registry tweaks for driver class: $driverValue" -ForegroundColor Cyan

                    foreach ($entry in $registryEntries) {
                        try {
                            # Write the registry value
                            New-ItemProperty -Path $entry.Path -Name $entry.Name -PropertyType $entry.Type -Value $entry.Value -Force | Out-Null
                            
                            # Verification step: Check if the property exists and is readable
                            $verification = Get-ItemProperty -Path $entry.Path -Name $entry.Name -ErrorAction SilentlyContinue
                            if ($verification -and $verification.($entry.Name) -ne $null) {
                                Write-Host "  [SUCCESS] Verified: $($entry.Name) -> $($entry.Path)" -ForegroundColor Green
                            } else {
                                Write-Host "  [WARNING] Written, but could not verify: $($entry.Name)" -ForegroundColor Yellow
                            }
                        }
                        catch {
                            Write-Host "  [ERROR] Failed to write $($entry.Name): $_" -ForegroundColor Red
                        }
                    }
                }
            }
        }
        Write-Host "`nProcess completed successfully." -ForegroundColor Cyan
    }
    '2' {
        Write-Host "Skipping..."
    }
    { $_ -eq 'C' -or $_ -eq 'c' } {
        Write-Host "User chose to cancel."
    }
    default {
        Write-Host "User bailed out or made an invalid choice."
    }
}