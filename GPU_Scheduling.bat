rem # GPU Scheduling script

rem # Check GPU Scheduling (HAGS) support using DXDiag > "Save All Information" and looking in DxDiag.txt file

rem # Hardware Scheduling: DriverSupportState:AlwaysOff Enabled:False when HAGS DISABLED
rem # Block List: DISABLE_HWSCH when HAGS DISABLED

rem # HAGS REQUIRES NVIDIA GeForce GTX 1000 SERIES+ / Radeon RX 7000 SERIES+
rem # DLSS REQUIRES HAGS



@echo off



echo.
echo Hardware Accelerated GPU Scheduling (HAGS)
echo.
echo. REQUIRES NVIDIA GeForce GTX 1000 SERIES+ / Radeon RX 7000 SERIES+
echo. DLSS REQUIRES HAGS
echo.
echo 1. ENABLE Hardware Accelerated GPU Scheduling (HAGS)
echo 2. DISABLE Hardware Accelerated GPU Scheduling (HAGS)
echo C. Cancel
echo.
choice /c 12C /m "Choose an option :"

if 3 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 2 EQU %ERRORLEVEL% (
   call :hagsoff
) else if 1 EQU %ERRORLEVEL% (
   call :hagson
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:hagson
echo User chose ENABLE Hardware Accelerated GPU Scheduling (HAGS)

rem # Enable Hardware Accelerated GPU Scheduling (HAGS)
rem # GPU to handle some of its own scheduling tasks, potentially reducing CPU overhead and latency
rem # Required for DLSS Frame Generation
rem # 2 = HAGS ON / 1 = HAGS OFF

reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v "HwSchMode" /t REG_DWORD /d "2" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v "HwSchedMode" /t REG_DWORD /d "2" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v "HwSchTreatExperimentalAsStable" /t REG_DWORD /d "1" /f

rem # Delete Block List reg key to force HAGS and remove DISABLE_HWSCH entry
rem reg delete "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\BlockList\Kernel" /f

goto :end

:hagsoff
echo User chose DISABLE Hardware Accelerated GPU Scheduling (HAGS)

rem # Disable Hardware Accelerated GPU Scheduling (HAGS)
rem # GPU to handle some of its own scheduling tasks, potentially reducing CPU overhead and latency
rem # Required for DLSS Frame Generation
rem # 2 = HAGS ON / 1 = HAGS OFF

reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v "HwSchMode" /t REG_DWORD /d "1" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v "HwSchedMode" /t REG_DWORD /d "1" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v "HwSchTreatExperimentalAsStable" /t REG_DWORD /d "0" /f

goto :end

:end



echo.
echo GPU PREEMPTION
echo.
echo 1. ENABLE GPU PREEMPTION
echo 2. DISABLE GPU PREEMPTION
echo C. Cancel
echo.
choice /c 12C /m "Choose an option :"

if 3 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 2 EQU %ERRORLEVEL% (
   call :preoff
) else if 1 EQU %ERRORLEVEL% (
   call :preon
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:preon
echo User chose ENABLE GPU PREEMPTION

rem call EnableGPUPreemption.bat

cd "%~dp0"
powershell ./EnableGPUPreemption.ps1
cd "%~dp0"

goto :end

:preoff
echo User chose DISABLE GPU PREEMPTION

rem call DisableGPUPreemption.bat

cd "%~dp0"
powershell ./DisableGPUPreemption.ps1
cd "%~dp0"

goto :end

:end

PAUSE