# Variables
$opensshPath = "C:Program FilesOpenSSH"
$configFilePath = "C:ProgramDatasshsshd_config"
$backupConfigPath = "C:ProgramDatasshsshd_config.bak"

# 1. Désinstallation des versions conflictuelles

# Désinstaller OpenSSH serveur Windows (fonctionnalité facultative)
Remove-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0 -ErrorAction SilentlyContinue

# Suppression du service sshd s'il existe (clean old)
sc.exe delete sshd | Out-Null

# Attente 10 secondes (ou redémarrage manuel conseillé si échec)
Start-Sleep -Seconds 10

# 2. Installation service SSHD avec bonne version

# Créer le service avec binaire 10.0p2
sc.exe create sshd binPath= ""$opensshPathsshd.exe" -D" start=auto DisplayName= "OpenSSH SSH Server"

# 3. Configuration sécurisée avec algos post-quantiques

# Sauvegarde config existante
if (Test-Path $configFilePath) {
    Copy-Item $configFilePath $backupConfigPath -Force
}

# Écriture d'un sshd_config optimisé
@"
# OpenSSH Server configuration - Sécurisé et post-quantique

AuthorizedKeysFile    .ssh/authorized_keys
Subsystem             sftp sftp-server.exe

# Algorithmes d'échange de clés post-quantiques hybrides activés
KexAlgorithms sntrup761x25519-sha512,sntrup761x25519-sha512@openssh.com,mlkem768x25519-sha256

# Restrictions recommandées
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
ChallengeResponseAuthentication no
UseDNS no
AllowTcpForwarding no
PermitTTY yes
PermitUserEnvironment no
MaxAuthTries 3
MaxSessions 5

# Journalisation de niveau verbose
LogLevel VERBOSE

Match Group administrators
    AuthorizedKeysFile __PROGRAMDATA__/ssh/administrators_authorized_keys
"@ | Set-Content -Encoding ASCII $configFilePath

# 4. Démarrage service

Start-Service sshd

# 5. Vérifications

Write-Output "Service sshd status:"
Get-Service sshd | Select-Object Name, Status, StartType

Write-Output "Version sshd:"
& "$opensshPathsshd.exe" -V

Write-Output "Test connexion ssh localhost (mode verbeux) :"
ssh -vvv localhost | Out-String | Select-String "OpenSSH_for_Windows_10.0p2","KEX algorithms"
