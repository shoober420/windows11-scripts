rem # Advanced Installation script

rem # Credits:

rem # https://www.elevenforum.com/members/garlin.5387
rem # https://www.elevenforum.com/members/csmc.38355
rem # jdallmann
rem # Kizzimo
rem # foss-lover34
rem # brusk9060
rem # dersk111y
rem # V3nilla
rem # ja2forever
rem # https://www.mdgx.com
rem # https://github.com/Batleman
rem # https://github.com/AlchemyTweaks
rem # https://github.com/TairikuOokami
rem # https://github.com/ionuttbara
rem # https://github.com/Hyyote
rem # https://github.com/MoriEdan
rem # https://github.com/NicholasBly
rem # https://github.com/rahilpathan
rem # https://github.com/ChrisTitusTech
rem # https://github.com/raspi
rem # https://github.com/simeononsecurity
rem # https://github.com/alufena
rem # https://sites.google.com/site/tweakradje/windows/windows-tweaking
rem # https://admx.help
rem # https://github.com/ancel1x/Ancels-Performance-Batch
rem # https://github.com/Batlez/Batlez-Tweaks
rem # https://sites.google.com/view/melodystweaks/basictweaks
rem # https://github.com/sherifmagdy32/gaming_os_tweaker
rem # https://github.com/HakanFly/Windows-Tweaks
rem # http://bbs.c3.wuyou.net/forum.php?mod=viewthread&tid=437913
rem # https://github.com/CrackedStuffEZ

rem # DisableUI.bat required to fix CrossDeviceResume.exe error after login

rem # RECOMMENDED TO DISABLE WINDOWS DEFENDER BEFORE RUNNING Advanced_Install.bat

rem # MUST USE PsExec WITH Expert_Install.bat WHEN SAFE MODE IS BORKED

rem # USE ALTERNATE DIRECTORY IN SetACL.bat BEFORE RUNNING Expert_Install.bat

rem # MUST RUN Expert_Install.bat (PsExec) before Advanced_Install.bat WHEN SAFE MODE IS BORKED

rem # MUST RUN DisableWindowsFirewall.bat and DisableEventTraceSessions.bat AFTER Expert_Install.bat (PsExec)



PAUSE



cd "%~dp0"
call SetACL.bat
cd "%~dp0"



@echo off



echo.
echo 1. Disable Windows Defender (Prevents advanced tweak commands from being blocked)
echo 2. SKIP
echo C. Cancel
echo.
choice /c 123C /m "Choose an option :"

if 3 EQU %ERRORLEVEL% (
echo User chose to cancel.
) else if 2 EQU %ERRORLEVEL% (
call :shkippp
) else if 1 EQU %ERRORLEVEL% (
call :defoff
) else if 0 EQU %ERRORLEVEL% (
echo User bailed out.
)

goto :eof

:defoff
echo User chose Disable Windows Defender (Prevents advanced tweak commands from being blocked)

cd "%~dp0"
call DisableWindowsDefender.bat

goto :end

:shkippp
echo User chose SKIP

goto :end

:end



@echo on



cd "%~dp0"



call EnablePowerShell.bat
cd "%~dp0"

call EnableTLS1.2.bat
cd "%~dp0"

call VCRedist.bat
cd "%~dp0"

call WingetUpdateApps.bat
cd "%~dp0"

call CPUTweaks.bat
cd "%~dp0"

call GPUTweaks.bat
cd "%~dp0"

call KernelTweaks.bat
cd "%~dp0"

call TimerTweaks.bat
cd "%~dp0"

rem call HardDrive_Tweaks.bat
powershell ./HardDrive_Tweaks.ps1
cd "%~dp0"

call USBTweaks.bat
cd "%~dp0"

call InputTweaks.bat
cd "%~dp0"

call InternetSettings.bat
cd "%~dp0"

call MouseAccelFix.bat
cd "%~dp0"

call NICProperties.bat
cd "%~dp0"

call PowerPlanUltra.bat
cd "%~dp0"

call DisableScheduledTasks.bat
cd "%~dp0"

call DisableEdge.bat
cd "%~dp0"

call DisableMIDI2.0.bat
cd "%~dp0"

call RAMTweaks.bat
cd "%~dp0"

call ThreadQuantum.bat
cd "%~dp0"

call UseLargePages.bat
cd "%~dp0"

call EnableClearPageFileAtShutdown.bat
cd "%~dp0"

call DisablePageFile.bat
cd "%~dp0"

call RemoveRemoteDesktopConnection.bat
cd "%~dp0"

call DisableHighPrecisionEventTimer.bat
cd "%~dp0"

call RemoveWindowsApps.bat
cd "%~dp0"

call RemoveWindowsFeatures.bat
cd "%~dp0"

call EnableSerializeTimerExpiration.bat
cd "%~dp0"

regedit.exe "%~dp0\MaxPendingInterrupts.reg"
cd "%~dp0"

regedit.exe "%~dp0\ResourceSets.reg"
cd "%~dp0"

regedit.exe "%~dp0\Base+OverTargetPriorities.reg"
cd "%~dp0"

call BCDEDIT_Tweaks.bat
cd "%~dp0"

rem call SetTimerResolution.bat
cd "%~dp0"

call DWM_ExclusiveModeFramerateAveragingPeriodMs.bat

cd "%~dp0"

call DWM_Tweaks.bat

cd "%~dp0"

call DisableComponents.bat
cd "%~dp0"

call DisableStartMenu.bat
cd "%~dp0"

call DisableShellExperienceHost.bat
cd "%~dp0"

call MTU.bat
cd "%~dp0"

call DeviceManager.bat
cd "%~dp0"

call NetworkTweaks.bat

cd "%~dp0"

call Windows11Tweaks.bat

cd "%~dp0"

call DisableSSL+LegacyTLS.bat
cd "%~dp0"

call RefreshRate.bat
cd "%~dp0"

call GPU_Scheduling.bat
cd "%~dp0"

call CPU_Mitigations.bat
cd "%~dp0"



@echo off



echo.
echo 1. Enable Prefetcher (RECOMMENDED)
echo 2. Disable Prefetcher
echo 3. SKIP
echo C. Cancel
echo.
choice /c 123C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
   call :scccipsterrzzz
) else if 2 EQU %ERRORLEVEL% (
   call :pd
) else if 1 EQU %ERRORLEVEL% (
   call :pe
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:pe
echo User chose Enable Prefetcher (RECOMMENDED)

cd "%~dp0"
call EnablePrefetcher.bat
cd "%~dp0"

goto :end

:pd
echo User chose Disable Prefetcher

cd "%~dp0"
call DisablePrefetcher.bat
cd "%~dp0"

goto :end

:scccipsterrzzz
echo User chose SKIP

goto :end

:end



echo.
echo 1. Enable SuperFetch
echo 2. Disable SuperFetch
echo 3. SKIP
echo C. Cancel
echo.
choice /c 123C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
   call :scccipsteerrzzzzz
) else if 2 EQU %ERRORLEVEL% (
   call :sd
) else if 1 EQU %ERRORLEVEL% (
   call :se
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:se
echo User chose Enable SuperFetch

cd "%~dp0"
call EnableSysMain.bat
cd "%~dp0"

goto :end

:sd
echo User chose Disable SuperFetch

cd "%~dp0"
call DisableSysMain.bat
cd "%~dp0"

goto :end

:scccipsteerrzzzzz
echo User chose SKIP

goto :end

:end



echo.
echo 1. Above Normal Priority
echo 2. High Priority
echo 3. Disable Audit Level ONLY (RECOMMENDED)
echo 4. DELETE REGISTRY KEYS
echo 5. SKIP
echo C. Cancel
echo.
choice /c 12345C /m "Choose an option :"

if 6 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 5 EQU %ERRORLEVEL% (
   call :scccipsterzzz
) else if 4 EQU %ERRORLEVEL% (
   call :deletekeys
) else if 3 EQU %ERRORLEVEL% (
   call :disaudit
) else if 2 EQU %ERRORLEVEL% (
   call :highp
) else if 1 EQU %ERRORLEVEL% (
   call :aboven
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:aboven
echo User chose Above Normal Priority

cd "%~dp0"
call AboveNormalPriority.bat
cd "%~dp0"

goto :end

:highp
echo User chose High Priority

cd "%~dp0"
call HighPriority.bat
cd "%~dp0"

goto :end

:disaudit
echo User chose Disable Audit Level ONLY (RECOMMENDED)

cd "%~dp0"
call DisableAuditLevel.bat
cd "%~dp0"

goto :end

:deletekeys
echo User chose DELETE REGISTRY KEYS

cd "%~dp0"
call DisablePriority.bat
cd "%~dp0"

goto :end

:scccipsterzzz
echo User chose SKIP

goto :end

:end



echo.
echo 1. Disable Security Settings (BREAKS CERTAIN ANTICHEATS)
echo 2. Disable Security Settings (ANTICHEAT SUPPORT)
echo 3. SKIP
echo C. Cancel
echo.
choice /c 123C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
   call :skipsterzz
) else if 2 EQU %ERRORLEVEL% (
   call :secac
) else if 1 EQU %ERRORLEVEL% (
   call :secoff
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:secoff
echo User chose Disable Security Settings (BREAKS CERTAIN ANTICHEATS)

cd "%~dp0"
call SecuritySettings.bat
cd "%~dp0"

goto :end

:secac
echo User chose Disable Security Settings (ANTICHEAT SUPPORT)

cd "%~dp0"
call SecuritySettings_AntiCheat.bat
cd "%~dp0"

goto :end

:skipsterzz
echo User chose SKIP

goto :end

:end



echo.
echo 1. BLUETOOTH ENABLED
echo 2. BLUETOOTH DISABLED
echo C. Cancel
echo.
choice /c 12C /m "Choose an option :"

if 3 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 2 EQU %ERRORLEVEL% (
   call :BTOFF
) else if 1 EQU %ERRORLEVEL% (
   call :BTON
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:BTON
echo User chose BLUETOOTH ENABLED

cd "%~dp0"
call EnableBluetooth.bat
cd "%~dp0"

goto :end

:BTOFF
echo User chose BLUETOOTH DISABLED

cd "%~dp0"
call DisableBluetooth.bat
cd "%~dp0"

goto :end

:end



echo.
echo 1. TPM ENABLED
echo 2. TPM DISABLED (BREAKS CERTAIN ANTICHEATS / EAC)
echo 3. SKIP
echo C. Cancel
echo.
choice /c 123C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
   call :TPMSKIP
) else if 2 EQU %ERRORLEVEL% (
   call :TPMOFF
) else if 1 EQU %ERRORLEVEL% (
   call :TPMON
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:TPMON
echo User chose TPM ENABLED

cd "%~dp0"
call EnableTPM+SecureBoot.bat
cd "%~dp0"

goto :end

:TPMOFF
echo User chose TPM DISABLED

cd "%~dp0"
call DisableTPM+SecureBoot.bat
cd "%~dp0"

goto :end

:TPMSKIP
echo User chose SKIP

cd "%~dp0"

goto :end

:end



echo.
echo 1. BitLocker + File Compression ENABLED
echo 2. BitLocker + File Compression DISABLED
echo 3. SKIP
echo C. Cancel
echo.
choice /c 123C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
   call :BLSKIP
) else if 2 EQU %ERRORLEVEL% (
   call :BLOFF
) else if 1 EQU %ERRORLEVEL% (
   call :BLON
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:BLON
echo User chose BitLocker + File Compression ENABLED

cd "%~dp0"
call EnableBitLocker.bat
cd "%~dp0"

goto :end

:BLOFF
echo User chose BitLocker + File Compression DISABLED

cd "%~dp0"
call DisableBitLocker.bat
cd "%~dp0"
call Decrypt+OSCompression.bat
cd "%~dp0"

goto :end

:BLSKIP
echo User chose SKIP

cd "%~dp0"

goto :end

:end



echo.
echo 1. Static IP Connection
echo 2. DHCP Connection
echo 3. SKIP
echo C. Cancel
echo.
choice /c 123C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
   call :ZKEP
) else if 2 EQU %ERRORLEVEL% (
   call :DHCPON
) else if 1 EQU %ERRORLEVEL% (
   call :STATICON
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:DHCPON
echo User chose DHCP Connection

goto :end

:STATICON
echo User chose Static IP Connection

cd "%~dp0"
call DisableDHCP.bat
cd "%~dp0"
call StaticIPConnection.bat
cd "%~dp0"
call DisableWinHTTP.bat
cd "%~dp0"
call DisableWLAN_AutoConfig.bat
cd "%~dp0"

goto :end

:ZKEP
echo User chose SKIP

goto :end

:end



echo.
echo 1. NVIDIA GPU
echo 2. AMD GPU
echo 3. SKIP
echo C. Cancel
echo.
choice /c 123C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
   call :GPUSHCEPS
) else if 2 EQU %ERRORLEVEL% (
   call :AMD
) else if 1 EQU %ERRORLEVEL% (
   call :NV
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:AMD
echo User chose AMD GPU

rem call AMDGPUTweaks.bat

cd "%~dp0"
powershell.exe ./AMDGPUTweaks.ps1
cd "%~dp0"

powershell.exe ./AMDGPU_Boost_Upscaling.ps1
cd "%~dp0"

goto :end

:NV
echo User chose NVIDIA GPU

rem call NVGPUTweaks.bat

cd "%~dp0"
powershell.exe ./NVGPUTweaks.ps1
cd "%~dp0"

goto :end

:GPUSHCEPS
echo User chose SKIP

cd "%~dp0"

goto :end

:end



echo.
echo 1. Enable System Profile Tweaks
echo 2. Disable System Profile Tweaks
echo 3. SKIP
echo C. Cancel
echo.
choice /c 123C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
   call :skipsterzzss
) else if 2 EQU %ERRORLEVEL% (
   call :sysprooff
) else if 1 EQU %ERRORLEVEL% (
   call :sysproon
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:sysproon
echo User chose Enable System Profile Tweaks

cd "%~dp0"
call EnableSystemProfile.bat
cd "%~dp0"

goto :end

:sysprooff
echo User chose Disable System Profile Tweaks

cd "%~dp0"
call DisableSystemProfile.bat
cd "%~dp0"

goto :end

:skipsterzzss
echo User chose SKIP

goto :end

:end



echo.
echo Fullscreen Optimizations (FSO)
echo.
echo 1. Enable FSO
echo 2. Disable FSO (HDR OFF)
echo 3. SKIP
echo C. Cancel
echo.
choice /c 1234C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
   call :sccipp
) else if 2 EQU %ERRORLEVEL% (
   call :fsooff
) else if 1 EQU %ERRORLEVEL% (
   call :fsoon
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:fsoon
echo User chose Enable FSO

cd "%~dp0"
call EnableFullscreenOptimizations.bat
cd "%~dp0"

goto :end

:fsooff
echo User chose Disable FSO (HDR OFF)

cd "%~dp0"
call DisableFullscreenOptimizations.bat
cd "%~dp0"

goto :end

:sccipp
echo User chose SKIP

goto :end

:end



echo.
echo 1. Enable Thread DPC
echo 2. Disable Thread DPC
echo C. Cancel
echo.
choice /c 12C /m "Choose an option :"

if 3 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 2 EQU %ERRORLEVEL% (
   call :threadoff
) else if 1 EQU %ERRORLEVEL% (
   call :threadon
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:threadon
echo User chose Enable Thread DPC

cd "%~dp0"
call EnableThreadDPC.bat
cd "%~dp0"

goto :end

:threadoff
echo User chose Disable Thread DPC

cd "%~dp0"
call DisableThreadDPC.bat
cd "%~dp0"

goto :end

:end



echo.
echo 1. ENABLE KERNEL DPC TWEAKS
echo 2. DISABLE KERNEL DPC TWEAKS
echo C. Cancel
echo.
choice /c 12C /m "Choose an option :"

if 3 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 2 EQU %ERRORLEVEL% (
   call :kdpcoff
) else if 1 EQU %ERRORLEVEL% (
   call :kdpcon
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:kdpcon
echo User chose ENABLE KERNEL DPC TWEAKS

cd "%~dp0"
call EnableKernelDPCTweaks.bat
cd "%~dp0"

goto :end

:kdpcoff
echo User chose DISABLE KERNEL DPC TWEAKS

cd "%~dp0"
call DisableKernelDPCTweaks.bat
cd "%~dp0"

goto :end

:end



echo.
echo 1. TouchPad ENABLED
echo 2. TouchPad DISABLED
echo C. Cancel
echo.
choice /c 12C /m "Choose an option :"

if 3 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 2 EQU %ERRORLEVEL% (
   call :TPOFF
) else if 1 EQU %ERRORLEVEL% (
   call :TPON
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:TPOFF
echo User chose TouchPad DISABLED

cd "%~dp0"
call DisableTouchPad.bat
cd "%~dp0"

goto :end

:TPON
echo User chose TouchPad ENABLED

cd "%~dp0"
call EnableTouchPad.bat
cd "%~dp0"

goto :end

:end

cd "%~dp0"



ECHO R | powershell.exe ./DisableNetBIOS.ps1
cd "%~dp0"

ECHO R | powershell.exe ./DNS.ps1
cd "%~dp0"

ECHO R | powershell.exe ./DisableScheduledTasks.ps1
cd "%~dp0"

ECHO R | powershell.exe ./DisableIntegratedGPU.ps1
cd "%~dp0"

ECHO R | powershell.exe ./DisablePowerManagement.ps1
cd "%~dp0"

ECHO R | powershell.exe ./DisableSoundEnhancements.ps1
cd "%~dp0"

ECHO R | powershell.exe ./44100hz.ps1
cd "%~dp0"

ECHO R | powershell.exe ./NoSounds.ps1
cd "%~dp0"


echo.
echo 1. Enable Microsoft Store
echo 2. Disable Microsoft Store (BREAKS MINECRAFT)
echo C. Cancel
echo.
choice /c 12C /m "Choose an option :"

if 3 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 2 EQU %ERRORLEVEL% (
   call :dstore
) else if 1 EQU %ERRORLEVEL% (
   call :estore
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:estore
echo User chose Enable Microsoft Store

cd "%~dp0"
call EnableStore.bat
cd "%~dp0"

goto :end

:dstore
echo User chose Disable Microsoft Store (BREAKS MINECRAFT)

cd "%~dp0"
call DisableStore.bat
cd "%~dp0"

goto :end

:end



echo.
echo 1. Install Microsoft Store
echo 2. Remove Microsoft Store (BREAKS MINECRAFT)
echo 3. SKIP
echo C. Cancel
echo.
choice /c 1234C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
   call :skippert
) else if 2 EQU %ERRORLEVEL% (
   call :ustore
) else if 1 EQU %ERRORLEVEL% (
   call :istore
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:istore
echo User chose Install Microsoft Store

cd "%~dp0"
call InstallStore.bat
cd "%~dp0"

goto :end

:ustore
echo User chose Remove Microsoft Store

cd "%~dp0"
call RemoveStore.bat
cd "%~dp0"

goto :end

:skippert
echo User chose SKIP

goto :end

:end



echo.
echo 1. Internet Services ENABLED
echo 2. Internet Services DISABLED (BREAKS VPN)
echo 3. SKIP
echo C. Cancel
echo.
choice /c 123C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
   call :skipplez
) else if 2 EQU %ERRORLEVEL% (
   call :innernetoff
) else if 1 EQU %ERRORLEVEL% (
   call :innerneton
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:innerneton
echo User chose Internet Services ENABLED

cd "%~dp0"
call EnableServicesInternet.bat
cd "%~dp0"

goto :end

:innernetoff
echo User chose Internet Services DISABLED (BREAKS VPN)

cd "%~dp0"
call DisableServicesInternet.bat
cd "%~dp0"

goto :end

:skipplez
echo User chose SKIP

goto :end

:end

cd "%~dp0"



echo.
echo 1. Windows Services ENABLED
echo 2. Windows Services DISABLED (MAY BREAK SOME APPS)
echo 3. SKIP
echo C. Cancel
echo.
choice /c 123C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
   call :skipples
) else if 2 EQU %ERRORLEVEL% (
   call :SVCOFF
) else if 1 EQU %ERRORLEVEL% (
   call :SVCON
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:SVCON
echo User chose Windows Services ENABLED

cd "%~dp0"
call EnableServicesWindows.bat
cd "%~dp0"

goto :end

:SVCOFF
echo User chose Windows Services DISABLED (MAY BREAK SOME APPS)

cd "%~dp0"
call DisableServicesWindows.bat
cd "%~dp0"

goto :end

:skipples
echo User chose SKIP

goto :end

:end

cd "%~dp0"



echo.
echo 1. Keep Firewall Rules
echo 2. Remove Firewall Rules
echo C. Cancel
echo.
choice /c 12C /m "Choose an option :"

if 3 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 2 EQU %ERRORLEVEL% (
   call :FWOFF
) else if 1 EQU %ERRORLEVEL% (
   call :FWON
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:FWON
echo User chose Keep Firewall Rules

goto :end

:FWOFF
echo User chose Remove Firewall Rules

cd "%~dp0"
call RemoveFirewallRules.bat
cd "%~dp0"

goto :end

:end

cd "%~dp0"



echo.
echo 1. Keep StartUp Apps
echo 2. Remove StartUp Apps
echo 3. SKIP
echo C. Cancel
echo.
choice /c 123C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
   call :skipplerzzzzz
) else if 2 EQU %ERRORLEVEL% (
   call :restartups
) else if 1 EQU %ERRORLEVEL% (
   call :keepstart
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:keepstart
echo User chose Keep StartUp Apps

goto :end

:restartups
echo User chose Remove StartUp Apps

cd "%~dp0"
call RemoveStartUpApps.bat
cd "%~dp0"

goto :end

:skipplerzzzzz
echo User chose Keep StartUp Apps

goto :end

:end



echo.
echo 1. Enable Windows 95 Theme
echo 2. Keep Current Theme
echo C. Cancel
echo.
choice /c 12C /m "Choose an option :"

if 3 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 2 EQU %ERRORLEVEL% (
   call :KEEPTHEME
) else if 1 EQU %ERRORLEVEL% (
   call :WIN95ON
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:KEEPTHEME
echo User chose Keep Current Theme

goto :end

:WIN95ON
echo User chose Enable Windows 95 Theme

cd "%~dp0"
call Theme.bat
cd "%~dp0"

goto :end

:end



echo.
echo High-Contrast Theme must be on (Accessibility ^> Contrast themes: On) to fix CTRL+ALT+DEL revert W95 theme bug
echo 1. Enable High-Contrast Theme (MORE WINDOWS 95 THEME) (FIX CTRL+ALT+DEL REVERT THEME BUG) (Accessibility ^> Contrast themes: On)
echo 2. Disable High-Contrast Theme (ENABLE DEFAULT AERO) (Accessibility ^> Contrast themes: Off)
echo 3. SKIP (DEFAULT)
echo C. Cancel
echo.
choice /c 123C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
   call :HCSKIP
) else if 2 EQU %ERRORLEVEL% (
   call :HCOFF
) else if 1 EQU %ERRORLEVEL% (
   call :HCON
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:HCOFF
echo User chose Disable High-Contrast Theme (ENABLE DEFAULT AERO)

cd "%~dp0"
powershell.exe ./DisableHighContrastTheme.ps1
cd "%~dp0"

goto :end

:HCON
echo User chose Enable High-Contrast Theme (MORE WINDOWS 95 THEME)

cd "%~dp0"
powershell.exe ./EnableHighContrastTheme.ps1
cd "%~dp0"

goto :end

:HCSKIP
echo User chose SKIP (DEFAULT)

cd "%~dp0"

goto :end

:end



echo.
echo 1. Enable Solid Color Background
echo 2. Enable Solid Color Background (High Contrast Theme)
echo 3. Keep Current Wallpaper
echo C. Cancel
echo.
choice /c 123C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
   call :WALLPAPER
) else if 2 EQU %ERRORLEVEL% (
   call :SOLIDHC
) else if 1 EQU %ERRORLEVEL% (
   call :SOLID
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:WALLPAPER
echo User chose Keep Current Wallpaper

goto :end

:SOLIDHC
echo User chose Solid Color Background (High Contrast Theme)

cd "%~dp0"
call WallpaperSolidColorHighContrast.bat
cd "%~dp0"

goto :end

:SOLID
echo User chose Solid Color Background

cd "%~dp0"
call WallpaperSolidColor.bat
cd "%~dp0"

goto :end

:end



echo.
echo 1. Enable Windows 95 Vaporwave Accent Colors
echo 2. Keep Current Accent Color
echo C. Cancel
echo.
choice /c 12C /m "Choose an option :"

if 3 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 2 EQU %ERRORLEVEL% (
   call :KEEPACCENT
) else if 1 EQU %ERRORLEVEL% (
   call :VAPORWAVE
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:KEEPACCENT
echo User chose Keep Current Accent Color

goto :end

:VAPORWAVE
echo User chose Enable Windows 95 Vaporwave Accent Colors

cd "%~dp0"
call AccentColor.bat
cd "%~dp0"

rem # CAUSES BLACK SCREEN AT LOGIN
rem call AeroLite.bat

goto :end

:end



echo.
echo 1. Force 96 Monitor DPI (Better mouse movement) (MAY CAUSE BLURRY TEXT IN CERTAIN APPS)
echo 2. Keep Current Monitor DPI
echo C. Cancel
echo.
choice /c 12C /m "Choose an option :"

if 3 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 2 EQU %ERRORLEVEL% (
   call :DEFDPI
) else if 1 EQU %ERRORLEVEL% (
   call :96DPI
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:DEFDPI
echo User chose Keep Current Monitor DPI

goto :end

:96DPI
echo User chose Force 96 Monitor DPI

cd "%~dp0"
call DisablePerProcessSystemDPI.bat
cd "%~dp0"

goto :end

:end



echo.
echo 1. Enable AMDGPU: DalDramClockChangeLatencyNs tweak (MAY CAUSE BLACK SCREEN AND FLICKERING)
echo 2. Disable AMDGPU: DalDramClockChangeLatencyNs tweak
echo 3. SKIP
echo C. Cancel
echo.
choice /c 123C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
   call :skipsters
) else if 2 EQU %ERRORLEVEL% (
   call :damddaldram
) else if 1 EQU %ERRORLEVEL% (
   call :amddaldram
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:amddaldram
echo User chose Enable AMDGPU: DalDramClockChangeLatencyNs tweak (MAY CAUSE BLACK SCREEN AND FLICKERING)

cd "%~dp0"
rem call EnableAMDGPU_DalDramClockChangeLatencyNs.bat
reg import "EnableAMDGPU_DalDramClockChangeLatencyNs.reg"
cd "%~dp0"

goto :end

:damddaldram
echo User chose Disable AMDGPU: DalDramClockChangeLatencyNs tweak

cd "%~dp0"
rem call DisableAMDGPU_DalDramClockChangeLatencyNs.bat
reg import "DisableAMDGPU_DalDramClockChangeLatencyNs.reg"
cd "%~dp0"

goto :end

:skipsters
echo User chose SKIP

goto :end

:end



echo.
echo 1. Enable Foreground Boost (MORE FPS)
echo 2. Disable Foreground Boost (LOWER LATENCY)
echo 3. SKIP
echo C. Cancel
echo.
choice /c 123C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
call :scccipsterrzzzs
) else if 2 EQU %ERRORLEVEL% (
call :boostoff
) else if 1 EQU %ERRORLEVEL% (
call :booston
) else if 0 EQU %ERRORLEVEL% (
echo User bailed out.
)

goto :eof

:booston
echo User chose Enable Foreground Boost (HIGH FPS)

cd "%~dp0"
call EnableForegroundBoost.bat
cd "%~dp0"

goto :end

:boostoff
echo User chose Disable Foreground Boost (LOWER LATENCY)

cd "%~dp0"
call DisableForegroundBoost.bat
cd "%~dp0"

goto :end

:scccipsterrzzzs
echo User chose SKIP

goto :end

:end



echo.
echo 1. Vim
echo 2. Notepad++
echo 3. Classic Notepad
echo 4. SKIP
echo C. Cancel
echo.
choice /c 1234C /m "Choose an option :"

if 5 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 4 EQU %ERRORLEVEL% (
   call :skippy
) else if 3 EQU %ERRORLEVEL% (
   call :cnote
) else if 2 EQU %ERRORLEVEL% (
   call :note
) else if 1 EQU %ERRORLEVEL% (
   call :vim
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:vim
echo User chose Vim

cd "%~dp0"
call InstallVim.bat
cd "%~dp0"

ECHO R | powershell.exe ./TextFileAssociationsVim.ps1
cd "%~dp0"

goto :end

:note
echo User chose Notepad++

cd "%~dp0"
call InstallNotepad++.bat
cd "%~dp0"

ECHO R | powershell.exe ./TextFileAssociationsNotepad++.ps1
cd "%~dp0"

goto :end

:cnote
echo User chose Classic Notepad

cd "%~dp0"

ECHO R | powershell.exe ./TextFileAssociationsClassicNotepad.ps1
cd "%~dp0"

goto :end

:skippy
echo User chose SKIP

goto :end

:end



echo.
echo 1. Uninstall Windows Terminal
echo 2. SKIP
echo C. Cancel
echo.
choice /c 12C /m "Choose an option :"

if 3 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 2 EQU %ERRORLEVEL% (
   call :skipster
) else if 1 EQU %ERRORLEVEL% (
   call :delterm
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:delterm
echo User chose Uninstall Windows Terminal

cd "%~dp0"
call RemoveWindowsTerminal.bat
cd "%~dp0"

goto :end

:skipster
echo User chose SKIP

goto :end

:end



rem # SETUP CUSTOM RESOLUTION UTILITY

rem # Launch GPU option scripts to finish installation (NVProfileInspector required for NVIDIA)

rem # NVIDIAPerformanceProfile.nip / NVIDIAHighQualityProfileOGL.nip / NVIDIAHighQualityProfileD3D.nip

rem # AMDAdrenalinSettingsPERF.bat / AMDAdrenalinSettingsHQ.bat

PAUSE