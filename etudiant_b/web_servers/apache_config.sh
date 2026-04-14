#!/bin/bash
# apache_config.sh - Script de configuration Apache2 et Nginx (Serveurs Web)
# Étudiant B - vm-web1 (Apache:8080) et vm-web2 (Nginx:8081)

set -e

echo "=== Configuration des Serveurs Web ==="
echo "Ce script configure le serveur web selon la VM détectée."
echo ""

if [ "$EUID" -ne 0 ]; then
    echo "Ce script doit être exécuté avec sudo"
    exit 1
fi

# Détecter quelle VM on configure
IP=$(ip addr show enp0s8 2>/dev/null | grep "inet " | awk '{print $2}' | cut -d/ -f1)
echo "IP détectée : $IP"
echo ""

configure_apache() {
    echo "=== Configuration Apache2 (vm-web1 : 192.168.56.30) ==="

    apt update -q
    apt install -y apache2

    # Changer le port d'écoute
    sed -i 's/Listen 80/Listen 8080/' /etc/apache2/ports.conf

    # Créer le virtual host sur port 8080
    cat > /etc/apache2/sites-available/000-default.conf << 'APACHECONF'
<VirtualHost *:8080>
    ServerAdmin webmaster@tp.local
    DocumentRoot /var/www/html
    ServerName web1.tp.local

    ErrorLog ${APACHE_LOG_DIR}/error.log
    CustomLog ${APACHE_LOG_DIR}/access.log combined
</VirtualHost>
APACHECONF

    # Créer la page HTML
    cat > /var/www/html/index.html << 'HTMLPAGE'
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Serveur Web 1 - Apache</title>
    <style>
        body { font-family: Arial, sans-serif; background:#e8f4f8; display:flex;
               justify-content:center; align-items:center; height:100vh; margin:0; }
        .box { background:white; padding:40px; border-radius:10px;
               box-shadow:0 4px 6px rgba(0,0,0,.1); text-align:center; max-width:600px; }
        h1 { color:#c0392b; }
        .badge { background:#c0392b; color:white; padding:10px 20px; border-radius:5px;
                 font-size:1.2em; margin:20px 0; display:inline-block; }
        p { color:#555; margin:10px 0; }
    </style>
</head>
<body>
    <div class="box">
        <h1>🌐 Serveur Web 1</h1>
        <div class="badge">Apache2 - Port 8080</div>
        <p>IP : <strong>192.168.56.30</strong></p>
        <p>TP Linux - Infrastructure en Binôme</p>
        <p>Cette page est servie par <strong>Apache2</strong>.</p>
    </div>
</body>
</html>
HTMLPAGE

    systemctl enable apache2
    systemctl restart apache2

    echo "✓ Apache2 configuré sur le port 8080"
    echo "Test : curl http://localhost:8080"
    curl -s -o /dev/null -w "Code HTTP : %{http_code}\n" http://localhost:8080
}

configure_nginx_web() {
    echo "=== Configuration Nginx Web Server (vm-web2 : 192.168.56.31) ==="

    apt update -q
    apt install -y nginx

    # Configurer le virtual host Nginx sur port 8081
    cat > /etc/nginx/sites-available/default << 'NGINXCONF'
server {
    listen 8081;
    listen [::]:8081;

    server_name web2.tp.local _;
    root /var/www/html;
    index index.html index.htm;

    location / {
        try_files $uri $uri/ =404;
    }

    access_log /var/log/nginx/access.log;
    error_log /var/log/nginx/error.log;
}
NGINXCONF

    # Créer la page HTML
    cat > /var/www/html/index.html << 'HTMLPAGE'
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Serveur Web 2 - Nginx</title>
    <style>
        body { font-family: Arial, sans-serif; background:#f0f8e8; display:flex;
               justify-content:center; align-items:center; height:100vh; margin:0; }
        .box { background:white; padding:40px; border-radius:10px;
               box-shadow:0 4px 6px rgba(0,0,0,.1); text-align:center; max-width:600px; }
        h1 { color:#27ae60; }
        .badge { background:#27ae60; color:white; padding:10px 20px; border-radius:5px;
                 font-size:1.2em; margin:20px 0; display:inline-block; }
        p { color:#555; margin:10px 0; }
    </style>
</head>
<body>
    <div class="box">
        <h1>🌐 Serveur Web 2</h1>
        <div class="badge">Nginx - Port 8081</div>
        <p>IP : <strong>192.168.56.31</strong></p>
        <p>TP Linux - Infrastructure en Binôme</p>
        <p>Cette page est servie par <strong>Nginx</strong>.</p>
    </div>
</body>
</html>
HTMLPAGE

    nginx -t
    systemctl enable nginx
    systemctl restart nginx

    echo "✓ Nginx configuré sur le port 8081"
    echo "Test : curl http://localhost:8081"
    curl -s -o /dev/null -w "Code HTTP : %{http_code}\n" http://localhost:8081
}

# Choisir la configuration selon l'IP
case "$IP" in
    "192.168.56.30")
        configure_apache
        ;;
    "192.168.56.31")
        configure_nginx_web
        ;;
    *)
        echo "IP non reconnue : $IP"
        echo "Choisir manuellement :"
        echo "  1) Apache (vm-web1)"
        echo "  2) Nginx  (vm-web2)"
        read -rp "Choix (1 ou 2) : " choice
        case "$choice" in
            1) configure_apache ;;
            2) configure_nginx_web ;;
            *) echo "Choix invalide"; exit 1 ;;
        esac
        ;;
esac

echo ""
echo "=== Configuration terminée ==="
