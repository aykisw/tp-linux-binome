#!/bin/bash
# install_dns.sh - Script d'installation et configuration DNS (BIND9)
# À exécuter sur vm-services-a (192.168.56.10) avec sudo

set -e

echo "=== Installation et configuration BIND9 DNS ==="
echo ""

# Vérifier qu'on est root
if [ "$EUID" -ne 0 ]; then
    echo "Ce script doit être exécuté avec sudo"
    exit 1
fi

# 1. Installation BIND9
echo "[1/7] Installation de BIND9..."
apt update -q
apt install -y bind9 bind9utils bind9-doc dnsutils

# 2. Sauvegarde des configs originales
echo "[2/7] Sauvegarde des configurations originales..."
[ ! -f /etc/bind/named.conf.options.bak ] && cp /etc/bind/named.conf.options /etc/bind/named.conf.options.bak
[ ! -f /etc/bind/named.conf.local.bak ]   && cp /etc/bind/named.conf.local /etc/bind/named.conf.local.bak

# 3. Configuration des options BIND9
echo "[3/7] Configuration des options BIND9..."
cat > /etc/bind/named.conf.options << 'NAMEDOPTIONS'
options {
    directory "/var/cache/bind";

    // Écouter sur le loopback et l'IP interne
    listen-on { 127.0.0.1; 192.168.56.10; };

    // N'écouter qu'en IPv4
    listen-on-v6 { none; };

    // Autoriser les requêtes depuis le réseau local uniquement
    allow-query { localhost; 192.168.56.0/24; };

    // Forwarders DNS publics (pour les noms externes)
    forwarders {
        8.8.8.8;    // Google DNS
        8.8.4.4;    // Google DNS secondaire
        1.1.1.1;    // Cloudflare DNS
    };

    // Activer la récursion pour les clients internes
    recursion yes;
    allow-recursion { localhost; 192.168.56.0/24; };

    // Validation DNSSEC
    dnssec-validation auto;

    // Désactiver les statistiques d'utilisation
    statistics-file "/var/cache/bind/named_stats.txt";
};
NAMEDOPTIONS

# 4. Déclaration des zones locales
echo "[4/7] Déclaration des zones DNS..."
cat > /etc/bind/named.conf.local << 'NAMEDLOCAL'
// Zone directe : tp.local
zone "tp.local" {
    type master;
    file "/etc/bind/zones/db.tp.local";
    allow-transfer { none; };
    notify no;
};

// Zone inverse : 192.168.56.x
zone "56.168.192.in-addr.arpa" {
    type master;
    file "/etc/bind/zones/db.56.168.192";
    allow-transfer { none; };
    notify no;
};
NAMEDLOCAL

# 5. Création des fichiers de zone
echo "[5/7] Création des fichiers de zone..."
mkdir -p /etc/bind/zones

# Zone directe
cat > /etc/bind/zones/db.tp.local << 'ZONEDIRECT'
$TTL    604800
@   IN  SOA dns.tp.local. admin.tp.local. (
            2024010101  ; Serial
            604800      ; Refresh
            86400       ; Retry
            2419200     ; Expire
            604800 )    ; Negative Cache TTL

@           IN  NS      dns.tp.local.

; Enregistrements A
dns         IN  A       192.168.56.10
bastion     IN  A       192.168.56.5
ftp         IN  A       192.168.56.10
web1        IN  A       192.168.56.30
web2        IN  A       192.168.56.31
www         IN  A       192.168.56.40
lb          IN  A       192.168.56.40
mail        IN  A       192.168.56.10

; Enregistrement MX
@           IN  MX  10  mail.tp.local.

; Alias CNAME
webserver1  IN  CNAME   web1.tp.local.
webserver2  IN  CNAME   web2.tp.local.
ZONEDIRECT

# Zone inverse
cat > /etc/bind/zones/db.56.168.192 << 'ZONEINVERSE'
$TTL    604800
@   IN  SOA dns.tp.local. admin.tp.local. (
            2024010101  ; Serial
            604800      ; Refresh
            86400       ; Retry
            2419200     ; Expire
            604800 )    ; Negative Cache TTL

@           IN  NS      dns.tp.local.

; Enregistrements PTR (IP → Nom)
5           IN  PTR     bastion.tp.local.
10          IN  PTR     dns.tp.local.
30          IN  PTR     web1.tp.local.
31          IN  PTR     web2.tp.local.
40          IN  PTR     www.tp.local.
ZONEINVERSE

# Corriger les permissions
chown -R bind:bind /etc/bind/zones
chmod 755 /etc/bind/zones
chmod 644 /etc/bind/zones/*.tp.local
chmod 644 /etc/bind/zones/*.192

# 6. Validation de la configuration
echo "[6/7] Validation de la configuration..."
named-checkconf && echo "  ✓ named.conf valide"
named-checkzone tp.local /etc/bind/zones/db.tp.local && echo "  ✓ Zone directe valide"
named-checkzone 56.168.192.in-addr.arpa /etc/bind/zones/db.56.168.192 && echo "  ✓ Zone inverse valide"

# 7. Démarrage BIND9
echo "[7/7] Démarrage de BIND9..."
systemctl enable bind9
systemctl restart bind9

echo ""
echo "=== Installation DNS terminée ==="
echo ""
echo "Tests :"
sleep 2
echo "  dig @127.0.0.1 web1.tp.local"
dig @127.0.0.1 web1.tp.local +short
echo "  dig @127.0.0.1 www.tp.local"
dig @127.0.0.1 www.tp.local +short
echo ""
echo "Statut BIND9 :"
systemctl status bind9 --no-pager -l | head -5
