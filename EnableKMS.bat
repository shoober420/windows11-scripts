rem # Enable KMS (Key Management Service)
rem # KMS is used for volume licensing (Enterprise and Education editions), compared to Microsoft account activation method (HWID)

rem # https://learn.microsoft.com/en-us/windows/privacy/manage-connections-from-windows-operating-system-components-to-microsoft-services
rem # https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-server-2012-r2-and-2012/dn502532(v=ws.11)
rem # https://learn.microsoft.com/en-us/windows/client-management/mdm/policy-csp-licensing

rem # Enable KMS Telemetry
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\CurrentVersion\Software Protection Platform" /v "NoGenTicket" /f
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\CurrentVersion\Software Protection Platform" /v "AllowWindowsEntitlementReactivation" /f
reg delete "HKLM\SOFTWARE\Classes\AppID\slui.exe" /v "NoGenTicket" /f
reg delete "HKLM\SOFTWARE\Classes\AppID\SppComApi.dll" /v "NoGenTicket" /f

rem # Enable KMS validation
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows NT\CurrentVersion\Software Protection Platform" /v "NoAcquireGT" /f

rem # Enable More KMS telemetry
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SoftwareProtectionPlatform\Activation" /v "Manual" /f
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SoftwareProtectionPlatform\Activation" /v "ActivationInterval" /f
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SoftwareProtectionPlatform\Activation" /v "NotificationDisabled" /f

PAUSE