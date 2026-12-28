rem # dwminit.dll

rem # Terminal login required when disabling dwminit.dll

rem # dwminit.dll is required for DWM to function for video games (fullscreen)



@echo off



echo.
echo dwminit.dll
echo.
echo 1. Disable dwminit.dll (Terminal login required)
echo 2. Enable dwminit.dll
echo 3. SKIP
echo C. Cancel
echo.
choice /c 1234C /m "Choose an option :"

if 4 EQU %ERRORLEVEL% (
   echo User chose to cancel.
) else if 3 EQU %ERRORLEVEL% (
   call :skepp
) else if 2 EQU %ERRORLEVEL% (
   call :initon
) else if 1 EQU %ERRORLEVEL% (
   call :initoff
) else if 0 EQU %ERRORLEVEL% (
   echo User bailed out.
)

goto :eof

:initoff
echo User chose Disable dwminit.dll

rem # Fix Mouse
takeown /s %computername% /u %username% /f "C:\Windows\System32\dwminit.dll"
icacls "C:\Windows\System32\dwminit.dll" /grant:r %username%:F
rem taskkill /im dwminit.dll /f
rem del "C:\Windows\System32\dwminit.dll" /s /f /q
ren "C:\Windows\System32\dwminit.dll" "dwminit.dll.bak"

call WindowsUI_Login.bat

goto :end

:initon
echo User chose Enable dwminit.dll

rem # Fix Mouse
takeown /s %computername% /u %username% /f "C:\Windows\System32\dwminit.dll"
icacls "C:\Windows\System32\dwminit.dll" /grant:r %username%:F
rem taskkill /im dwminit.dll /f
rem del "C:\Windows\System32\dwminit.dll" /s /f /q
ren "C:\Windows\System32\dwminit.dll.bak" "dwminit.dll"

call WindowsUI_Login.bat

goto :end

:skepp
echo User chose SKIP

goto :end

:end

PAUSE




