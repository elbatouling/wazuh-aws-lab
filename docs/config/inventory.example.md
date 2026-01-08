# Inventory (example) — Wazuh AWS Lab

## Conventions
- Ne pas stocker : clés AWS, fichiers .pem, mots de passe, tokens.
- Remplacer les valeurs réelles par des exemples si le dépôt est public.

## Admin workstation
- Admin public IP  : X.X.X.X/32

## Instances
### EC2-1 — Wazuh Server (All-in-One)
- Name tag : wazuh-server
- OS : Ubuntu 22.04 LTS
- Instance type  : t3.large
- VPC/Subnet : vpc-xxxx, subnet-xxxx
- Private IP : 10.0.0.10 
- Public IP/DNS : <PUBLIC_IP>
- Security Group : SG-WAZUH-SERVER
- Dashboard URL : https://<PUBLIC_IP_OR_DNS>:443
- Ports exposés : 22 (admin), 443 (dashboard), 1514/1515 (agents)

### EC2-2 — Linux Client
- Name tag : linux-client
- OS : Ubuntu 22.04 LTS
- Instance type  : t3.micro
- Private IP : 10.0.0.20 (exemple)
- Security Group : SG-LINUX-CLIENT
- Agent Wazuh : installé / enrôlé (oui/non)
- Agent name (dans Wazuh) : linux-client 

### EC2-3 — Windows Client
- Name tag : windows-client
- OS : Windows Server
- Instance type  : t3.medium
- Private IP : 10.0.0.30 (exemple)
- Security Group : SG-WINDOWS-CLIENT
- Agent Wazuh : installé / enrôlé (oui/non)
- Sysmon : activé (oui/non)
- Agent name (dans Wazuh) : windows-client 

## Réseau (résumé)
- Les 3 instances sont dans le même VPC/Subnet (si applicable).
- Le serveur Wazuh est accessible en HTTPS (443 ).
- Les agents communiquent/enrôlent via 1514/1515 (TCP).
