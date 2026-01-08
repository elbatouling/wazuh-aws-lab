# Ports & Security Groups (AWS Learner Lab)

## Objectif
Définir les règles réseau minimales (principe du moindre privilège) pour :
- Accéder au dashboard Wazuh.
- Enrôler les agents.
- Laisser les agents communiquer avec le serveur Wazuh. 

## Ports utilisés (rappel)
| Port | Proto | Source -> Destination        | Usage                                       |
|------|-------|------------------------------|---------------------------------------------|
| 22   | TCP   | AdminIP -> EC2 (Linux)       | SSH administration (restreint à l’IP admin) |
| 3389 | TCP   | AdminIP -> EC2 (Win)         | RDP administration (restreint à l’IP admin) |
| 443  | TCP   | AdminIP -> Wazuh Server      | Accès dashboard Wazuh (HTTPS)               | 
| 1514 | TCP   | Clients (SG) -> Wazuh Server | Communication agent -> manager              |
| 1515 | TCP   | Clients (SG) -> Wazuh Server | Enrollment agent (authd)                    |

> Note : Le dashboard Wazuh est souvent en 443, et les agents utilisent 1514/1515 par défaut.  

## Security Groups (proposition)
### SG-WAZUH-SERVER (attaché à EC2-1 Ubuntu Wazuh)
#### Inbound (Entrant)
- TCP 22 depuis `AdminIP/32` (SSH)
- TCP 443 (ou 5601) depuis `AdminIP/32` (Dashboard)
- TCP 1514 depuis `SG-LINUX-CLIENT` et `SG-WINDOWS-CLIENT`
- TCP 1515 depuis `SG-LINUX-CLIENT` et `SG-WINDOWS-CLIENT`

#### Outbound (Sortant)
- Laisser par défaut “All traffic” (si exigé par le lab), ou restreindre au besoin.

### SG-LINUX-CLIENT (attaché à EC2-2 Ubuntu)
#### Inbound
- TCP 22 depuis `AdminIP/32` (SSH)

#### Outbound
- TCP 1514 vers `SG-WAZUH-SERVER`
- TCP 1515 vers `SG-WAZUH-SERVER`
- DNS/HTTPS sortant si installation/mises à jour (selon besoin)

### SG-WINDOWS-CLIENT (attaché à EC2-3 Windows Server)
#### Inbound
- TCP 3389 depuis `AdminIP/32` (RDP)

#### Outbound
- TCP 1514 vers `SG-WAZUH-SERVER`
- TCP 1515 vers `SG-WAZUH-SERVER`
- DNS/HTTPS sortant si installation/mises à jour (selon besoin)

## Bonnes pratiques
- Ne jamais ouvrir SSH (22) ou RDP (3389) à `0.0.0.0/0`.
- Utiliser des sources “Security Group” (SG -> SG) pour 1514/1515 plutôt que des IP, quand c’est possible.
- Documenter tout changement de ports si l’installation Wazuh a été personnalisée.
