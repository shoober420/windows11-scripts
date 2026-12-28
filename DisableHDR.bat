rem # Disable HDR

rem # !!! WARNING !!!

rem # RECOMMENDED TO DISABLE ONBOARD INTEGRATED GPU IN BIOS IF POSSIBLE

rem # Double check to make sure the correct dedicated GPU hardware ID was selected or performance will suffer

rem # !!! WARNING !!!

rem # wmic path win32_videocontroller get PNPDeviceID,Name

PAUSE

rem # HighPerfAdapter must match Hardware ID in Device Manager for dedicated GPU

rem # Device Manager > Display Adapters > "GPUNAME" > Properties > Details > Property > Hardware Ids

rem # HighPerfAdapter="VEN&DEV&SUBSYS" / PCI\VEN_10DE&DEV_2684&SUBSYS_89321043 / HighPerfAdapter=10DE&2684&89321043

rem # reg add "HKCU\Software\Microsoft\DirectX\UserGpuPreferences" /v "DirectXUserGlobalSettings" /t REG_SZ /d "HighPerfAdapter=10DE&2684&89321043"

rem # AutoHDR requires SwapEffectUpgradeEnable to be turned on

PAUSE

rem # garlin: https://www.elevenforum.com/members/garlin.5387/
rem # https://www.elevenforum.com/t/find-gpu-ven-dev-subsys-values-for-highperfadapter-option-using-wmic-or-other-method.30127/post-521164
rem # https://www.elevenforum.com/t/pnputil-uninstall-integrated-gpu.33072/

rem for /f "tokens=1-6 delims=_&" %%a in ('wmic path win32_videocontroller where "not AdapterDACType like 'Internal'" get PNPDeviceID ^| find "PCI"') do (
rem    reg add "HKCU\Software\Microsoft\DirectX\UserGpuPreferences" /v "DirectXUserGlobalSettings" /t REG_SZ /d "HighPerfAdapter=%%b&%%d&%%f;AutoHDREnable=0;VRROptimizeEnable=0;SwapEffectUpgradeEnable=0"
rem )

rem # Turn On or Off Optimizations for Windowed Games
reg add "HKCU\Software\Microsoft\DirectX\GraphicsSettings" /v "SwapEffectUpgradeCache" /t REG_DWORD /d "0" /f

rem # Disable HDR Video Streaming
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\VideoSettings" /v "EnableHDRForPlayback" /t REG_DWORD /d "0" /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\VideoSettings" /v "DisableHDROnBattery" /t REG_DWORD /d "1" /f

rem wmic path win32_videocontroller get PNPDeviceID,Name

cd "%~dp0"
powershell.exe ./DisableHDR.ps1
cd "%~dp0"

PAUSE