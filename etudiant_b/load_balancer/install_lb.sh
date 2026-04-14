#!/bin/bash
# install_lb.sh - Script d'installation du Load Balancer Nginx
# À exécuter sur vm-lb (192.168.56.40) avec sudo

set -e

echo "=== Installation et configuration Load Balancer Nginx ==="
echo ""

if [ "$EUID" -ne 0 ]; then
    echo "Ce script doit être exécuté avec sudo"
    exit 1
fi

# 1. Installation Nginx
echo "[1/5] Installation de Nginx..."
apt update -q
apt install -y nginx curl

# 2. Sauvegarde config par défaut
echo "[2/5] Sauvegarde de la configuration..."
[ -f /etc/nginx/nginx.conf ] && cp /etc/nginx/nginx.conf /etc/nginx/nginx.conf.bak

# 3. Désactiver le site par défaut
echo "[3/5] Désactivation du site par défaut..."
if [ -f /etc/nginx/sites-enabled/default ]; then
    rm /etc/nginx/sites-enabled/default
    echo "  → Site par défaut désactivé"
fi

# 4. Installer la configuration du Load Balancer
echo "[4/5] Installation de la configuration Load Balancer..."
cp "$(dirname "$0")/nginx_lb.conf" /etc/nginx/conf.d/load_balancer.conf

# Vérifier la configuration
nginx -t && echo "  ✓ Configuration valide"

# 5. Démarrage Nginx
echo "[5/5] Démarrage de Nginx Load Balancer..."
systemctl enable nginx
systemctl restart nginx

echo ""
echo "=== Installation Load Balancer terminée ==="
echo ""
echo "Tests :"
sleep 1

# Test d'accessibilité
echo "  Test d'accessibilité : http://192.168.56.40/"
curl -s -o /dev/null -w "Code HTTP : %{http_code}\n" http://localhost/ || echo "  Vérifier que les backends sont démarrés"

echo ""
echo "Test de répartition (10 requêtes) :"
echo "(Assurez-vous que web1:8080 et web2:8081 sont démarrés)"
for i in $(seq 1 10); do
    result=$(curl -s http://localhost/ 2>/dev/null | grep -o 'Serveur Web [0-9]*' || echo "Erreur")
    echo "  Requête $i : $result"
done

echo ""
echo "Logs disponibles :"
echo "  sudo tail -f /var/log/nginx/lb_access.log"
echo "  sudo tail -f /var/log/nginx/lb_error.log"
echo ""
echo "Statut Nginx :"
systemctl status nginx --no-pager -l | head -5
