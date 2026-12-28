rem # Fix USB Tethering
rem # When using cell phone internet

REG DELETE "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" /v MitigationOptions /f

PAUSE