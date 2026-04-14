# 5 - Guide Étudiant B : Serveurs Web + Load Balancer

**Durée totale estimée : 6-7 heures**

---

# PARTIE 1 : Serveurs Web ⏱️ 3 heures

## Concepts des serveurs web

Un **serveur web** reçoit des requêtes HTTP et renvoie des pages HTML. Dans ce TP, nous utilisons deux serveurs web différents pour simuler des backends distincts :

- **Apache2** : Le serveur web le plus historique, très flexible avec les modules
- **Nginx** : Plus récent, très performant pour les fichiers statiques et comme reverse proxy

---

## 1.1 Installation Apache2 (vm-web1 : 192.168.56.30)

Sur **vm-web1** :

```bash
sudo apt update
sudo apt install -y apache2

# Vérifier l'installation
sudo systemctl status apache2
sudo systemctl enable apache2

# Apache écoute par défaut sur le port 80
# Nous allons le changer pour le port 8080
```

### Changer le port d'écoute Apache

```bash
sudo nano /etc/apache2/ports.conf
```

Modifier :
```
Listen 8080
```

```bash
sudo nano /etc/apache2/sites-available/000-default.conf
```

Modifier :
```
<VirtualHost *:8080>
    ServerAdmin webmaster@tp.local
    DocumentRoot /var/www/html
    ErrorLog ${APACHE_LOG_DIR}/error.log
    CustomLog ${APACHE_LOG_DIR}/access.log combined
</VirtualHost>
```

Redémarrer Apache :
```bash
sudo systemctl restart apache2
sudo systemctl status apache2
```

---

## 1.2 Création de la page HTML pour Serveur 1

```bash
sudo nano /var/www/html/index.html
```

```html
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Serveur Web 1 - Apache</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #e8f4f8;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            margin: 0;
        }
        .container {
            background: white;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
            text-align: center;
            max-width: 600px;
        }
        h1 { color: #c0392b; }
        .badge {
            background: #c0392b;
            color: white;
            padding: 10px 20px;
            border-radius: 5px;
            font-size: 1.2em;
            margin: 20px 0;
            display: inline-block;
        }
        .info { color: #555; margin: 10px 0; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🌐 Serveur Web 1</h1>
        <div class="badge">Apache2</div>
        <p class="info">Adresse IP : <strong>192.168.56.30</strong></p>
        <p class="info">Port : <strong>8080</strong></p>
        <p class="info">TP Linux - Infrastructure en Binôme</p>
        <p class="info">Étudiant B</p>
        <hr>
        <p>Cette page est servie par <strong>Apache2</strong> sur le port 8080.</p>
        <p>Elle fait partie du TP de mise en place d'un load balancer.</p>
    </div>
</body>
</html>
```

Vérifier la page :
```bash
curl http://localhost:8080
# Doit afficher le HTML de la page
```

---

## 1.3 Installation Nginx (vm-web2 : 192.168.56.31)

Sur **vm-web2** :

```bash
sudo apt update
sudo apt install -y nginx

sudo systemctl enable nginx
sudo systemctl start nginx
sudo systemctl status nginx
```

### Changer le port d'écoute Nginx pour 8081

```bash
sudo nano /etc/nginx/sites-available/default
```

Modifier la ligne `listen` :
```nginx
server {
    listen 8081;
    listen [::]:8081;

    server_name _;
    root /var/www/html;
    index index.html index.htm;

    location / {
        try_files $uri $uri/ =404;
    }

    # Logs
    access_log /var/log/nginx/access.log;
    error_log /var/log/nginx/error.log;
}
```

Tester et redémarrer Nginx :
```bash
sudo nginx -t          # Vérifier la syntaxe
sudo systemctl restart nginx
sudo systemctl status nginx
```

---

## 1.4 Création de la page HTML pour Serveur 2

```bash
sudo nano /var/www/html/index.html
```

```html
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Serveur Web 2 - Nginx</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f0f8e8;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            margin: 0;
        }
        .container {
            background: white;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
            text-align: center;
            max-width: 600px;
        }
        h1 { color: #27ae60; }
        .badge {
            background: #27ae60;
            color: white;
            padding: 10px 20px;
            border-radius: 5px;
            font-size: 1.2em;
            margin: 20px 0;
            display: inline-block;
        }
        .info { color: #555; margin: 10px 0; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🌐 Serveur Web 2</h1>
        <div class="badge">Nginx</div>
        <p class="info">Adresse IP : <strong>192.168.56.31</strong></p>
        <p class="info">Port : <strong>8081</strong></p>
        <p class="info">TP Linux - Infrastructure en Binôme</p>
        <p class="info">Étudiant B</p>
        <hr>
        <p>Cette page est servie par <strong>Nginx</strong> sur le port 8081.</p>
        <p>Elle fait partie du TP de mise en place d'un load balancer.</p>
    </div>
</body>
</html>
```

Vérifier la page :
```bash
curl http://localhost:8081
```

---

## 1.5 Tests des serveurs web individuels

Depuis **vm-lb** ou **vm-bastion** :

```bash
# Test Serveur Web 1 (Apache)
curl -s http://192.168.56.30:8080 | grep "<title>"

# Test Serveur Web 2 (Nginx)
curl -s http://192.168.56.31:8081 | grep "<title>"

# Test avec wget
wget -qO- http://192.168.56.30:8080
wget -qO- http://192.168.56.31:8081
```

**Vérifier les logs :**
```bash
# Sur vm-web1 (Apache)
sudo tail -f /var/log/apache2/access.log

# Sur vm-web2 (Nginx)
sudo tail -f /var/log/nginx/access.log
```

---

# PARTIE 2 : Load Balancer ⏱️ 3-4 heures

## Concepts du Load Balancing

Un **load balancer** (répartiteur de charge) distribue les requêtes entrantes entre plusieurs serveurs backends. Avantages :

- **Haute disponibilité** : Si un serveur tombe, les autres prennent le relais
- **Performance** : Répartition du trafic pour éviter la surcharge
- **Scalabilité** : Ajout facile de nouveaux backends

**Algorithmes de répartition :**
- **Round-Robin** (défaut) : Requêtes distribuées à tour de rôle
- **Least Connections** : Envoi vers le serveur avec le moins de connexions actives
- **IP Hash** : Même client → même serveur (sessions persistantes)

---

## 2.1 Installation Nginx comme Load Balancer

Sur **vm-lb** (192.168.56.40) :

```bash
sudo apt update
sudo apt install -y nginx

sudo systemctl enable nginx
sudo systemctl start nginx
sudo systemctl status nginx
```

---

## 2.2 Configuration du Load Balancer Nginx

```bash
# Sauvegarder la config par défaut
sudo cp /etc/nginx/nginx.conf /etc/nginx/nginx.conf.bak

# Créer la config du load balancer
sudo nano /etc/nginx/conf.d/load_balancer.conf
```

```nginx
# Définition du groupe de backends (upstream)
upstream web_backends {
    # Méthode round-robin (par défaut, pas besoin de la préciser)
    server 192.168.56.30:8080 weight=1;    # vm-web1 - Apache
    server 192.168.56.31:8081 weight=1;    # vm-web2 - Nginx

    # Health check passif : retirer un backend si x erreurs
    # (nécessite Nginx Plus pour les health checks actifs)
}

# Serveur Load Balancer sur le port 80
server {
    listen 80;
    server_name _;

    # Logs spécifiques au load balancer
    access_log /var/log/nginx/lb_access.log;
    error_log /var/log/nginx/lb_error.log;

    location / {
        # Passer les requêtes aux backends
        proxy_pass http://web_backends;

        # En-têtes pour identifier le client réel
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;

        # Timeouts
        proxy_connect_timeout 30s;
        proxy_send_timeout 30s;
        proxy_read_timeout 30s;
    }

    # Page de statut Nginx (optionnel, pour monitoring)
    location /nginx_status {
        stub_status;
        allow 192.168.56.0/24;    # Accessible depuis le réseau interne
        deny all;
    }
}
```

Désactiver le site par défaut et tester :

```bash
sudo rm /etc/nginx/sites-enabled/default  # Si ce lien existe
sudo nginx -t                              # Tester la configuration
sudo systemctl restart nginx
sudo systemctl status nginx
```

---

## 2.3 Test de répartition de charge

Depuis la machine hôte ou vm-bastion :

```bash
# Envoyer 10 requêtes et voir quel serveur répond
for i in $(seq 1 10); do
    curl -s http://192.168.56.40/ | grep -o 'Serveur Web [0-9]*'
done
```

Résultat attendu (round-robin) :
```
Serveur Web 1
Serveur Web 2
Serveur Web 1
Serveur Web 2
...
```

---

## 2.4 Least Connections (alternative au round-robin)

Modifier `/etc/nginx/conf.d/load_balancer.conf` :

```nginx
upstream web_backends {
    least_conn;    # Envoi vers le serveur avec le moins de connexions
    server 192.168.56.30:8080;
    server 192.168.56.31:8081;
}
```

---

## 2.5 Simulation de panne d'un backend

```bash
# Sur vm-web1 : arrêter Apache2
sudo systemctl stop apache2

# Depuis la machine hôte : tester (toutes les requêtes doivent aller vers serveur 2)
for i in $(seq 1 5); do
    curl -s http://192.168.56.40/ | grep -o 'Serveur Web [0-9]*'
done

# Redémarrer Apache2
sudo systemctl start apache2
```

**Paramètre `max_fails` et `fail_timeout` :**

```nginx
upstream web_backends {
    server 192.168.56.30:8080 max_fails=3 fail_timeout=30s;
    server 192.168.56.31:8081 max_fails=3 fail_timeout=30s;
}
```

- `max_fails=3` : Après 3 échecs, le backend est marqué comme indisponible
- `fail_timeout=30s` : Pendant 30 secondes, puis re-testé

---

## 2.6 Vérification des logs Load Balancer

```bash
# Sur vm-lb
sudo tail -f /var/log/nginx/lb_access.log

# Format de log : IP_CLIENT - - [DATE] "GET / HTTP/1.1" CODE_HTTP TAILLE
# Exemple :
# 192.168.56.1 - - [10/Jan/2024:14:23:01 +0100] "GET / HTTP/1.1" 200 512
```

---

## 2.7 Dépannage Load Balancer

```bash
# Vérifier la config Nginx
sudo nginx -t

# Vérifier les logs d'erreur
sudo tail -f /var/log/nginx/lb_error.log

# Vérifier que les backends sont accessibles depuis vm-lb
curl -v http://192.168.56.30:8080
curl -v http://192.168.56.31:8081

# Vérifier les ports en écoute
ss -tlnp | grep :80
```

| Problème | Solution |
|----------|----------|
| `502 Bad Gateway` | Un backend est inaccessible |
| `504 Gateway Timeout` | Timeout de connexion au backend |
| La page ne change pas | Round-robin peut prendre un moment |
| Config Nginx invalide | `sudo nginx -t` pour voir l'erreur |

---

## ✅ Checklist Étudiant B

### Serveurs Web
- [ ] Apache2 installé sur vm-web1
- [ ] Apache2 écoute sur le port 8080
- [ ] Page HTML "Serveur 1 - Apache" créée
- [ ] `curl http://192.168.56.30:8080` fonctionne
- [ ] Nginx installé sur vm-web2
- [ ] Nginx écoute sur le port 8081
- [ ] Page HTML "Serveur 2 - Nginx" créée
- [ ] `curl http://192.168.56.31:8081` fonctionne

### Load Balancer
- [ ] Nginx installé sur vm-lb
- [ ] Configuration upstream avec les 2 backends
- [ ] Load balancer écoute sur le port 80
- [ ] Round-robin vérifié (les requêtes alternent)
- [ ] Test de panne : un backend arrêté, l'autre prend le relais
- [ ] Logs du load balancer vérifiés
