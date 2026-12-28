rem # Aero Lite Theme

rem !!! WARNING !!!
rem CAUSES BLACK SCREEN AT LOGIN
rem !!! WARNING !!!

PAUSE



@echo off



echo.
echo Aero Lite Theme
echo.
echo 1. Enable Aero Lite
echo 2. Disable Aero Lite
echo C. Cancel
echo.
choice /c 123C /m "Choose an option :"

if 3 EQU %ERRORLEVEL% (
echo User chose to cancel.
) else if 2 EQU %ERRORLEVEL% (
call :liteoff
) else if 1 EQU %ERRORLEVEL% (
 call :liteon
) else if 0 EQU %ERRORLEVEL% (
echo User bailed out.
)

goto :eof

:liteon
echo User chose Enable Aero Lite

takeown /s %computername% /u %username% /f "C:\Windows\Resources\Themes\aero\aero.msstyles"
icacls "C:\Windows\Resources\Themes\aero\aero.msstyles" /grant:r %username%:F
rem taskkill /im dwminit.dll /f
rem del "C:\Windows\System32\dwminit.dll" /s /f /q
ren "C:\Windows\Resources\Themes\aero\aero.msstyles" "aero.msstyles.bak"

goto :end

:liteoff
echo User chose Disable Aero Lite

takeown /s %computername% /u %username% /f "C:\Windows\Resources\Themes\aero\aero.msstyles"
icacls "C:\Windows\Resources\Themes\aero\aero.msstyles" /grant:r %username%:F
rem taskkill /im dwminit.dll /f
ren "C:\Windows\Resources\Themes\aero\aero.msstyles.bak" "aero.msstyles"

goto :end

:end

PAUSE




