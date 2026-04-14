# FTP vsftpd - Étudiant A

## Description

Ce dossier contient les fichiers de configuration pour le serveur **FTP vsftpd** sur vm-services-a (192.168.56.10).

## Fichiers

| Fichier | Description |
|---------|-------------|
| `vsftpd.conf` | Configuration complète vsftpd commentée |
| `users.txt` | Référence des utilisateurs à créer |
| `install_ftp.sh` | Script d'installation automatique |

## Installation rapide

```bash
# Copier les fichiers sur le serveur
scp -r . etudiant@192.168.56.10:/tmp/ftp_config/

# Se connecter et exécuter le script
ssh etudiant@192.168.56.10
sudo bash /tmp/ftp_config/install_ftp.sh
```

## Tests

```bash
# Depuis une autre VM (ex: vm-bastion)
ftp 192.168.56.10

# Entrer : ftpuser1 / ftp123
# Puis : ls, cd uploads, put/get

# Test non-interactif
ftp -n 192.168.56.10 << 'EOF'
user ftpuser1 ftp123
ls
cd uploads
put /tmp/test.txt
bye
EOF
```

## Points importants du TP

- **Accès anonyme désactivé** : `anonymous_enable=NO`
- **Chroot activé** : les utilisateurs ne peuvent pas sortir de leur home
- **Mode passif** : ports 40000-41000 pour les transferts de données
- **FTP en clair** : ⚠️ Ne pas utiliser en production, préférer SFTP

## Dépannage

```bash
# Logs vsftpd
sudo tail -f /var/log/vsftpd.log

# Statut du service
sudo systemctl status vsftpd

# Vérifier que vsftpd écoute
ss -tlnp | grep :21
```
