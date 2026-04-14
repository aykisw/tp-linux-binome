#!/bin/bash
# bastion_config.sh - Script de configuration du Bastion SSH
# À exécuter sur vm-bastion (192.168.56.5) avec sudo

set -e

echo "=== Configuration du Bastion SSH ==="
echo ""

# Vérifier qu'on est root
if [ "$EUID" -ne 0 ]; then
    echo "Ce script doit être exécuté avec sudo"
    exit 1
fi

# 1. Installation des paquets
echo "[1/6] Installation des paquets SSH et sécurité..."
apt update -q
apt install -y openssh-server fail2ban

# 2. Sauvegarde de la config SSH originale
echo "[2/6] Sauvegarde de la configuration SSH..."
if [ ! -f /etc/ssh/sshd_config.bak ]; then
    cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak
    echo "  → Sauvegarde créée : /etc/ssh/sshd_config.bak"
fi

# 3. Configuration SSH hardening
echo "[3/6] Application du hardening SSH..."
cat > /etc/ssh/sshd_config << 'SSHCONFIG'
# Configuration SSH Bastion - TP Linux
# Générée par bastion_config.sh

# Port SSH
Port 22
AddressFamily inet

# Authentification
PermitRootLogin no
MaxAuthTries 3
MaxSessions 10

# Authentification par clé uniquement (SÉCURITÉ CRITIQUE)
PubkeyAuthentication yes
PasswordAuthentication no
ChallengeResponseAuthentication no
UsePAM yes

# Fonctionnalités réseau
AllowTcpForwarding yes
GatewayPorts no
X11Forwarding no
PrintMotd no

# Timeout de session
ClientAliveInterval 300
ClientAliveCountMax 2

# Logs
SyslogFacility AUTH
LogLevel INFO

# Sous-système SFTP
Subsystem sftp /usr/lib/openssh/sftp-server

# Bannière
Banner /etc/ssh/banner.txt
SSHCONFIG

# 4. Création de la bannière
echo "[4/6] Création de la bannière SSH..."
cat > /etc/ssh/banner.txt << 'BANNER'
*************************************************************
*  ACCÈS RESTREINT - Bastion SSH                           *
*  TP Linux - Infrastructure Réseau en Binôme              *
*  Toute connexion non autorisée est interdite             *
*************************************************************
BANNER

# 5. Configuration fail2ban
echo "[5/6] Configuration fail2ban..."
cat > /etc/fail2ban/jail.local << 'F2BCONFIG'
[DEFAULT]
bantime  = 3600
findtime = 600
maxretry = 3

[sshd]
enabled = true
port    = ssh
logpath = /var/log/auth.log
backend = systemd
F2BCONFIG

# 6. Activation et démarrage des services
echo "[6/6] Activation des services..."
systemctl enable ssh
systemctl restart ssh
systemctl enable fail2ban
systemctl restart fail2ban

echo ""
echo "=== Configuration terminée ==="
echo ""
echo "⚠️  IMPORTANT : Avant de désactiver PasswordAuthentication,"
echo "   assurez-vous d'avoir déployé votre clé publique !"
echo ""
echo "Commande pour déployer la clé (depuis la machine hôte) :"
echo "  ssh-copy-id -i ~/.ssh/tp_linux_key.pub etudiant@192.168.56.5"
echo ""
echo "Statut des services :"
systemctl status ssh --no-pager -l | head -5
systemctl status fail2ban --no-pager -l | head -5
