# OpenSSH-Windows-Clean-Modernizer

Modernisation, désinstallation propre, et sécurisation avancée d'OpenSSH sur Windows pour sysadmins et DevOps souhaitant une instance à jour, fiable, et prête pour le post-quantique.

## Objectif

- Supprimer toutes les variantes d’OpenSSH installées (fonctionnalités Windows, Cygwin/MSYS, WSL/MLS…)
- Installer et enregistrer la dernière version GitHub stable (ex. 10.0p2)
- Sécuriser la configuration serveur (sshd) : Kex post-quantiques, options strictes
- Vérifier, auditer et automatiser le déploiement pour un usage entreprise/pro

## Prérequis

- Windows 10 / 11 (droits admin)
- [OpenSSH version GitHub Win32](https://github.com/PowerShell/Win32-OpenSSH/releases) (décompressé dans `C:\Program Files\OpenSSH`)
- PowerShell 5+ ou supérieur pour l’automatisation

## Étapes détaillées

### 1. Désinstallation des anciennes versions

Supprime toutes les versions conflictuelles qui pourraient polluer le PATH ou lancer un mauvais binaire :

#### a. Fonctionnalité facultative Windows

```
Remove-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
Remove-WindowsCapability -Online -Name OpenSSH.Client~~~~0.0.1.0
```

#### b. Service sshd existant

```
sc.exe delete sshd
# Si la suppression bloque, redémarre Windows et vérifie avec :
Get-Service sshd
```

#### c. Variante Cygwin/MSYS

Sous Cygwin/MSYS :

```
which ssh
which sshd
# rm ou renomme les exécutables Cygwin/MSYS pour éviter tout conflit
```

#### d. Variante WSL/MLS

Désinstalle ou met à jour le SSH dans chaque WSL/MLS via :

```
sudo apt remove openssh-server openssh-client
```

### 2. Création et activation du service OpenSSH 10.0p2 GitHub

Dans une console PowerShell **en admin** :

```
sc.exe create sshd binPath= "\"C:\Program Files\OpenSSH\sshd.exe\" -D" start= auto DisplayName= "OpenSSH SSH Server"
Start-Service sshd
Set-Service sshd -StartupType Automatic
```

### 3. Contrôle des chemins et de la version

```
# Version
ssh -V
& "C:\Program Files\OpenSSH\sshd.exe" -V

# Chemins binaires utilisés
Get-Command ssh | Select-Object Path
Get-WmiObject Win32_Service | Where-Object {$_.Name -eq "sshd"} | Select-Object PathName
```

### 4. Configuration avancée, durcissement et Algorithmes post-quantiques

Dans `C:\ProgramData\ssh\sshd_config` :

```
AuthorizedKeysFile .ssh/authorized_keys
Subsystem           sftp sftp-server.exe

KexAlgorithms sntrup761x25519-sha512,sntrup761x25519-sha512@openssh.com,mlkem768x25519-sha256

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
LogLevel VERBOSE

Match Group administrators
    AuthorizedKeysFile __PROGRAMDATA__/ssh/administrators_authorized_keys
```

Test de la configuration :

```
& "C:\Program Files\OpenSSH\sshd.exe" -t -f "C:\ProgramData\ssh\sshd_config"
Restart-Service sshd
```

### 5. Automatisation avancée (optionnel)

- [x] **Rotation des logs**
- [x] **Firewall script pour n’autoriser que certaines IP sources**
- [x] **Gestion centralisée des clés administrateurs**
- [x] **Backup auto de la configuration**

### 6. Vérification côté client et serveur

```
ssh -vvv localhost
# Vérifier : version 10.0p2 et algos post-quantiques négociés (ex: mlkem768x25519-sha256)
```

---

## Contributions

PR, suggestions ou rapports via Issues bienvenus !  
Pour toute demande d’automatisation ou d’extension (WSL, cloud, etc.), ouvrez un ticket dédié.

---

## Licence

MIT

---
