#!/usr/bin/env bash
set -euo pipefail

APP_NAME="herrcht_client"
APP_ID="io.github.herrcht.herrcht_client"
INSTALL_DIR="/opt/herrcht-client"
BIN_LINK="/usr/local/bin/herrcht_client"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
  echo "Execute como root (ex.: sudo ./install.sh)" >&2
  exit 1
fi

if [[ ! -f "${SCRIPT_DIR}/${APP_NAME}" ]]; then
  echo "Erro: binário '${APP_NAME}' não encontrado em ${SCRIPT_DIR}." >&2
  exit 1
fi

echo "==> Removendo instalação anterior (se existir)..."
rm -rf "${INSTALL_DIR}"
rm -f "${BIN_LINK}"
rm -f "/usr/share/applications/${APP_ID}.desktop"
rm -f /usr/share/icons/hicolor/*/apps/${APP_NAME}.png

echo "==> Instalando arquivos em ${INSTALL_DIR}..."
mkdir -p "${INSTALL_DIR}"
cp -a "${SCRIPT_DIR}/data" "${INSTALL_DIR}/"
cp -a "${SCRIPT_DIR}/lib" "${INSTALL_DIR}/"
install -m 0755 "${SCRIPT_DIR}/${APP_NAME}" "${INSTALL_DIR}/${APP_NAME}"

# Link simbólico para execução via terminal
ln -s "${INSTALL_DIR}/${APP_NAME}" "${BIN_LINK}"

echo "==> Instalando ícones (hicolor)..."
ICON_SRC_DIR=""
if [[ -d "${SCRIPT_DIR}/share/icons/hicolor" ]]; then
  ICON_SRC_DIR="${SCRIPT_DIR}/share/icons/hicolor"
elif [[ -d "${SCRIPT_DIR}/icons" ]]; then
  ICON_SRC_DIR="${SCRIPT_DIR}/icons"
fi

if [[ -n "${ICON_SRC_DIR}" ]]; then
  for size in 64 128 256 512; do
    src_icon=""
    if [[ -f "${ICON_SRC_DIR}/${size}x${size}/apps/${APP_NAME}.png" ]]; then
      src_icon="${ICON_SRC_DIR}/${size}x${size}/apps/${APP_NAME}.png"
    elif [[ -f "${ICON_SRC_DIR}/herrcht-client-${size}.png" ]]; then
      src_icon="${ICON_SRC_DIR}/herrcht-client-${size}.png"
    fi

    if [[ -n "${src_icon}" ]]; then
      install -d "/usr/share/icons/hicolor/${size}x${size}/apps"
      install -m 0644 "${src_icon}" "/usr/share/icons/hicolor/${size}x${size}/apps/${APP_NAME}.png"
    fi
  done
fi

echo "==> Instalando atalho .desktop..."
DESKTOP_SRC=""
if [[ -f "${SCRIPT_DIR}/share/applications/${APP_ID}.desktop" ]]; then
  DESKTOP_SRC="${SCRIPT_DIR}/share/applications/${APP_ID}.desktop"
elif [[ -f "${SCRIPT_DIR}/${APP_ID}.desktop" ]]; then
  DESKTOP_SRC="${SCRIPT_DIR}/${APP_ID}.desktop"
fi

if [[ -n "${DESKTOP_SRC}" ]]; then
  install -d /usr/share/applications
  install -m 0644 "${DESKTOP_SRC}" "/usr/share/applications/${APP_ID}.desktop"
fi

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database /usr/share/applications || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor || true
fi

echo "Instalação concluída em ${INSTALL_DIR}."