# Ensure script is running with Administrator privileges (required for HKLM)
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Error "[ERROR] This script modifies HKLM registry keys and must be run as an Administrator. Please restart PowerShell as Administrator."
    Read-Host -Prompt "Press Enter to exit"
    exit
}

# AMD Radeon Boost and Upscaling

Write-Host ""
Write-Host "AMD Radeon Boost and Upscaling"
Write-Host ""
Write-Host "1. Boost and Upscaling DISABLED"
Write-Host "2. Boost and Upscaling ENABLED"
Write-Host "3. DELETE REG KEYS"
Write-Host ""

$choice = Read-Host "Choose an option (1, 2, 3)"

# Common services list for AMD drivers
$amdServices = @("amdkmpfd", "amdkmdag", "amdkmdap", "amdwddmg", "amdgpuv", "atikmdag")

# Retrieve matching device class subkeys
function Get-AmdClassSubKeys {
    $subKeys = @()
    # Fixed: Escaped backslash for regex match ("PCI\\VEN_")
    $pnpDeviceIds = Get-CimInstance Win32_VideoController | Select-Object -ExpandProperty PNPDeviceID | Where-Object { $_ -match "PCI\\VEN_" }
    
    foreach ($pnpId in $pnpDeviceIds) {
        $enumPath = "HKLM:\SYSTEM\ControlSet001\Enum\$pnpId"
        if (Test-Path $enumPath) {
            $driver = (Get-ItemProperty -Path $enumPath -Name "Driver" -ErrorAction SilentlyContinue).Driver
            if ($driver -match '\{[0-9a-fA-F-]+\}\\[0-9]+') {
                $subKeys += $Matches[0]
            }
        }
    }
    return $subKeys | Select-Object -Unique
}

switch ($choice) {
    '1' {
        Write-Host "User chose Boost and Upscaling DISABLED"
        $classSubKeys = Get-AmdClassSubKeys

        foreach ($classSubKey in $classSubKeys) {
            $path1 = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$classSubKey"
            $path2 = "$path1\UMD"

            foreach ($p in @($path1, $path2)) {
                if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
                Set-ItemProperty -Path $p -Name "KMD_RadeonBoostEnabled" -Value 0 -Type DWord
                Set-ItemProperty -Path $p -Name "KMD_RadeonUpscalingEnabled" -Value 0 -Type DWord
                Set-ItemProperty -Path $p -Name "KMD_RadeonUpscalingSupport" -Value 0 -Type DWord
            }
        }

        foreach ($service in $amdServices) {
            $svcPath = "HKLM:\SYSTEM\CurrentControlSet\Services\$service"
            if (Test-Path $svcPath) {
                Set-ItemProperty -Path $svcPath -Name "KMD_RadeonUpscalingEnabled" -Value 0 -Type DWord
                Set-ItemProperty -Path $svcPath -Name "KMD_RadeonUpscalingSupport" -Value 0 -Type DWord
            }
        }
        Write-Host "[SUCCESS] Boost and Upscaling disabled keys applied." -ForegroundColor Green
    }
    '2' {
        Write-Host "User chose Boost and Upscaling ENABLED"
        $classSubKeys = Get-AmdClassSubKeys

        foreach ($classSubKey in $classSubKeys) {
            $path1 = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$classSubKey"
            $path2 = "$path1\UMD"

            foreach ($p in @($path1, $path2)) {
                if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
                Set-ItemProperty -Path $p -Name "KMD_RadeonBoostEnabled" -Value 1 -Type DWord
                Set-ItemProperty -Path $p -Name "KMD_RadeonUpscalingEnabled" -Value 1 -Type DWord
                Set-ItemProperty -Path $p -Name "KMD_RadeonUpscalingSupport" -Value 1 -Type DWord            }
        }

        foreach ($service in $amdServices) {
            $svcPath = "HKLM:\SYSTEM\CurrentControlSet\Services\$service"
            if (Test-Path $svcPath) {
                Set-ItemProperty -Path $svcPath -Name "KMD_RadeonUpscalingEnabled" -Value 1 -Type DWord
                Set-ItemProperty -Path $svcPath -Name "KMD_RadeonUpscalingSupport" -Value 1 -Type DWord
            }
        }
        Write-Host "[SUCCESS] Boost and Upscaling enabled keys applied." -ForegroundColor Green
    }
    '3' {
        Write-Host "User chose DELETE REG KEYS"
        $classSubKeys = Get-AmdClassSubKeys

        foreach ($classSubKey in $classSubKeys) {
            $path1 = "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$classSubKey"
            $path2 = "$path1\UMD"

            foreach ($p in @($path1, $path2)) {
                Remove-ItemProperty -Path $p -Name "KMD_RadeonBoostEnabled" -ErrorAction SilentlyContinue
                Remove-ItemProperty -Path $p -Name "KMD_RadeonUpscalingEnabled" -ErrorAction SilentlyContinue
                Remove-ItemProperty -Path $p -Name "KMD_RadeonUpscalingSupport" -ErrorAction SilentlyContinue
            }
        }

        foreach ($service in $amdServices) {
            $svcPath = "HKLM:\SYSTEM\CurrentControlSet\Services\$service"
            if (Test-Path $svcPath) {
                Remove-ItemProperty -Path $svcPath -Name "KMD_RadeonUpscalingEnabled" -ErrorAction SilentlyContinue
                Remove-ItemProperty -Path $svcPath -Name "KMD_RadeonUpscalingSupport" -ErrorAction SilentlyContinue
            }
        }
        Write-Host "[SUCCESS] Target registry keys removed." -ForegroundColor Green
    }
    default {
        Write-Host "User bailed out or made an invalid choice."
    }
}

Write-Host ""
Read-Host "Press Enter to exit"