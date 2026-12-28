rem # PsExec (Process Execution)
rem # PsExec script to launch SYSTEM account privileges cmd prompt

rem # WinRE > Command prompt > notepad > file > open
rem # MIGHT be required to rename MsMpEng.exe and MpDefenderCoreService.exe

rem # NEEDED TO RUN Expert_Install.bat IF SAFE MODE IS BORKED
rem # USE ALTERNATE DIRECTORY IN SetACL.bat BEFORE RUNNING Expert_Install.bat
rem # MUST RUN Expert_Install.bat (PsExec) before Advanced_Install.bat WHEN SAFE MODE IS BORKED

rem # MUST RUN DisableWindowsFirewall.bat and DisableEventTraceSessions.bat AFTER Expert_Install.bat (PsExec)

PAUSE

cd %USERPROFILE%\Downloads\PSTools

psexec -i -s -accepteula -nobanner cmd

PAUSE