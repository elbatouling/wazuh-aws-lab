# Sécurité des endpoints & supervision SIEM (Wazuh) — AWS Learner Lab

> Projet : déploiement d’une plateforme Wazuh (SIEM/EDR) sur AWS, enrôlement d’agents Linux & Windows, génération d’événements et analyse (threat hunting).

## Informations
- **Étudiant(e)** : Hnagnag Elbatoul
- **Encadrant** : Prof. Azeddine KHIAT
- **Filière** : CCN II
- **Année universitaire** : 2025/2026
- **Établissement** : ENSET MOHAMMEDIA

## Liens importants
- **Rapport PDF** : `docs/rapport/rapportVCC_Projet.pdf`
- **Dépôt GitHub** : [wazuh-aws-lab](https://github.com/elbatouling/wazuh-aws-lab)

## Résumé
Ce projet met en place une architecture de supervision de sécurité basée sur Wazuh, combinant SIEM (collecte/corrélation/visualisation) et EDR (visibilité endpoint).
Le lab est réalisé sur AWS et démontre la centralisation d’événements Linux/Windows, la détection d’alertes, puis l’analyse via le dashboard.

## Objectifs
- Déployer Wazuh All-in-One (manager/indexer/dashboard) sur une instance Ubuntu.
- Enrôler un client Linux Ubuntu et un client Windows Server via agents Wazuh.
- Configurer réseau / ports nécessaires (dashboard + communication/enrollment agents).
- Générer des scénarios d’événements (SSH failed, sudo, FIM, Windows 4625, etc.).
- Réaliser des requêtes simples de threat hunting et fournir des preuves (captures).

## Architecture du lab
### Composants
- EC2-1 : Ubuntu — Wazuh All-in-One (manager/indexer/dashboard)
- EC2-2 : Ubuntu — Client Linux + agent Wazuh
- EC2-3 : Windows Server — Client Windows + agent Wazuh (+ Sysmon optionnel)

### Schéma
- Diagramme : `docs/diagrammes/vpc-architecture.png`

### Ports & flux
Voir `config/ports-and-security-groups.md`.

## Prérequis
- Compte AWS Learner Lab + droits de création EC2/VPC/Security Groups.
- 3 instances (Ubuntu server, Ubuntu client, Windows Server).
- Accès admin (SSH/RDP) restreint à l’IP de l’administrateur.
- Git installé (optionnel si upload via interface web GitHub).

## Installation (serveur Wazuh)
> Détails et commandes : `scripts/install_wazuh_server.sh`

Étapes :
1. Mettre à jour la machine Ubuntu.
2. Télécharger et exécuter le script d’installation Wazuh All-in-One.
3. Vérifier que les services Wazuh (manager/indexer/dashboard) sont actifs.
4. Récupérer l’URL du dashboard + identifiants admin (si générés).

## Enrôlement des agents
### Agent Linux (Ubuntu)
> Guide : `scripts/enroll_linux_agent.sh`
- Enrôler via le dashboard (Deploy new agent) ou via commandes fournies.
- Vérifier le statut “Active” dans la liste des agents.

### Agent Windows (Windows Server)
> Guide : `scripts/enroll_windows_agent.ps1`
- Installer l’agent Wazuh.
- Vérifier que le service “Wazuh Agent” est en exécution.
- (Optionnel) Installer Sysmon pour enrichir la télémétrie EDR.

## Scénarios de génération d’événements & détection
### Linux
- Tentatives SSH échouées (bruteforce simulé).
- Élévation de privilèges (ex: `sudo su`).
- Modification de fichier sensible (FIM).

### Windows
- Échecs de login (event 4625).
- Création d’un utilisateur local + ajout au groupe Administrateurs.

## Threat hunting (exemples)
- Requête 1 : échecs SSH Linux (IP source, fréquence, agent).
- Requête 2 : Windows Failed logon 4625 (compte, machine, horaire).
- Requête 3 : user created / group changed (suivi IAM/PAM).

## Preuves (captures)
Les captures sont dans `docs/screenshots/` :
- `01-dashboard-login.png` : connexion dashboard
- `02-agents-active.png` : agents enrôlés (Active)
- `03-alert-ssh-failed.png` : alertes SSH failed
- `04-windows-4625.png` : événements Windows 4625
- `05-threat-hunting.png` : résultats hunting

## Déploiement / Reproductibilité
Voir `deploy/DEPLOYMENT.md` pour une procédure “de zéro à la démo” :
- Création EC2 + Security Groups
- Installation Wazuh
- Enrôlement agents
- Exécution scénarios + validation dans dashboard

## Structure du dépôt
- `README.md` : documentation principale
- `docs/` : rapport, diagrammes, captures
- `scripts/` : commandes / scripts d’installation et d’enrôlement
- `config/` : ports, security groups, inventaire d’exemple
- `deploy/` : procédure de déploiement


