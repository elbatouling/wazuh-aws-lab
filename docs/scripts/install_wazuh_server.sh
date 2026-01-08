#!/usr/bin/env bash
set -euo pipefail

# install_wazuh_server.sh
# Usage:
#   sudo bash scripts/install_wazuh_server.sh

if [[ "${EUID}" -ne 0 ]]; then
  echo "Erreur: lancer ce script en root (ex: sudo bash scripts/install_wazuh_server.sh)"
  exit 1
fi

echo "[1/4] Update/Upgrade..."
apt update
apt -y upgrade

echo "[2/4] Download Wazuh install assistant (4.7) ..."
curl -sO https://packages.wazuh.com/4.7/wazuh-install.sh

echo "[3/4] Install Wazuh All-in-One..."
bash wazuh-install.sh -a

echo "[4/4] Check services..."
systemctl status wazuh-manager --no-pager || true
systemctl status wazuh-indexer --no-pager || true
systemctl status wazuh-dashboard --no-pager || true

echo "Installation terminée."
echo "Dashboard attendu en HTTPS sur le port 443 (voir la sortie de l'assistant pour l'URL et le mot de passe admin)."
