#!/usr/bin/env bash
set -euo pipefail

APP_NAME="herrcht_client"
APP_ID="io.github.herrcht.herrcht_client"
INSTALL_DIR="/opt/herrcht-client"
BIN_LINK="/usr/local/bin/herrcht_client"

if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
  echo "Execute como root (ex.: sudo ./uninstall.sh)" >&2
  exit 1
fi

echo "==> Removendo Herrcht Client..."
rm -rf "${INSTALL_DIR}"
rm -f "${BIN_LINK}"
rm -f "/usr/share/applications/${APP_ID}.desktop"
rm -f /usr/share/icons/hicolor/*/apps/${APP_NAME}.png

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database /usr/share/applications || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor || true
fi

echo "Remoção concluída."