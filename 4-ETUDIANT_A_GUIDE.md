# 4 - Guide Étudiant A : Bastion SSH + DNS + FTP

**Durée totale estimée : 6-8 heures**

---

# PARTIE 1 : Bastion SSH ⏱️ 2-3 heures

## Concepts fondamentaux

Le **bastion SSH** (aussi appelé "jump host") est une machine avec accès SSH public qui sert de relais sécurisé vers les autres serveurs du réseau interne. Personne ne se connecte directement aux serveurs internes : tout passe par le bastion.

**Avantages :**
- Un seul point d'entrée à surveiller et sécuriser
- Authentification centralisée
- Logs de toutes les connexions au même endroit
- Réduction de la surface d'attaque

---

## 1.1 Installation SSH Server

Sur **vm-bastion** (192.168.56.5) :

```bash
sudo apt update
sudo apt install -y openssh-server fail2ban

# Vérifier que SSH tourne
sudo systemctl status ssh
sudo systemctl enable ssh
```

---

## 1.2 Configuration Hardening SSH

Éditer `/etc/ssh/sshd_config` :

```bash
sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak
sudo nano /etc/ssh/sshd_config
```

Paramètres importants à modifier :

```
# Port SSH (garder 22 pour simplifier, ou changer pour la sécurité)
Port 22

# Désactiver l'authentification par mot de passe (OBLIGATOIRE)
PasswordAuthentication no
ChallengeResponseAuthentication no

# Activer uniquement l'auth par clé publique
PubkeyAuthentication yes

# Interdire la connexion root directe
PermitRootLogin no

# Limiter les tentatives d'auth
MaxAuthTries 3

# Timeout de session inactive (5 minutes)
ClientAliveInterval 300
ClientAliveCountMax 2

# Désactiver les features inutiles
X11Forwarding no
AllowTcpForwarding yes    # Nécessaire pour le jump host
GatewayPorts no

# Limiter les utilisateurs autorisés (optionnel)
AllowUsers etudiant

# Bannière de connexion (optionnel)
Banner /etc/ssh/banner.txt
```

Créer une bannière (optionnel) :

```bash
sudo tee /etc/ssh/banner.txt << 'EOF'
*******************************************************
*  ACCES RESTREINT - TP Linux Bastion SSH             *
*  Toute connexion non autorisée est interdite        *
*******************************************************
EOF
```

Valider et redémarrer SSH :

```bash
# Vérifier la syntaxe du fichier de config
sudo sshd -t

# Si pas d'erreur, redémarrer
sudo systemctl restart ssh
sudo systemctl status ssh
```

---

## 1.3 Génération des clés RSA 4096 bits

**Sur votre machine hôte (PAS sur le bastion) :**

```bash
# Générer une paire de clés RSA 4096 bits
ssh-keygen -t rsa -b 4096 -C "tp-linux-etudiant-a" -f ~/.ssh/tp_linux_key

# Résultat :
#   ~/.ssh/tp_linux_key      → clé privée (NE JAMAIS PARTAGER)
#   ~/.ssh/tp_linux_key.pub  → clé publique (à déposer sur le bastion)

# Vérifier les permissions
chmod 700 ~/.ssh
chmod 600 ~/.ssh/tp_linux_key
```

**Afficher la clé publique :**

```bash
cat ~/.ssh/tp_linux_key.pub
# Exemple de sortie :
# ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQC... tp-linux-etudiant-a
```

---

## 1.4 Déploiement de la clé publique

**Méthode 1 : ssh-copy-id (si l'accès par mot de passe est encore actif)**

```bash
# Depuis la machine hôte, copier la clé vers le bastion
ssh-copy-id -i ~/.ssh/tp_linux_key.pub -p 22 etudiant@192.168.56.5
```

**Méthode 2 : Manuellement sur le bastion**

```bash
# Sur vm-bastion
mkdir -p ~/.ssh
chmod 700 ~/.ssh

# Coller le contenu de votre clé publique :
nano ~/.ssh/authorized_keys
# (Coller la ligne commençant par "ssh-rsa AAAA...")

chmod 600 ~/.ssh/authorized_keys
```

---

## 1.5 Tests de connexion SSH

**Depuis la machine hôte :**

```bash
# Test de connexion basique
ssh -i ~/.ssh/tp_linux_key etudiant@192.168.56.5

# Test avec verbose (débogage)
ssh -v -i ~/.ssh/tp_linux_key etudiant@192.168.56.5

# Test de jump vers une autre VM via le bastion
ssh -J etudiant@192.168.56.5 etudiant@192.168.56.10
```

**Configurer ~/.ssh/config pour simplifier :**

```bash
nano ~/.ssh/config
```

```
# Bastion SSH
Host bastion
    HostName 192.168.56.5
    User etudiant
    IdentityFile ~/.ssh/tp_linux_key
    Port 22

# vm-services-a via le bastion
Host services-a
    HostName 192.168.56.10
    User etudiant
    IdentityFile ~/.ssh/tp_linux_key
    ProxyJump bastion

# vm-web1 via le bastion
Host web1
    HostName 192.168.56.30
    User etudiant
    IdentityFile ~/.ssh/tp_linux_key
    ProxyJump bastion
```

Maintenant vous pouvez simplement faire :

```bash
ssh bastion         # Connexion directe au bastion
ssh services-a      # Connexion via le bastion
ssh web1            # Connexion via le bastion
```

---

## 1.6 Dépannage SSH

| Problème | Cause probable | Solution |
|----------|---------------|----------|
| `Permission denied (publickey)` | Clé non déployée ou mauvaise | Vérifier authorized_keys |
| `Connection refused` | SSH n'est pas démarré | `sudo systemctl start ssh` |
| `Connection timeout` | Problème réseau ou IP | Vérifier `ping 192.168.56.5` |
| `Host key verification failed` | Clé hôte changée | `ssh-keygen -R 192.168.56.5` |

```bash
# Vérifier les logs SSH sur le bastion
sudo journalctl -u ssh -f
sudo tail -f /var/log/auth.log
```

---

# PARTIE 2 : Serveur DNS ⏱️ 2-3 heures

## Concepts DNS

Le **DNS (Domain Name System)** traduit les noms en adresses IP. Dans notre cas, nous créons un DNS interne pour le domaine `tp.local`.

**Types d'enregistrements :**
- **A** : Nom → IPv4 (ex: `web1.tp.local → 192.168.56.30`)
- **AAAA** : Nom → IPv6
- **MX** : Serveur de messagerie
- **NS** : Serveur de noms
- **CNAME** : Alias vers un autre nom
- **PTR** : IP → Nom (résolution inverse)

**Zones DNS :**
- **Zone directe** : Nom → IP (forward lookup)
- **Zone inverse** : IP → Nom (reverse lookup)

---

## 2.1 Installation BIND9

Sur **vm-services-a** (192.168.56.10) :

```bash
sudo apt update
sudo apt install -y bind9 bind9utils bind9-doc dnsutils

# Vérifier l'installation
sudo systemctl status bind9
named -V    # Affiche la version
```

---

## 2.2 Configuration principale BIND9

Éditer `/etc/bind/named.conf.options` :

```bash
sudo nano /etc/bind/named.conf.options
```

```
options {
    directory "/var/cache/bind";

    // Écouter sur l'IP interne uniquement
    listen-on { 127.0.0.1; 192.168.56.10; };

    // Réseau autorisé à faire des requêtes
    allow-query { localhost; 192.168.56.0/24; };

    // Forwarders (DNS publics pour les noms externes)
    forwarders {
        8.8.8.8;    // Google DNS
        8.8.4.4;    // Google DNS secondaire
    };

    // Activer la récursion pour les clients internes
    recursion yes;
    allow-recursion { localhost; 192.168.56.0/24; };

    dnssec-validation auto;
};
```

Éditer `/etc/bind/named.conf.local` pour déclarer les zones :

```bash
sudo nano /etc/bind/named.conf.local
```

```
// Zone directe tp.local
zone "tp.local" {
    type master;
    file "/etc/bind/zones/db.tp.local";
    allow-transfer { none; };
};

// Zone inverse 192.168.56.x
zone "56.168.192.in-addr.arpa" {
    type master;
    file "/etc/bind/zones/db.56.168.192";
    allow-transfer { none; };
};
```

---

## 2.3 Création des fichiers de zone

Créer le répertoire des zones :

```bash
sudo mkdir -p /etc/bind/zones
```

**Zone directe** `/etc/bind/zones/db.tp.local` :

```bash
sudo nano /etc/bind/zones/db.tp.local
```

```
$TTL    604800
@   IN  SOA dns.tp.local. admin.tp.local. (
            2024010101  ; Serial (format AAAAMMJJNN)
            604800      ; Refresh (1 semaine)
            86400       ; Retry (1 jour)
            2419200     ; Expire (4 semaines)
            604800 )    ; Negative Cache TTL

; Serveurs de noms
@       IN  NS  dns.tp.local.

; Enregistrements A (nom → IP)
dns     IN  A   192.168.56.10
bastion IN  A   192.168.56.5
ftp     IN  A   192.168.56.10
web1    IN  A   192.168.56.30
web2    IN  A   192.168.56.31
www     IN  A   192.168.56.40
lb      IN  A   192.168.56.40

; Enregistrement MX (serveur mail fictif)
@       IN  MX  10 mail.tp.local.
mail    IN  A   192.168.56.10

; Alias CNAME
webserver1  IN  CNAME   web1.tp.local.
webserver2  IN  CNAME   web2.tp.local.
```

**Zone inverse** `/etc/bind/zones/db.56.168.192` :

```bash
sudo nano /etc/bind/zones/db.56.168.192
```

```
$TTL    604800
@   IN  SOA dns.tp.local. admin.tp.local. (
            2024010101  ; Serial
            604800      ; Refresh
            86400       ; Retry
            2419200     ; Expire
            604800 )    ; Negative Cache TTL

; Serveurs de noms
@       IN  NS  dns.tp.local.

; Enregistrements PTR (IP → nom)
5       IN  PTR bastion.tp.local.
10      IN  PTR dns.tp.local.
30      IN  PTR web1.tp.local.
31      IN  PTR web2.tp.local.
40      IN  PTR www.tp.local.
```

---

## 2.4 Validation et démarrage BIND9

```bash
# Vérifier la syntaxe des fichiers de config
sudo named-checkconf

# Vérifier les fichiers de zone
sudo named-checkzone tp.local /etc/bind/zones/db.tp.local
sudo named-checkzone 56.168.192.in-addr.arpa /etc/bind/zones/db.56.168.192

# Démarrer/redémarrer BIND9
sudo systemctl restart bind9
sudo systemctl enable bind9
sudo systemctl status bind9
```

---

## 2.5 Tests DNS

**Sur vm-services-a (le serveur DNS lui-même) :**

```bash
# Test de résolution directe
dig @127.0.0.1 web1.tp.local
dig @127.0.0.1 www.tp.local
dig @127.0.0.1 bastion.tp.local

# Test de résolution inverse
dig @127.0.0.1 -x 192.168.56.30

# Test avec nslookup
nslookup web1.tp.local 127.0.0.1

# Test de résolution externe (doit fonctionner via forwarder)
dig @127.0.0.1 google.com
```

**Depuis une autre VM (configurer son DNS) :**

```bash
# Sur vm-bastion, changer le serveur DNS
sudo nano /etc/resolv.conf
```
```
nameserver 192.168.56.10
search tp.local
```

```bash
# Puis tester depuis vm-bastion
dig web1.tp.local
ping web1.tp.local
```

---

## 2.6 Dépannage DNS

```bash
# Vérifier les logs BIND9
sudo journalctl -u bind9 -f
sudo tail -f /var/log/syslog | grep named

# Vérifier que BIND9 écoute
ss -ulnp | grep :53
ss -tlnp | grep :53

# Test de connectivité sur le port 53
nc -u -zv 192.168.56.10 53
```

| Problème | Solution |
|----------|----------|
| `NXDOMAIN` (nom inconnu) | Vérifier l'enregistrement dans le fichier de zone |
| `SERVFAIL` | Vérifier les logs BIND9 |
| `connection refused` | Vérifier que BIND9 est démarré |
| Zone non chargée | `named-checkzone` pour trouver les erreurs |

---

# PARTIE 3 : Serveur FTP ⏱️ 2 heures

## Concepts FTP

Le **FTP (File Transfer Protocol)** permet le transfert de fichiers entre clients et serveur. **vsftpd** (Very Secure FTP Daemon) est le serveur FTP le plus utilisé sous Linux.

**Modes FTP :**
- **Actif** : Le serveur initie la connexion de données (souvent bloqué par les firewalls)
- **Passif** : Le client initie toutes les connexions (recommandé)

**⚠️ Avertissement sécurité** : FTP envoie les mots de passe en clair. En production, utilisez SFTP ou FTPS. Dans ce TP, nous l'utilisons à des fins éducatives.

---

## 3.1 Installation vsftpd

Sur **vm-services-a** (192.168.56.10) :

```bash
sudo apt install -y vsftpd ftp

sudo systemctl enable vsftpd
sudo systemctl start vsftpd
sudo systemctl status vsftpd
```

---

## 3.2 Configuration vsftpd

Sauvegarder et éditer la configuration :

```bash
sudo cp /etc/vsftpd.conf /etc/vsftpd.conf.bak
sudo nano /etc/vsftpd.conf
```

```
# Activer le serveur FTP
listen=YES
listen_ipv6=NO

# Désactiver l'accès anonyme (sécurité)
anonymous_enable=NO

# Autoriser les utilisateurs locaux
local_enable=YES

# Permettre l'upload de fichiers
write_enable=YES

# Masque de permissions pour les fichiers uploadés (022 = 644)
local_umask=022

# Messages FTP
dirmessage_enable=YES
ftpd_banner=Bienvenue sur le serveur FTP du TP Linux

# Logs détaillés
xferlog_enable=YES
xferlog_file=/var/log/vsftpd.log
xferlog_std_format=YES

# Mode passif (recommandé)
pasv_enable=YES
pasv_min_port=40000
pasv_max_port=41000

# Chroot : confiner les utilisateurs dans leur répertoire home
chroot_local_user=YES
allow_writeable_chroot=YES

# Sécurité
ssl_enable=NO    # Mettre YES pour FTPS (optionnel)
```

Redémarrer vsftpd :

```bash
sudo systemctl restart vsftpd
sudo systemctl status vsftpd
```

---

## 3.3 Gestion des utilisateurs FTP

Créer des utilisateurs FTP dédiés :

```bash
# Créer l'utilisateur ftpuser1
sudo useradd -m -s /bin/bash ftpuser1
sudo passwd ftpuser1
# Entrer le mot de passe : ftp123

# Créer l'utilisateur ftpuser2
sudo useradd -m -s /bin/bash ftpuser2
sudo passwd ftpuser2
# Entrer le mot de passe : ftp456

# Créer les répertoires de dépôt
sudo mkdir -p /home/ftpuser1/uploads
sudo mkdir -p /home/ftpuser2/uploads

# Donner les bonnes permissions
sudo chown ftpuser1:ftpuser1 /home/ftpuser1/uploads
sudo chown ftpuser2:ftpuser2 /home/ftpuser2/uploads
sudo chmod 755 /home/ftpuser1
sudo chmod 755 /home/ftpuser2
```

---

## 3.4 Tests FTP

**Depuis une autre VM (vm-bastion) :**

```bash
# Installer le client FTP si nécessaire
sudo apt install -y ftp

# Se connecter au serveur FTP
ftp 192.168.56.10
# Entrer : ftpuser1 / ftp123

# Commandes FTP utiles :
# ls        → lister les fichiers
# cd uploads → changer de répertoire
# put fichier.txt → uploader un fichier
# get fichier.txt → télécharger un fichier
# bye       → quitter
```

**Créer un fichier de test et l'uploader :**

```bash
# Sur vm-bastion
echo "Test FTP depuis le bastion" > /tmp/test_ftp.txt

ftp 192.168.56.10 << 'EOF'
ftpuser1
ftp123
cd uploads
put /tmp/test_ftp.txt
ls
bye
EOF
```

---

## 3.5 Dépannage FTP

```bash
# Vérifier les logs FTP
sudo tail -f /var/log/vsftpd.log
sudo journalctl -u vsftpd -f

# Vérifier que vsftpd écoute
ss -tlnp | grep :21

# Test de connexion
nc -zv 192.168.56.10 21
```

| Problème | Solution |
|----------|----------|
| `500 OOPS: cannot change directory` | Vérifier les permissions du répertoire home |
| `530 Login incorrect` | Vérifier le mot de passe utilisateur |
| `Connection refused` | Vérifier que vsftpd est démarré |
| `500 OOPS: chroot` | Ajouter `allow_writeable_chroot=YES` |

---

## ✅ Checklist Étudiant A

### Bastion SSH
- [ ] SSH installé et démarré
- [ ] PasswordAuthentication=no dans sshd_config
- [ ] PubkeyAuthentication=yes dans sshd_config
- [ ] Clé RSA 4096 bits générée
- [ ] Clé publique dans authorized_keys
- [ ] Connexion SSH par clé fonctionnelle
- [ ] Jump SSH vers autres VMs fonctionnel

### DNS
- [ ] BIND9 installé et démarré
- [ ] named.conf.options configuré avec forwarders
- [ ] Zone tp.local créée
- [ ] Zone inverse créée
- [ ] Tous les enregistrements A présents
- [ ] `dig web1.tp.local` retourne 192.168.56.30
- [ ] `dig -x 192.168.56.30` retourne web1.tp.local

### FTP
- [ ] vsftpd installé et démarré
- [ ] Accès anonyme désactivé
- [ ] Utilisateurs FTP créés
- [ ] Chroot activé
- [ ] Upload de fichier testé avec succès
- [ ] Logs vsftpd vérifiés
