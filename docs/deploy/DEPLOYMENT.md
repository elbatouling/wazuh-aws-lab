# DEPLOYMENT.md — Déploiement du lab Wazuh SIEM/EDR sur AWS Learner Lab 

## Objectif
Déployer une plateforme Wazuh (SIEM/EDR) sur AWS Learner Lab :
- 1 serveur Wazuh All-in-One (manager + indexer + dashboard) sur Ubuntu
- 1 client Linux Ubuntu (agent Wazuh)
- 1 client Windows Server (agent Wazuh, Sysmon optionnel)
Puis générer des événements et les analyser via le dashboard (Security events + Threat hunting).

---

## 1) Prérequis
- AWS Learner Lab (droits de création EC2/VPC/Security Groups). 
- 3 instances EC2 dans le même VPC et le même subnet (recommandé).
- OS :
  - Serveur : Ubuntu 22.04 LTS
  - Client Linux : Ubuntu 22.04 LTS
  - Client Windows : Windows Server
- IP publique d’administration (AdminIP) pour restreindre SSH/RDP.
- Les ports Wazuh nécessaires côté agents : 1514/TCP (communication) et 1515/TCP (enrollment). [web:61]

> Règles détaillées : `config/ports-and-security-groups.md`

---

## 2) Création des instances EC2 (AWS)
Créer 3 instances :
- EC2-1 (Serveur Wazuh) : Ubuntu 22.04 LTS, type conseillé `t3.large`, stockage ~30 GB.
- EC2-2 (Client Linux) : Ubuntu 22.04 LTS (ex: `t3.micro`).
- EC2-3 (Client Windows) : Windows Server.

---

## 3) Security Groups (principe du moindre privilège)
### 3.1 SG du serveur Wazuh (EC2-1)
Inbound :
- TCP 22 depuis `AdminIP/32` (SSH admin)
- TCP 443 depuis `AdminIP/32` (Dashboard Wazuh HTTPS) [web:67]
- TCP 1514 depuis les SG des clients (Linux + Windows)
- TCP 1515 depuis les SG des clients (Linux + Windows)

### 3.2 SG du client Linux (EC2-2)
Inbound :
- TCP 22 depuis `AdminIP/32`

### 3.3 SG du client Windows (EC2-3)
Inbound :
- TCP 3389 depuis `AdminIP/32`

---

## 4) Installation Wazuh All-in-One (EC2-1 Ubuntu)
Se connecter en SSH sur EC2-1 puis exécuter :

```bash
sudo apt update
sudo apt -y upgrade

curl -sO https://packages.wazuh.com/4.7/wazuh-install.sh
sudo bash wazuh-install.sh -a

sudo systemctl status wazuh-manager
sudo systemctl status wazuh-indexer
sudo systemctl status wazuh-dashboard
