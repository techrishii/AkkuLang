#!/usr/bin/env bash

set -e

APP_NAME="AkkuLang"
FILE_NAME="akku"
INSTALL_DIR="/usr/local/bin"

DOWNLOAD_URL="https://raw.githubusercontent.com/techrishii/AkkuLang/main/linux/main"

echo ""
echo "=================================="
echo "         AKKULANG INSTALLER"
echo "=================================="
echo ""

TEMP_FILE="$(mktemp)"
trap 'rm -f "$TEMP_FILE"' EXIT

try_install() {
    echo "[+] Downloading AkkuLang..."

    curl -fL "$DOWNLOAD_URL" -o "$TEMP_FILE"

    if [ ! -s "$TEMP_FILE" ]; then
        echo "[ERROR] Download failed or file is empty."
        exit 1
    fi

    echo "[+] Installing AkkuLang..."

    sudo install -m 755 "$TEMP_FILE" "$INSTALL_DIR/$FILE_NAME"

    echo ""
    echo "=================================="
    echo "       INSTALLATION COMPLETE"
    echo "=================================="
    echo ""

    echo "Executable: $INSTALL_DIR/$FILE_NAME"
    echo "Run AkkuLang using: akku"
}

try_install
