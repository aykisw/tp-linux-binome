# Load Balancer Nginx - Étudiant B

## Description

Ce dossier contient les fichiers pour configurer le **Load Balancer Nginx** sur vm-lb (192.168.56.40).

Le Load Balancer distribue les requêtes HTTP entrantes entre deux backends :
- **vm-web1** (Apache2 - 192.168.56.30:8080)
- **vm-web2** (Nginx - 192.168.56.31:8081)

## Fichiers

| Fichier | Description |
|---------|-------------|
| `nginx_lb.conf` | Configuration Nginx Load Balancer commentée |
| `install_lb.sh` | Script d'installation automatique |

## Installation rapide

```bash
# Copier les fichiers sur vm-lb
scp -r . etudiant@192.168.56.40:/tmp/lb_config/

# Se connecter et exécuter le script
ssh etudiant@192.168.56.40
sudo bash /tmp/lb_config/install_lb.sh
```

## Installation manuelle

```bash
# 1. Installer Nginx
sudo apt install nginx

# 2. Désactiver le site par défaut
sudo rm /etc/nginx/sites-enabled/default

# 3. Installer la config LB
sudo cp nginx_lb.conf /etc/nginx/conf.d/load_balancer.conf

# 4. Valider et redémarrer
sudo nginx -t
sudo systemctl restart nginx
```

## Tests

```bash
# Test d'accessibilité
curl http://192.168.56.40/

# Test de répartition round-robin
for i in $(seq 1 10); do
    curl -s http://192.168.56.40/ | grep -o 'Serveur Web [0-9]*'
done

# Test haute disponibilité
# Sur vm-web1 : sudo systemctl stop apache2
# Puis vérifier que toutes les requêtes vont vers Serveur 2
for i in $(seq 1 5); do
    curl -s http://192.168.56.40/ | grep -o 'Serveur Web [0-9]*'
done

# Statut des backends (page de monitoring)
curl http://192.168.56.40/nginx_status
```

## Architecture

```
Client HTTP
    │
    │ GET http://192.168.56.40/
    ▼
[vm-lb Nginx :80]
    │
    │ upstream web_backends (round-robin)
    │
    ├── Requête 1 → [vm-web1 Apache :8080]
    ├── Requête 2 → [vm-web2 Nginx :8081]
    ├── Requête 3 → [vm-web1 Apache :8080]
    └── Requête 4 → [vm-web2 Nginx :8081]
```

## Dépannage

```bash
# Vérifier la configuration Nginx
sudo nginx -t

# Logs d'accès
sudo tail -f /var/log/nginx/lb_access.log

# Logs d'erreur
sudo tail -f /var/log/nginx/lb_error.log

# Tester les backends depuis vm-lb
curl http://192.168.56.30:8080    # vm-web1
curl http://192.168.56.31:8081    # vm-web2

# Erreur 502 Bad Gateway → un backend est inaccessible
```
