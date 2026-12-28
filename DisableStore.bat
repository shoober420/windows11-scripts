rem # Disable Microsoft Store App

rem # !!! WARNING !!!

rem # BREAKS MINECRAFT

rem # !!! WARNING !!!

PAUSE

net stop NcbService
net stop camsvc
net stop UdkUserSvc
net stop UnistoreSvc
net stop UserDataSvc
net stop InstallService
net stop OneSyncSvc
net stop ClipSVC
net stop PushToInstall
net stop cbdhsvc
net stop LicenseManager
net stop TimeBrokerSvc

reg add "HKLM\Software\Policies\Microsoft\PushToInstall" /v "DisablePushToInstall" /t REG_DWORD /d "1" /f

reg add "HKLM\SYSTEM\CurrentControlSet\Services\NcbService" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\camsvc" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\UdkUserSvc" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\UnistoreSvc" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\UserDataSvc" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\InstallService" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\OneSyncSvc" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\ClipSVC" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\PushToInstall" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\cbdhsvc" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\LicenseManager" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\TimeBrokerSvc" /v "Start" /t REG_DWORD /d "4" /f



@echo off



echo.
echo Windows Firewall
echo.
echo 1. Disable Windows Firewall
echo 2. Enable Windows Firewall
echo 3. SKIP
echo C. Cancel
echo.
choice /c 1234C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
call :skup
) else if 2 EQU %ERRORLEVEL% (
call :enwf
) else if 1 EQU %ERRORLEVEL% (
call :diswf
) else if 0 EQU %ERRORLEVEL% (
echo User bailed out.
)

goto :eof

:diswf
echo User chose Disable Windows Firewall

cd "%~dp0"
call DisableWindowsFirewall.bat

goto :end

:enwf
echo User Chose Enable Windows Firewall

cd "%~dp0"
call EnableWindowsFirewall.bat

goto :end

:skup
echo User chose SKIP

goto :end

:end



echo.
echo Event Trace Sessions
echo.
echo 1. Disable Event Trace Sessions (BORKS WINGET)
echo 2. Enable Event Trace Sessions
echo 3. SKIP
echo C. Cancel
echo.
choice /c 1234C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
call :skupe
) else if 2 EQU %ERRORLEVEL% (
call :enets
) else if 1 EQU %ERRORLEVEL% (
call :disets
) else if 0 EQU %ERRORLEVEL% (
echo User bailed out.
)

goto :eof

:disets
echo User chose Disable Event Trace Sessions

cd "%~dp0"
call DisableEventTraceSessions.bat

goto :end

:ensets
echo User chose Enable Event Trace Sessions

cd "%~dp0"
call EnableEventTraceSessions.bat

goto :end

:skupe
echo User Chose SKIP

goto :end

:end



PAUSE