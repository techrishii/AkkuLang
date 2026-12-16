$ErrorActionPreference = "Stop"

# ==========================================
#             AKKULANG INSTALLER
# ==========================================

$InstallDir = Join-Path $env:USERPROFILE "AkkuLang"
$FileName = "akku.exe"

$DownloadUrl = "https://raw.githubusercontent.com/techrishii/AkkuLang/main/windows/main.exe"

$Destination = Join-Path $InstallDir $FileName

Write-Host ""
Write-Host "==================================" -ForegroundColor Cyan
Write-Host "         AKKULANG INSTALLER"
Write-Host "==================================" -ForegroundColor Cyan
Write-Host ""

try {

    # 1. Create installation directory
    if (!(Test-Path $InstallDir)) {
        Write-Host "[+] Creating AkkuLang directory..." -ForegroundColor Yellow
        New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null
    }

    # 2. Download executable
    Write-Host "[+] Downloading AkkuLang..." -ForegroundColor Yellow

    Invoke-WebRequest `
        -Uri $DownloadUrl `
        -OutFile $Destination `
        -UseBasicParsing

    # 3. Verify download
    if (!(Test-Path $Destination) -or (Get-Item $Destination).Length -eq 0) {
        throw "Download failed or executable is empty."
    }

    Write-Host "[+] Download completed successfully." -ForegroundColor Green

    # 4. Add installation directory to USER PATH
    $UserPath = [Environment]::GetEnvironmentVariable("Path", "User")

    $PathEntries = @($UserPath -split ";" | Where-Object { $_ })

    $AlreadyExists = $PathEntries | Where-Object {
        $_.TrimEnd("\") -ieq $InstallDir.TrimEnd("\")
    }

    if (!$AlreadyExists) {

        $NewPath = if ($UserPath) {
            "$UserPath;$InstallDir"
        }
        else {
            $InstallDir
        }

        [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")

        Write-Host "[+] Added AkkuLang to user PATH." -ForegroundColor Green
    }
    else {
        Write-Host "[+] AkkuLang is already in PATH." -ForegroundColor Green
    }

    # 5. Update current PowerShell session PATH
    if ($env:Path -notlike "*$InstallDir*") {
        $env:Path += ";$InstallDir"
    }

    # 6. Installation complete
    Write-Host ""
    Write-Host "==================================" -ForegroundColor Green
    Write-Host "       INSTALLATION COMPLETE"
    Write-Host "==================================" -ForegroundColor Green

    Write-Host ""
    Write-Host "Installation Directory: $InstallDir"
    Write-Host "Executable: $Destination"

    Write-Host ""
    Write-Host "You can now run AkkuLang using:"
    Write-Host "main.exe" -ForegroundColor Cyan

    Write-Host ""
}
catch {

    Write-Host ""
    Write-Host "[ERROR] Installation failed: $_" -ForegroundColor Red
    Write-Host ""

    exit 1
}
