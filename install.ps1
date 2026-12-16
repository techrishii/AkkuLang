$ErrorActionPreference = "Stop"
# Check Administrator privileges
$IsAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)

if (!$IsAdmin) {
    Write-Host "[!] Administrator privileges required." -ForegroundColor Yellow
    Write-Host "[+] Restarting installer as Administrator..."

    Start-Process powershell.exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`""
    exit
}
# Configuration
$InstallDir = "C:\Program Files\AkkuLang"
$FileName = "main.exe"

$DownloadUrl = "https://raw.githubusercontent.com/techrishii/AkkuLang/main/windows/main.exe"

$Destination = Join-Path $InstallDir $FileName

Write-Host "`n==================================" -ForegroundColor Cyan
Write-Host "         AKKULANG INSTALLER"
Write-Host "==================================`n" -ForegroundColor Cyan

try {
    # 1. Create installation directory
    if (!(Test-Path $InstallDir)) {
        Write-Host "[+] Creating AkkuLang directory..."
        New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
    }

    # 2. Download executable
    Write-Host "[+] Downloading AkkuLang..."

    Invoke-WebRequest -Uri $DownloadUrl -OutFile $Destination

    # 3. Verify download
    if (!(Test-Path $Destination) -or (Get-Item $Destination).Length -eq 0) {
        throw "Download failed or file is empty."
    }

    # 4. Add to system PATH
    $SystemPath = [Environment]::GetEnvironmentVariable("Path", "Machine")

    $PathEntries = @($SystemPath -split ";" | Where-Object { $_ })

    $AlreadyExists = $PathEntries | Where-Object {
        $_.TrimEnd("\") -ieq $InstallDir.TrimEnd("\")
    }

    if (!$AlreadyExists) {
        $NewPath = if ($SystemPath) {
            "$SystemPath;$InstallDir"
        } else {
            $InstallDir
        }

        [Environment]::SetEnvironmentVariable("Path", $NewPath, "Machine")
        Write-Host "[+] Added AkkuLang to system PATH." -ForegroundColor Green
    }

    Write-Host "`n==================================" -ForegroundColor Green
    Write-Host "       INSTALLATION COMPLETE"
    Write-Host "==================================" -ForegroundColor Green

    Write-Host "`nExecutable: $Destination"
    Write-Host "Restart terminal to apply PATH changes."
}
catch {
    Write-Host "`n[ERROR] Installation failed: $_" -ForegroundColor Red
    exit 1
}
