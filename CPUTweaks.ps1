# Ensure script is running with Administrator privileges (required for HKLM)
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Error "[ERROR] This script modifies HKLM registry keys and must be run as an Administrator. Please restart PowerShell as Administrator."
    Read-Host -Prompt "Press Enter to exit"
    exit
}

# Get the number of logical processors
$threads = (Get-CimInstance -ClassName Win32_ComputerSystem).NumberOfLogicalProcessors

# Registry path for system-wide environment variables
$regPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment"

# List of variables to set
$varsToSet = @("BLIS_NUM_THREADS", "MKL_NUM_THREADS", "OMP_NUM_THREADS")

try {
    Write-Host "Writing system environment variables (Detected Threads: $threads)..." -ForegroundColor Yellow

    # Set the environment variables in the registry
    foreach ($var in $varsToSet) {
        Set-ItemProperty -Path $regPath -Name $var -Value $threads -Type String -Force
    }

    Write-Host "Verifying registry writes..." -ForegroundColor Yellow
    $allVerified = $true

    # Confirm and verify each value was written
    foreach ($var in $varsToSet) {
        $writtenValue = (Get-ItemProperty -Path $regPath -Name $var -ErrorAction Stop).$var
        if ($writtenValue -eq $threads.ToString()) {
            Write-Host "$var = $writtenValue" -ForegroundColor Green
        } else {
            Write-Warning "$var read back as '$writtenValue' instead of '$threads'."
            $allVerified = $false
        }
    }

    if ($allVerified) {
        Write-Host "All registry keys were successfully written and verified!" -ForegroundColor Cyan
    }
}
catch {
    Write-Error "An error occurred while writing to the registry: $_"
}

Write-Host ""
Read-Host -Prompt "Press Enter to exit"