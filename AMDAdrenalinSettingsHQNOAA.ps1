# # AMD Adrenalin video card tweaks
# # HIGH QUALITY
# # NO ANTI-ALIASING
# # Last key may vary from 0000 to 0001 if dual NVIDIA/AMD machine is used
# # _NA = Not Available
# # 0 = Available / 1 = Not Available
# # REBOOT REQUIRED
# # WMI SERVICE REQUIRED

# Ensure script is run as Administrator
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Please run this script as an Administrator!" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit
}

Read-Host "Press Enter to start AMD Adrenalin video card tweaks (No Anti-Aliasing)..."

# Enable and start WMI
Set-Service -Name "Winmgmt" -StartupType Automatic
Start-Service -Name "Winmgmt" -ErrorAction SilentlyContinue

# Set AMD CN WizardProfile
if (-not (Test-Path "HKCU:\Software\AMD\CN")) { New-Item -Path "HKCU:\Software\AMD\CN" -Force | Out-Null }
Set-ItemProperty -Path "HKCU:\Software\AMD\CN" -Name "WizardProfile" -Value "PROFILE_CUSTOM" -Type String

# Helper function to find GPU Class registry paths
function Get-GpuClassPaths {
    $paths = @()
    $videoControllers = Get-CimInstance -ClassName Win32_VideoController | Where-Object { $_.PNPDeviceID -like "*PCI\VEN_*" }
    foreach ($controller in $videoControllers) {
        $enumPath = "HKLM:\SYSTEM\ControlSet001\Enum\$($controller.PNPDeviceID)"
        if (Test-Path $enumPath) {
            $driverSubKey = (Get-ItemProperty -Path $enumPath -Name "Driver" -ErrorAction SilentlyContinue).Driver
            if ($driverSubKey -match "\{.*\}") {
                $guid = $Matches[0]
                $paths += "HKLM:\SYSTEM\CurrentControlSet\Control\Class\$guid"
            }
        }
    }
    return $paths | Select-Object -Unique
}

$classPaths = Get-GpuClassPaths
if ($classPaths.Count -eq 0) {
    Write-Host "No matching GPU class registry paths found." -ForegroundColor Yellow
}

foreach ($path in $classPaths) {
    $umdPath = "$path\UMD"
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    if (-not (Test-Path $umdPath)) { New-Item -Path $umdPath -Force | Out-Null }

    # Helper function to set registry properties for both main and UMD paths
    function Set-BothReg {
        param([string]$Name, [object]$Value, [string]$Type)
        Set-ItemProperty -Path $path -Name $Name -Value $Value -Type $Type
        Set-ItemProperty -Path $umdPath -Name $Name -Value $Value -Type $Type
    }

    Set-BothReg "AdvancedMetrics_DEF" "false" "String"
    Set-BothReg "AdvancedMetrics_NA" "true" "String"

    # High Quality Anisotropic Filtering (LEGACY OPTION: DISABLE)
    Set-BothReg "AreaAniso" ([byte[]](0x31, 0x00)) "Binary"
    Set-BothReg "AreaAniso_DEF" "1" "String"
    Set-BothReg "AreaAniso_NA" "0" "String"

    # Adaptive Sampled Transparent Textures AA
    Set-BothReg "ASTT" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "ASTT_DEF" "0" "String"
    Set-BothReg "ASTT_NA" "0" "String"

    # Anti-Aliasing Filter (AAF)
    Set-BothReg "AAF" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "AAF_DEF" "0" "String"
    Set-BothReg "AAF_NA" "0" "String"

    # Adaptive AA
    Set-BothReg "ATMS" ([byte[]](0x2d, 0x00, 0x31, 0x00)) "Binary"
    Set-BothReg "ATMS_DEF" "-1" "String"
    Set-BothReg "ATMS_NA" "0" "String"

    # Super Sampling on Adaptive Anti Aliasing
    Set-BothReg "ASE" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "ASE_DEF" "0" "String"
    Set-BothReg "ASE_NA" "0" "String"

    # Super Sampling
    Set-BothReg "ASD" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "ASD_DEF" "0" "String"
    Set-BothReg "ASD_NA" "0" "String"

    # Disable FSAA
    Set-BothReg "FSAAPerfMode" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "FSAAPerfMode_DEF" "0" "String"
    Set-BothReg "FSAAPerfMode_NA" "0" "String"

    Set-BothReg "AutoColorDepthReduction" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "AutoColorDepthReduction_DEF" "0" "String"
    Set-BothReg "AutoColorDepthReduction_NA" "0" "String"

    # Enhanced Quality Mode for AA
    Set-BothReg "EQAA" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "EQAA_DEF" "0" "String"
    Set-BothReg "EQAA_NA" "0" "String"

    # Geometry Instancing (INCREASE PERFORMANCE)
    Set-BothReg "GI" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "GI_DEF" "0" "String"
    Set-BothReg "GI_NA" "0" "String"

    # Morphological AA
    Set-BothReg "MLF" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "MLF_DEF" "0" "String"
    Set-BothReg "MLF_NA" "0" "String"

    # Texture Filtering Quality
    Set-BothReg "TFQ" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "TFQ_DEF" "0" "String"
    Set-BothReg "TFQ_NA" "0" "String"

    Set-BothReg "AnistotropyOptimise" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "AnistotropyOptimise_DEF" "0" "String"
    Set-BothReg "AnistotropyOptimise_NA" "0" "String"

    Set-BothReg "TrilinearOptimise" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "TrilinearOptimise_DEF" "0" "String"
    Set-BothReg "TrilinearOptimise_NA" "0" "String"

    # Multi-GPU rendering mode
    Set-BothReg "MVPU" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "MVPU_DEF" "0" "String"
    Set-BothReg "MVPU_NA" "0" "String"

    Set-BothReg "AdaptiveAAMethod" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "AdaptiveAAMethod_DEF" "0" "String"
    Set-BothReg "AdaptiveAAMethod_NA" "0" "String"

    Set-BothReg "AAAMethod" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "AAAMethod_DEF" "0" "String"
    Set-BothReg "AAAMethod_NA" "0" "String"

    # Anisotropic Filtering
    Set-BothReg "AnisoDegree" ([byte[]](0x31, 0x33, 0x36)) "Binary"
    Set-BothReg "AnisoDegree_DEF" "16" "String"
    Set-BothReg "AnisoDegree_NA" "0" "String"

    Set-BothReg "AnisoType" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "AnisoType_DEF" "0" "String"
    Set-BothReg "AnisoType_NA" "0" "String"

    # Temporal Dithering
    Set-BothReg "DitherAlpha" ([byte[]](0x31, 0x00)) "Binary"
    Set-BothReg "DitherAlpha_DEF" "1" "String"
    Set-BothReg "DitherAlpha_NA" "0" "String"

    # Force 32bit Z-Buffer
    Set-BothReg "ForceZBufferDepth" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "ForceZBufferDepth_DEF" "0" "String"
    Set-BothReg "ForceZBufferDepth_NA" "0" "String"

    Set-BothReg "AntiAlias" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "AntiAlias_DEF" "0" "String"
    Set-BothReg "AntiAlias_NA" "0" "String"

    Set-BothReg "AntiAliasSamples" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "AntiAliasSamples_DEF" "0" "String"
    Set-BothReg "AntiAliasSamples_NA" "0" "String"

    # Disable TAA (Temporal Anti-Aliasing)
    Set-BothReg "TemporalAAMultiplier" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "TemporalAAMultiplier_DEF" "0" "String"
    Set-BothReg "TemporalAAMultiplier_NA" "0" "String"

    # Catalyst AI
    Set-BothReg "CatalystAI" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "CatalystAI_DEF" "0" "String"
    Set-BothReg "CatalystAI_NA" "0" "String"

    Set-BothReg "EnableTripleBuffering" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "EnableTripleBuffering_DEF" "0" "String"
    Set-BothReg "EnableTripleBuffering_NA" "0" "String"

    # Experimental buffering tweak
    Set-BothReg "GLPBMode" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "GLPBMode_DEF" "0" "String"
    Set-BothReg "GLPBMode_NA" "0" "String"

    # Surface Format Optimizations
    Set-BothReg "SurfaceFormatReplacements" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "SurfaceFormatReplacements_DEF" "0" "String"
    Set-BothReg "SurfaceFormatReplacements_NA" "0" "String"

    Set-ItemProperty -Path $path -Name "Tessellation_OPTION" -Value "3200" -Type String
    Set-ItemProperty -Path $path -Name "Tessellation_OPTION_DEF" -Value "2" -Type String
    Set-ItemProperty -Path $path -Name "Tessellation_OPTION_NA" -Value "0" -Type String
    Set-ItemProperty -Path $umdPath -Name "Tessellation_OPTION" -Value ([byte[]](0x33, 0x32, 0x30, 0x30)) -Type Binary
    Set-ItemProperty -Path $umdPath -Name "Tessellation_OPTION_DEF" -Value "2" -Type String
    Set-ItemProperty -Path $umdPath -Name "Tessellation_OPTION_NA" -Value "0" -Type String

    Set-BothReg "Tessellation" ([byte[]](0x36, 0x00, 0x34, 0x00)) "Binary"
    Set-BothReg "Tessellation_SET" ([byte[]](0x36, 0x00, 0x34, 0x00)) "Binary"
    Set-BothReg "Tessellation_DEF" "64" "String"
    Set-BothReg "Tessellation_NA" "0" "String"

    # Texture Optimizations
    Set-BothReg "TextureOpt" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "TextureOpt_DEF" "0" "String"
    Set-BothReg "TextureOpt_NA" "0" "String"

    # Texture Level of Detail
    Set-BothReg "TextureLod" ([byte[]](0x2d, 0x00, 0x31, 0x00)) "Binary"
    Set-BothReg "TextureLod_DEF" "-1" "String"
    Set-BothReg "TextureLod_NA" "0" "String"

    # Truform Tessellation (LEGACY: DISABLE)
    Set-BothReg "TruformMode" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "TruformMode_DEF" "0" "String"
    Set-BothReg "TruformMode_NA" "0" "String"

    Set-BothReg "ExportBumpMappedTex" ([byte[]](0x31, 0x00)) "Binary"
    Set-BothReg "ExportBumpMappedTex_DEF" "1" "String"
    Set-BothReg "ExportBumpMappedTex_NA" "0" "String"

    # Compressed Textures
    Set-BothReg "ExportCompressedTex" ([byte[]](0x30, 0x00)) "Binary"
    Set-BothReg "ExportCompressedTex_DEF" "0" "String"
    Set-BothReg "ExportCompressedTex_NA" "0" "String"

    Set-BothReg "HighQualityAF" ([byte[]](0x31, 0x00)) "Binary"
    Set-BothReg "HighQualityAF_DEF" "1" "String"
    Set-BothReg "HighQualityAF_NA" "0" "String"

    # ZFormats
    Set-ItemProperty -Path $path -Name "ZFormats_DEF" -Value "15" -Type String
    Set-ItemProperty -Path $path -Name "ZFormats_NA" -Value "0" -Type String
    Set-ItemProperty -Path $umdPath -Name "ZFormats_DEF" -Value "15" -Type String
    Set-ItemProperty -Path $umdPath -Name "ZFormats_NA" -Value "0" -Type String

    # LOD Adjustment (Level of Detail)
    Set-BothReg "LodAdj" "-6" "String"
}

# Apply global service registry tweaks for TemporalAAMultiplier
$serviceKeys = @(
    "HKLM:\SYSTEM\CurrentControlSet\Services\amdkmdag",
    "HKLM:\SYSTEM\CurrentControlSet\Services\amdkmdap",
    "HKLM:\SYSTEM\CurrentControlSet\Services\amdkmpfd",
    "HKLM:\SYSTEM\CurrentControlSet\Services\amdwddmg",
    "HKLM:\SYSTEM\CurrentControlSet\Services\amdgpuv",
    "HKLM:\SYSTEM\CurrentControlSet\Services\atikmdag"
)

foreach ($srvKey in $serviceKeys) {
    if (Test-Path $srvKey) {
        Set-ItemProperty -Path $srvKey -Name "TemporalAAMultiplier" -Value ([byte[]](0x30, 0x00)) -Type Binary
        Set-ItemProperty -Path $srvKey -Name "TemporalAAMultiplier_DEF" -Value "0" -Type String
        Set-ItemProperty -Path $srvKey -Name "TemporalAAMultiplier_NA" -Value "0" -Type String
    }
}

Write-Host ""
Write-Host "AMD Adrenalin tweaks (No Anti-Aliasing) applied successfully!" -ForegroundColor Green
Write-Host "REBOOT REQUIRED" -ForegroundColor Red
Write-Host ""
Read-Host "Press Enter to exit"