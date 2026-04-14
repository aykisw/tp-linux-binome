# 9 - Troubleshooting - Solutions aux Problèmes

---

## 🔑 Problèmes SSH / Bastion

### Permission denied (publickey)

**Symptôme :**
```
etudiant@192.168.56.5: Permission denied (publickey).
```

**Causes et solutions :**

```bash
# 1. Vérifier que la clé publique est bien dans authorized_keys
cat ~/.ssh/authorized_keys      # Sur le serveur bastion
# La ligne doit commencer par : ssh-rsa AAAA...

# 2. Vérifier les permissions (CRITIQUES)
ls -la ~/.ssh/
# Attendu :
# drwx------ 2 etudiant etudiant ...  .ssh/          (700)
# -rw------- 1 etudiant etudiant ...  authorized_keys (600)

# Corriger les permissions si nécessaire
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys

# 3. Vérifier que PubkeyAuthentication est activé dans sshd_config
grep PubkeyAuthentication /etc/ssh/sshd_config
# Attendu : PubkeyAuthentication yes

# 4. Déboguer côté client
ssh -v -i ~/.ssh/tp_linux_key etudiant@192.168.56.5
# Chercher : "Offering public key:" et "Server accepts key:"

# 5. Vérifier les logs SSH côté serveur
sudo tail -f /var/log/auth.log
# Chercher les lignes commençant par "sshd"
```

---

### Connection refused

**Symptôme :**
```
ssh: connect to host 192.168.56.5 port 22: Connection refused
```

**Solutions :**
```bash
# Sur vm-bastion, vérifier que SSH est démarré
sudo systemctl status ssh
sudo systemctl start ssh

# Vérifier que SSH écoute sur le port 22
ss -tlnp | grep :22

# Vérifier le firewall (si UFW est actif)
sudo ufw status
sudo ufw allow 22/tcp

# Tester la connectivité réseau
ping 192.168.56.5
nc -zv 192.168.56.5 22
```

---

### Host key verification failed

**Symptôme :**
```
REMOTE HOST IDENTIFICATION HAS CHANGED!
```

**Solution :**
```bash
# Supprimer l'ancienne clé d'hôte
ssh-keygen -R 192.168.56.5

# Se reconnecter (accepter la nouvelle clé)
ssh etudiant@192.168.56.5
```

---

### Connection timeout

**Symptôme :**
```
ssh: connect to host 192.168.56.5 port 22: Connection timed out
```

**Solutions :**
```bash
# Vérifier la connectivité réseau
ping 192.168.56.5

# Vérifier que les deux VMs sont sur le même réseau
ip addr show enp0s8   # Sur vm-bastion
ip addr show enp0s8   # Sur la machine hôte

# Vérifier que l'adaptateur réseau Host-Only est actif dans VirtualBox
```

---

## 🌐 Problèmes DNS

### NXDOMAIN - Nom non trouvé

**Symptôme :**
```
;; ->>HEADER<<- opcode: QUERY, status: NXDOMAIN
```

**Solutions :**
```bash
# 1. Vérifier l'enregistrement dans la zone
cat /etc/bind/zones/db.tp.local | grep "web1"
# Doit contenir : web1  IN  A  192.168.56.30

# 2. Incrémenter le serial de la zone (OBLIGATOIRE après modification)
# Format : AAAAMMJJNN  ex: 2024010102
sudo nano /etc/bind/zones/db.tp.local
# Changer le serial de 2024010101 à 2024010102

# 3. Recharger BIND9
sudo rndc reload
# ou
sudo systemctl reload bind9

# 4. Vérifier la syntaxe du fichier de zone
sudo named-checkzone tp.local /etc/bind/zones/db.tp.local
```

---

### SERVFAIL - Erreur serveur DNS

**Symptôme :**
```
;; ->>HEADER<<- opcode: QUERY, status: SERVFAIL
```

**Solutions :**
```bash
# Vérifier les logs BIND9 (chercher les erreurs)
sudo journalctl -u bind9 | tail -20
sudo tail -f /var/log/syslog | grep named

# Vérifier la configuration principale
sudo named-checkconf

# Vérifier tous les fichiers de zone
sudo named-checkzone tp.local /etc/bind/zones/db.tp.local
sudo named-checkzone 56.168.192.in-addr.arpa /etc/bind/zones/db.56.168.192

# Redémarrer BIND9 proprement
sudo systemctl restart bind9
```

---

### Le serveur DNS ne répond pas

**Symptôme :**
```
;; connection timed out; no servers could be reached
```

**Solutions :**
```bash
# Vérifier que BIND9 est démarré
sudo systemctl status bind9

# Vérifier que BIND9 écoute sur le bon port et IP
ss -ulnp | grep :53
ss -tlnp | grep :53
# Doit afficher 192.168.56.10:53

# Vérifier la configuration listen-on dans named.conf.options
grep listen-on /etc/bind/named.conf.options
# Doit contenir : 192.168.56.10

# Tester localement
dig @127.0.0.1 web1.tp.local
dig @192.168.56.10 web1.tp.local

# Vérifier le firewall
sudo ufw status
sudo ufw allow 53
```

---

### Zone non chargée après modification

**Solution :**
```bash
# TOUJOURS incrémenter le serial avant de recharger
# serial format YYYYMMDDNN (ex: 2024011001)

# Puis recharger
sudo rndc reload tp.local

# Vérifier que la zone est bien chargée
sudo rndc status | grep zones
sudo journalctl -u bind9 | grep "zone tp.local"
```

---

## 🌍 Problèmes Web / Load Balancer

### 502 Bad Gateway

**Symptôme :**
```
502 Bad Gateway
```

**Signification :** Le load balancer ne peut pas joindre les backends.

**Solutions :**
```bash
# 1. Vérifier que les backends sont démarrés
# Sur vm-web1 :
sudo systemctl status apache2
sudo systemctl start apache2

# Sur vm-web2 :
sudo systemctl status nginx
sudo systemctl start nginx

# 2. Tester les backends depuis vm-lb
curl -v http://192.168.56.30:8080
curl -v http://192.168.56.31:8081

# 3. Vérifier la configuration Nginx LB
sudo nginx -t
cat /etc/nginx/conf.d/load_balancer.conf

# 4. Vérifier les logs d'erreur Nginx LB
sudo tail -f /var/log/nginx/lb_error.log
```

---

### Connection refused sur le Load Balancer

**Symptôme :**
```
curl: (7) Failed to connect to 192.168.56.40 port 80
```

**Solutions :**
```bash
# Sur vm-lb : vérifier que Nginx est démarré
sudo systemctl status nginx
sudo systemctl start nginx

# Vérifier que Nginx écoute sur le port 80
ss -tlnp | grep :80

# Vérifier la configuration
sudo nginx -t
sudo systemctl restart nginx
```

---

### Apache ne démarre pas

**Symptôme :**
```
● apache2.service: Main process exited, code=exited, status=1/FAILURE
```

**Solutions :**
```bash
# Voir l'erreur détaillée
sudo journalctl -u apache2 -n 20
sudo apache2ctl configtest

# Problème courant : port déjà utilisé
ss -tlnp | grep :8080

# Vérifier la configuration
sudo apache2ctl -t

# Erreur de syntaxe dans la config
sudo less /var/log/apache2/error.log
```

---

### Page HTML non mise à jour

**Solution :**
```bash
# Sur vm-web1 ou vm-web2
# Vérifier le document root
cat /etc/apache2/sites-enabled/000-default.conf | grep DocumentRoot
# ou
cat /etc/nginx/sites-enabled/default | grep root

# Vérifier les permissions
ls -la /var/www/html/index.html

# Forcer le cache-busting (test)
curl -H "Cache-Control: no-cache" http://192.168.56.30:8080
```

---

## 📁 Problèmes FTP

### 530 Login incorrect

**Symptôme :**
```
530 Login incorrect.
Login failed.
```

**Solutions :**
```bash
# Vérifier que l'utilisateur existe
getent passwd ftpuser1

# Réinitialiser le mot de passe
sudo passwd ftpuser1

# Vérifier que local_enable=YES dans vsftpd.conf
grep local_enable /etc/vsftpd.conf

# Vérifier les logs vsftpd
sudo tail -f /var/log/vsftpd.log
```

---

### 500 OOPS: cannot change directory

**Symptôme :**
```
500 OOPS: cannot change directory:/home/ftpuser1
```

**Solutions :**
```bash
# Vérifier les permissions du répertoire home
ls -la /home/ftpuser1
# Doit être : drwxr-xr-x  ftpuser1 ftpuser1

# Corriger les permissions
sudo chmod 755 /home/ftpuser1
sudo chown ftpuser1:ftpuser1 /home/ftpuser1

# Si chroot est activé
# ajouter allow_writeable_chroot=YES dans vsftpd.conf
grep allow_writeable_chroot /etc/vsftpd.conf
```

---

### 500 OOPS: vsftpd: refusing to run with writable root inside chroot()

**Solution :**
```bash
# Deux options :

# Option 1 : Ajouter dans /etc/vsftpd.conf
allow_writeable_chroot=YES

# Option 2 : Rendre le répertoire home non-writable (et créer un sous-dossier writable)
sudo chmod 555 /home/ftpuser1
sudo mkdir -p /home/ftpuser1/uploads
sudo chown ftpuser1:ftpuser1 /home/ftpuser1/uploads
sudo chmod 755 /home/ftpuser1/uploads

# Redémarrer vsftpd
sudo systemctl restart vsftpd
```

---

### Connection refused sur le port 21

```bash
# Vérifier que vsftpd est démarré
sudo systemctl status vsftpd
sudo systemctl start vsftpd

# Vérifier l'écoute sur le port 21
ss -tlnp | grep :21

# Vérifier les logs
sudo journalctl -u vsftpd -f
```

---

## 🔧 Problèmes réseau généraux

### Les VMs ne se pinguent pas

```bash
# Vérifier l'IP de chaque VM
ip addr show enp0s8

# Vérifier qu'elles sont sur le même réseau
# vm-bastion : 192.168.56.5/24
# vm-services-a : 192.168.56.10/24

# Vérifier dans VirtualBox que toutes les VMs utilisent le même réseau Host-Only
# VirtualBox → VM → Paramètres → Réseau → Adaptateur 2 → Host-Only → vboxnet0

# Tester depuis la machine hôte
ping 192.168.56.5
ping 192.168.56.10
```

---

### Pas d'accès Internet depuis les VMs

```bash
# Vérifier la route par défaut
ip route show
# Doit avoir : default via x.x.x.x dev enp0s3

# Vérifier que l'adaptateur NAT est actif
# VirtualBox → VM → Paramètres → Réseau → Adaptateur 1 → NAT

# Tester la connexion Internet
ping 8.8.8.8
```

---

## ✅ Checklist de diagnostic général

Quand quelque chose ne fonctionne pas, suivre cet ordre :

```
1. Le service est-il démarré ?
   → systemctl status nom_service

2. Le service écoute-t-il sur le bon port/IP ?
   → ss -tlnp | grep :PORT

3. Y a-t-il des erreurs dans les logs ?
   → journalctl -u nom_service -n 50

4. La connectivité réseau est-elle OK ?
   → ping ip_destination
   → nc -zv ip_destination PORT

5. La configuration est-elle valide ?
   → sshd -t (SSH)
   → named-checkconf + named-checkzone (DNS)
   → nginx -t (Nginx)
   → apache2ctl configtest (Apache)

6. Les permissions sont-elles correctes ?
   → ls -la fichiers_config

7. Le firewall bloque-t-il ?
   → ufw status
```
