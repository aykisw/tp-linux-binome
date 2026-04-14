# Bastion SSH - Étudiant A

## Description

Ce dossier contient les fichiers de configuration pour le **Bastion SSH** (vm-bastion : 192.168.56.5).

Le bastion est le point d'entrée unique et sécurisé vers le réseau interne. Toutes les connexions SSH vers les autres VMs passent par lui.

## Fichiers

| Fichier | Description |
|---------|-------------|
| `bastion_config.sh` | Script d'installation et configuration automatique |
| `sshd_config` | Fichier de configuration SSH avec commentaires |

## Installation rapide

```bash
# 1. Copier les fichiers sur vm-bastion
scp bastion_config.sh etudiant@192.168.56.5:/tmp/
scp sshd_config etudiant@192.168.56.5:/tmp/

# 2. Se connecter et exécuter le script
ssh etudiant@192.168.56.5
sudo bash /tmp/bastion_config.sh

# 3. Avant de couper l'auth par mot de passe, déployer votre clé
ssh-copy-id -i ~/.ssh/tp_linux_key.pub etudiant@192.168.56.5
```

## Étapes manuelles

### 1. Générer la clé SSH (sur machine hôte)

```bash
ssh-keygen -t rsa -b 4096 -C "tp-linux-bastion" -f ~/.ssh/tp_linux_key
```

### 2. Déployer la clé publique

```bash
ssh-copy-id -i ~/.ssh/tp_linux_key.pub etudiant@192.168.56.5
```

### 3. Tester la connexion par clé

```bash
ssh -i ~/.ssh/tp_linux_key etudiant@192.168.56.5
```

### 4. Appliquer le hardening SSH

```bash
sudo cp /tmp/sshd_config /etc/ssh/sshd_config
sudo sshd -t          # Vérifier la syntaxe
sudo systemctl restart ssh
```

### 5. Vérifier que le mot de passe est bien refusé

```bash
ssh etudiant@192.168.56.5   # Sans clé → doit échouer
```

## Configuration Jump SSH

Ajouter dans `~/.ssh/config` sur la machine hôte :

```
Host bastion
    HostName 192.168.56.5
    User etudiant
    IdentityFile ~/.ssh/tp_linux_key

Host services-a
    HostName 192.168.56.10
    User etudiant
    IdentityFile ~/.ssh/tp_linux_key
    ProxyJump bastion

Host web1
    HostName 192.168.56.30
    User etudiant
    IdentityFile ~/.ssh/tp_linux_key
    ProxyJump bastion
```

## Dépannage rapide

```bash
# Voir les logs SSH
sudo tail -f /var/log/auth.log

# Tester la config SSH
sudo sshd -t

# Statut du service
sudo systemctl status ssh
```
