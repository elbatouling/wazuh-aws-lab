#!/usr/bin/env bash
set -euo pipefail

# enroll_linux_agent.sh
# Objectif: exécuter les commandes "Deploy new agent" copiées depuis le dashboard Wazuh sur la machine Linux.
#
# Usage (sur le client Linux EC2-2):
#   1) Dans le dashboard Wazuh: Agents management -> Deploy new agent (Linux) et copier les commandes.
#   2) Coller ces commandes dans un fichier, ex:
#        nano /tmp/wazuh_agent_cmds.sh
#      puis rendre exécutable:
#        chmod +x /tmp/wazuh_agent_cmds.sh
#   3) Lancer:
#        sudo bash scripts/enroll_linux_agent.sh /tmp/wazuh_agent_cmds.sh

if [[ "${EUID}" -ne 0 ]]; then
  echo "Erreur: lancer en root (sudo)."
  exit 1
fi

CMDS_FILE="${1:-}"
if [[ -z "${CMDS_FILE}" || ! -f "${CMDS_FILE}" ]]; then
  echo "Usage: sudo bash scripts/enroll_linux_agent.sh /chemin/vers/wazuh_agent_cmds.sh"
  exit 1
fi

echo "[1/2] Exécution des commandes d'installation/enrôlement (provenant du dashboard)..."
bash "${CMDS_FILE}"

echo "[2/2] Redémarrage agent Wazuh..."
# Wazuh indique qu'un redémarrage de l'agent peut être nécessaire après configuration. [web:126]
systemctl restart wazuh-agent 2>/dev/null || service wazuh-agent restart 2>/dev/null || /var/ossec/bin/wazuh-control restart 2>/dev/null || true

echo "Terminé. Vérifier dans le dashboard: Agents management -> Summary, statut Active."
