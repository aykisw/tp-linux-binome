#!/bin/bash
# install_ftp.sh - Script d'installation et configuration FTP (vsftpd)
# À exécuter sur vm-services-a (192.168.56.10) avec sudo

set -e

echo "=== Installation et configuration vsftpd FTP ==="
echo ""

if [ "$EUID" -ne 0 ]; then
    echo "Ce script doit être exécuté avec sudo"
    exit 1
fi

# 1. Installation vsftpd
echo "[1/5] Installation de vsftpd..."
apt update -q
apt install -y vsftpd ftp

# 2. Sauvegarde config originale
echo "[2/5] Sauvegarde de la configuration..."
[ ! -f /etc/vsftpd.conf.bak ] && cp /etc/vsftpd.conf /etc/vsftpd.conf.bak

# 3. Application de la configuration
echo "[3/5] Application de la configuration vsftpd..."
cp "$(dirname "$0")/vsftpd.conf" /etc/vsftpd.conf

# 4. Création des utilisateurs FTP
echo "[4/5] Création des utilisateurs FTP..."

create_ftp_user() {
    local username="$1"
    local password="$2"

    if id "$username" &>/dev/null; then
        echo "  → Utilisateur $username déjà existant"
    else
        useradd -m -s /bin/bash "$username"
        echo "$username:$password" | chpasswd
        echo "  → Utilisateur $username créé"
    fi

    mkdir -p "/home/$username/uploads"
    chown "$username:$username" "/home/$username/uploads"
    chmod 755 "/home/$username"
    chmod 755 "/home/$username/uploads"
    echo "  → Répertoire /home/$username/uploads configuré"
}

create_ftp_user "ftpuser1" "ftp123"
create_ftp_user "ftpuser2" "ftp456"

# 5. Démarrage vsftpd
echo "[5/5] Démarrage de vsftpd..."
systemctl enable vsftpd
systemctl restart vsftpd

echo ""
echo "=== Installation FTP terminée ==="
echo ""
echo "Utilisateurs créés :"
echo "  ftpuser1 / ftp123 → /home/ftpuser1/"
echo "  ftpuser2 / ftp456 → /home/ftpuser2/"
echo ""
echo "Test de connexion :"
echo "  ftp 192.168.56.10"
echo "  Puis : ftpuser1 / ftp123"
echo ""
echo "Statut vsftpd :"
systemctl status vsftpd --no-pager -l | head -5
