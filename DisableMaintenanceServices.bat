rem # Disables maintenance services for adding and removing windows features and various tweaks

rem # "Get-WindowsOptionalFeature -Online" shows enabled features

net stop ClipSVC

net stop SENS
net stop Schedule
net stop TimeBrokerSvc
net stop DispBrokerDesktopSvc

net stop UsoSvc
net stop wisvc
net stop wuauserv
net stop BITS
net stop WaaSMedicSvc
net stop cryptsvc
net stop InventorySvc
net stop DoSvc
net stop DiagTrack
net stop DsmSvc
net stop sppsvc
net stop seclogon

rem net stop Dhcp

rem reg add "HKLM\SYSTEM\CurrentControlSet\Services\Dhcp" /v "Start" /t REG_DWORD /d "4" /f

rem bcdedit /set dhcp Off

rem # Required for Epic Games Launcher Installation
reg add "HKLM\SYSTEM\CurrentControlSet\Services\seclogon" /v "Start" /t REG_DWORD /d "4" /f

reg add "HKLM\SYSTEM\CurrentControlSet\Services\ClipSVC" /v "Start" /t REG_DWORD /d "4" /f

reg add "HKLM\SYSTEM\CurrentControlSet\Services\SENS" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Schedule" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\TimeBrokerSvc" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\DispBrokerDesktopSvc" /v "Start" /t REG_DWORD /d "4" /f

reg add "HKLM\SYSTEM\CurrentControlSet\Services\UsoSvc" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\wisvc" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\wuauserv" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\BITS" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\WaaSMedicSvc" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\InventorySvc" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\DoSvc" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\DiagTrack" /v "Start" /t REG_DWORD /d "4" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\DsmSvc" /v "Start" /t REG_DWORD /d "4" /f

reg add "HKLM\SYSTEM\CurrentControlSet\Services\sppsvc" /v "Start" /t REG_DWORD /d "4" /f

rem # TLS 1.2 or lower is required for Windows Update to work, TLS 1.3 not supported yet
reg add "HKLM\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\TLS 1.2\Client" /v "Enabled" /t REG_DWORD /d "0" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\TLS 1.2\Client" /v "DisabledByDefault" /t REG_DWORD /d "1" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\DTLS 1.2\Client" /v "Enabled" /t REG_DWORD /d "0" /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\DTLS 1.2\Client" /v "DisabledByDefault" /t REG_DWORD /d "1" /f

rem # Telemetry and Diagnostic Data must be enabled for Insider updates
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Diagnostics\DiagTrack" /v "ShowedToastAtLevel" /t REG_DWORD /d "1" /f
reg add "HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\DataCollection" /v "AllowTelemetry" /t REG_DWORD /d "0" /f

call DisableWindowsUpdate.bat

call DisableStore.bat

call DisableUI.bat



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
