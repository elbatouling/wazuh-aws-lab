<# 
enroll_windows_agent.ps1

Usage (PowerShell en admin sur le Windows Server EC2-3):

1) Depuis le dashboard: Agents management -> Deploy new agent (Windows)
   - Soit tu utilises directement leurs commandes (recommandé).
   - Soit tu télécharges/obtiens un MSI et tu l’installes avec ce script.

2) Exemple:
   .\scripts\enroll_windows_agent.ps1 -MsiPath "C:\Temp\wazuh-agent.msi"

#>

param(
  [Parameter(Mandatory=$false)]
  [string]$MsiPath = ""
)

Write-Host "[1/4] Vérification droits admin..."
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
  throw "Lancer PowerShell en Administrateur."
}

if ($MsiPath -ne "") {
  if (-not (Test-Path $MsiPath)) { throw "MSI introuvable: $MsiPath" }

  Write-Host "[2/4] Installation MSI (silencieuse) ..."
  # Exemple msiexec d’installation d’un MSI. [web:127]
  $logPath = Join-Path $env:TEMP "wazuh-agent-install.log"
  Start-Process -FilePath "msiexec.exe" -ArgumentList "/i `"$MsiPath`" /qn /l*v `"$logPath`"" -Wait
  Write-Host "Log MSI: $logPath"
} else {
  Write-Host "[2/4] MSI non fourni."
  Write-Host "Conseil: exécuter plutôt les commandes 'Deploy new agent' copiées depuis le dashboard Wazuh."
}

Write-Host "[3/4] Localisation répertoires agent (indicatif)..."
# Wazuh documente que le dossier d’installation peut être sous Program Files (x86) ou Program Files selon l’architecture. [web:130]
$paths = @(
  "C:\Program Files (x86)\ossec-agent",
  "C:\Program Files\ossec-agent"
)
$found = $paths | Where-Object { Test-Path $_ }
if ($found.Count -gt 0) {
  Write-Host "Dossier(s) trouvé(s):"
  $found | ForEach-Object { Write-Host " - $_" }
  Write-Host "Fichier de config à vérifier/adapter selon la méthode d’enrôlement: ossec.conf (dans ce dossier)."
} else {
  Write-Host "Aucun dossier ossec-agent détecté. Vérifie si l’agent est installé."
}

Write-Host "[4/4] Redémarrage du service Wazuh (si présent)..."
# Ton rapport demande que le service Wazuh Agent soit en exécution. [file:16]
$svc = Get-Service | Where-Object { $_.DisplayName -like "*Wazuh*" -or $_.Name -like "*wazuh*" } | Select-Object -First 1
if ($null -ne $svc) {
  Write-Host "Service détecté: $($svc.Name) / $($svc.DisplayName)"
  Restart-Service -Name $svc.Name -Force
  Start-Sleep -Seconds 2
  Get-Service -Name $svc.Name
} else {
  Write-Host "Service Wazuh non détecté. Si tu as utilisé les commandes du dashboard, vérifie l’installation."
}

Write-Host "Terminé. Vérifier dans le dashboard que l’agent Windows apparaît et devient Active."
