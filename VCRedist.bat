rem # Installs all VCRedist packages

rem # Requires EnableStore.bat script to run if DisableServicesWindows.bat was executed

rem # DONT USE VCREDIST DOWNLOAD SCRIPT
rem # INSTALLS BLOAT
rem # VCRedist download script
rem # https://github.com/abbodi1406/vcredist

PAUSE

rem winget list
rem winget --info

rem cd C:\Program Files\WindowsApps\Microsoft.DesktopAppInstaller_1.20.1081.0_x64__8wekyb3d8bbwe

rem # Launch abbodi1406 script first and then fetch VCRedist packages after to make sure they are the latest ones
rem # INSTALLS BLOAT, DONT RUN
rem # winget install -e --id abbodi1406.vcredist

rem # BORKED
rem # Microsoft Visual Basic/C++ Runtime (x86)
rem winget install --id=ARP\Machine\X86\{C5E3A69D-D391-45A6-A8FB-00B01E2B010D} -e

rem # LEGACY
rem # Microsoft .NET Framework Version 1.1 Redistributable Package
rem # Microsoft.VCRedist.2003.x86
rem winget install --id=Microsoft.DotNet.Framework.Redistributable.1_1 -e

rem # Microsoft Visual C++ 2005 Redistributable
ECHO Y | winget install --id=Microsoft.VCRedist.2005.x86 -e
winget install --id=Microsoft.VCRedist.2005.x64 -e

rem # Microsoft Visual C++ 2008 Redistributable
winget install --id=Microsoft.VCRedist.2008.x86 -e
winget install --id=Microsoft.VCRedist.2008.x64 -e

rem # Microsoft Visual C++ 2010 Redistributable
winget install --id=Microsoft.VCRedist.2010.x86 -e
winget install --id=Microsoft.VCRedist.2010.x64 -e

rem # Microsoft Visual C++ 2012 Redistributable
winget install --id=Microsoft.VCRedist.2012.x86 -e
winget install --id=Microsoft.VCRedist.2012.x64 -e

rem # Microsoft Visual C++ 2013 Redistributable
winget install --id=Microsoft.VCRedist.2013.x86 -e
winget install --id=Microsoft.VCRedist.2013.x64 -e

rem # Microsoft Visual C++ 2026 Redistributable (DEPRECATED)
rem # winget install --id=ARP\Machine\X64\vcredist14_x86 -e
rem # winget install --id=ARP\Machine\X64\vcredist14_x64 -e

rem # Microsoft Visual C++ v14 Redistributable
winget install --id=Microsoft.VCRedist.2015+.x86 -e
winget install --id=Microsoft.VCRedist.2015+.x64 -e

PAUSE