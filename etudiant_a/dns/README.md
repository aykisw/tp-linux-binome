# DNS BIND9 - Étudiant A

## Description

Ce dossier contient les fichiers de configuration pour le serveur **DNS BIND9** sur vm-services-a (192.168.56.10).

## Fichiers

| Fichier | Description | Destination sur le serveur |
|---------|-------------|---------------------------|
| `named.conf` | Configuration principale BIND9 | `/etc/bind/named.conf` |
| `db.internal.zone` | Zone directe tp.local | `/etc/bind/zones/db.tp.local` |
| `install_dns.sh` | Script d'installation automatique | Script à exécuter |

## Installation rapide

```bash
# Copier et exécuter le script d'installation
scp install_dns.sh etudiant@192.168.56.10:/tmp/
ssh etudiant@192.168.56.10
sudo bash /tmp/install_dns.sh
```

## Installation manuelle

### 1. Installer BIND9

```bash
sudo apt update
sudo apt install -y bind9 bind9utils dnsutils
```

### 2. Copier les fichiers de configuration

```bash
# Zone directe
sudo mkdir -p /etc/bind/zones
sudo cp db.internal.zone /etc/bind/zones/db.tp.local
```

### 3. Configurer named.conf.options

```bash
sudo nano /etc/bind/named.conf.options
```

Ajouter :
```
listen-on { 127.0.0.1; 192.168.56.10; };
allow-query { localhost; 192.168.56.0/24; };
forwarders { 8.8.8.8; 8.8.4.4; };
recursion yes;
```

### 4. Configurer named.conf.local

```bash
sudo nano /etc/bind/named.conf.local
```

Ajouter :
```
zone "tp.local" {
    type master;
    file "/etc/bind/zones/db.tp.local";
};
```

### 5. Valider et démarrer

```bash
sudo named-checkconf
sudo named-checkzone tp.local /etc/bind/zones/db.tp.local
sudo systemctl restart bind9
```

## Tests

```bash
# Résolution directe
dig @192.168.56.10 web1.tp.local +short    # → 192.168.56.30
dig @192.168.56.10 www.tp.local +short     # → 192.168.56.40

# Résolution inverse
dig @192.168.56.10 -x 192.168.56.30 +short # → web1.tp.local.

# Vérifier tous les enregistrements
dig @192.168.56.10 tp.local ANY
```

## Dépannage

```bash
# Vérifier les logs BIND9
sudo journalctl -u bind9 -f

# Vérifier que BIND9 écoute
ss -ulnp | grep :53

# Recharger après modification d'une zone
sudo rndc reload tp.local

# Vider le cache DNS
sudo rndc flush
```

## Structure des zones tp.local

| Nom | Type | IP |
|-----|------|----|
| dns.tp.local | A | 192.168.56.10 |
| bastion.tp.local | A | 192.168.56.5 |
| ftp.tp.local | A | 192.168.56.10 |
| web1.tp.local | A | 192.168.56.30 |
| web2.tp.local | A | 192.168.56.31 |
| www.tp.local | A | 192.168.56.40 |
