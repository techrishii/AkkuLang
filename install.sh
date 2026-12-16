#!/usr/bin/env bash

set -e

# Configuration
APP_NAME="AkkuLang"
FILE_NAME="main"
DOWNLOAD_URL="https://raw.githubusercontent.com/techrishii/AkkuLang/main/main.exe"

OS="$(uname -s)"

echo ""
echo "=================================="
echo "         AKKULANG INSTALLER"
echo "=================================="
echo ""

# 1. Detect operating system
case "$OS" in
    Linux*)
        INSTALL_DIR="/usr/local/bin"
        ;;
    Darwin*)
        INSTALL_DIR="/usr/local/bin"
        ;;
    *)
        echo "[ERROR] Unsupported operating system."
        exit 1
        ;;
esac

# 2. Check permissions
if [ ! -w "$INSTALL_DIR" ]; then
    echo "[+] Administrator permission required."
    SUDO="sudo"
else
    SUDO=""
fi

# 3. Create installation directory
echo "[+] Preparing installation directory..."

$SUDO mkdir -p "$INSTALL_DIR"

# 4. Download executable
echo "[+] Downloading AkkuLang..."

TEMP_FILE="$(mktemp)"

trap 'rm -f "$TEMP_FILE"' EXIT

curl -fL "$DOWNLOAD_URL" -o "$TEMP_FILE"

# 5. Verify downloaded file
if [ ! -s "$TEMP_FILE" ]; then
    echo "[ERROR] Download failed or file is empty."
    exit 1
fi

# 6. Install executable
echo "[+] Installing AkkuLang..."

$SUDO install -m 755 "$TEMP_FILE" "$INSTALL_DIR/$FILE_NAME"

# 7. Installation complete
echo ""
echo "=================================="
echo "       INSTALLATION COMPLETE"
echo "=================================="
echo ""

echo "Executable Location: $INSTALL_DIR/$FILE_NAME"

echo ""
echo "Run AkkuLang using:"
echo "akku"
echo ""
echo "Installation completed successfully!"