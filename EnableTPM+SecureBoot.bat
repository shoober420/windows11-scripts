@echo off
rem # ==========================================
rem # REVERT TPM, BITLOCKER, & DEVICE GUARD TO DEFAULTS
rem # ==========================================
rem # Run this script as Administrator to undo the bypass modifications.

PAUSE

rem # 1. Remove Windows Setup Bypass Keys
reg delete "HKLM\SYSTEM\Setup\LabConfig" /v "BypassTPMCheck" /f
reg delete "HKLM\SYSTEM\Setup\LabConfig" /v "BypassSecureBootCheck " /f
reg delete "HKLM\SYSTEM\Setup\LabConfig" /v "BypassRAMCheck" /f
reg delete "HKLM\SYSTEM\Setup\MoSetup" /v "AllowUpgradesWithUnsupportedTPMOrCPU" /f

rem # 2. Revert BitLocker & TPM Policy Settings (Delete keys to restore OS defaults)
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "OSHardwareEncryption" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "OSAllowSoftwareEncryptionFailover" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "OSRestrictHardwareEncryptionAlgorithms" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "OSEnablePrebootInputProtectorsOnSlates" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "UseAdvancedStartup" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "EnableBDEWithNoTPM" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "UseTPM" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "UseTPMPIN" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "UseTPMKey" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "UseTPMKeyPIN" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "EnableNonTPM" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "UsePartialEncryptionKey" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "UsePIN" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "TPMAutoReseal" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "DisableExternalDMAUnderLock" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "OSManageNKP" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "OSAllowSecureBootForIntegrity" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "OSManageDRA" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "OSRecoveryPassword" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "OSRecoveryKey" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "OSActiveDirectoryBackup" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "FDVNoBitLockerToGoReader" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE" /v "RequireActiveDirectoryBackup" /f

rem # 3. Revert Platform Validation & Device Guard Settings
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE\PlatformValidation" /v "Enabled" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE\OSPlatformValidation_BIOS" /v "Enabled" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\FVE\OSPlatformValidation_UEFI" /v "Enabled" /f
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\CredentialGuard" /v "Enabled" /f
reg delete "HKLM\SOFTWARE\Microsoft\PolicyManager\default\VirtualizationBasedTechnology\HypervisorEnforcedCodeIntegrity" /v "value" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeviceGuard" /v "CachedDrtmAuthIndex" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeviceGuard" /v "RequireMicrosoftSignedBootChain" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeviceGuard" /v "Locked" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeviceGuard" /v "HypervisorEnforcedCodeIntegrity" /f
reg delete "HKLM\SOFTWARE\Microsoft\PolicyManager\default\DeviceGuard\EnableVirtualizationBasedSecurity" /v "value" /f

rem # 4. Revert TPM Management Policies
reg delete "HKLM\SOFTWARE\Policies\Microsoft\TPM" /v "OSManagedAuthLevel" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\TPM" /v "ActiveDirectoryBackup" /f

rem # 5. Revert BCD Boot Entropy settings
bcdedit.exe /deletevalue tpmbootentropy

echo.
echo Reversion complete. Please restart your computer.
PAUSE