# Serveurs Web - Étudiant B

## Description

Ce dossier contient les fichiers pour configurer les deux serveurs web backends.

| VM | Serveur | Port | IP |
|----|---------|------|-----|
| vm-web1 | Apache2 | 8080 | 192.168.56.30 |
| vm-web2 | Nginx | 8081 | 192.168.56.31 |

## Fichiers

| Fichier | Description |
|---------|-------------|
| `apache_config.sh` | Script de configuration automatique |
| `page_serveur1.html` | Page HTML pour vm-web1 (Apache, rouge) |
| `page_serveur2.html` | Page HTML pour vm-web2 (Nginx, vert) |

## Installation

### Sur vm-web1 (Apache2)

```bash
# Copier et exécuter le script
scp apache_config.sh etudiant@192.168.56.30:/tmp/
ssh etudiant@192.168.56.30
sudo bash /tmp/apache_config.sh

# Ou manuellement :
sudo apt install apache2
sudo sed -i 's/Listen 80/Listen 8080/' /etc/apache2/ports.conf
sudo cp page_serveur1.html /var/www/html/index.html
sudo systemctl restart apache2
```

### Sur vm-web2 (Nginx)

```bash
# Copier et exécuter le script
scp apache_config.sh etudiant@192.168.56.31:/tmp/
ssh etudiant@192.168.56.31
sudo bash /tmp/apache_config.sh

# Ou manuellement :
sudo apt install nginx
# Modifier /etc/nginx/sites-available/default : listen 8081
sudo cp page_serveur2.html /var/www/html/index.html
sudo systemctl restart nginx
```

## Tests

```bash
# Test Serveur 1 (Apache)
curl http://192.168.56.30:8080
curl -I http://192.168.56.30:8080    # En-têtes (Server: Apache)

# Test Serveur 2 (Nginx)
curl http://192.168.56.31:8081
curl -I http://192.168.56.31:8081    # En-têtes (Server: nginx)
```

## Dépannage

```bash
# Vérifier les ports en écoute
ss -tlnp | grep -E "8080|8081"

# Logs Apache
sudo tail -f /var/log/apache2/error.log

# Logs Nginx
sudo tail -f /var/log/nginx/error.log

# Valider config Nginx
sudo nginx -t

# Valider config Apache
sudo apache2ctl configtest
```
