@echo off
rem # ==========================================
rem # RE-ENABLE BITLOCKER & DEVICE ENCRYPTION
rem # ==========================================
rem # Run this script as Administrator to undo the BitLocker disable settings.

PAUSE

rem # 1. Remove Device Encryption Blocks
reg delete "HKLM\System\CurrentControlSet\Control\BitLocker" /v "PreventDeviceEncryption" /f
fsutil behavior set disableencryption 0

rem # 2. Remove DMA Security Lock Policy Override
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "DisableExternalDMAUnderLock" /f

echo.
echo Policies restored. Initiating BitLocker encryption on drive C: ...
echo.

rem # 3. Turn BitLocker Protection Back On for C:
manage-bde -on C: -RecoveryPassword

echo.
echo Setup complete. Please restart your computer.
PAUSE