$ErrorActionPreference = "Stop"

# Configuration
$InstallDir = "C:\Program Files\AkkuLang"
$FileName = "main.exe"

$DownloadUrl = "https://raw.githubusercontent.com/techrishii/AkkuLang/main/main.exe"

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

    # 2. Download main.exe
    Write-Host "[+] Downloading main.exe..."

    Invoke-WebRequest -Uri $DownloadUrl -OutFile $Destination

    # 3. Verify downloaded file
    if (!(Test-Path $Destination) -or (Get-Item $Destination).Length -eq 0) {
        throw "Download failed or file is empty."
    }

    Write-Host "[+] Download successful!" -ForegroundColor Green

    # 4. Add AkkuLang directory to system PATH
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
    else {
        Write-Host "[+] AkkuLang already exists in system PATH." -ForegroundColor Yellow
    }

    # 5. Installation complete
    Write-Host "`n==================================" -ForegroundColor Green
    Write-Host "       INSTALLATION COMPLETE"
    Write-Host "==================================" -ForegroundColor Green

    Write-Host "`nExecutable Location: $Destination"
    Write-Host "Installation Directory: $InstallDir"
    Write-Host "`nYou can now run main.exe from any terminal."
    Write-Host "Restart your terminal to apply PATH changes."
}
catch {
    Write-Host "`n[ERROR] Installation failed: $_" -ForegroundColor Red
    exit 1
}