# 6 - Tests Complets et Validation

**Durée estimée : 2-3 heures**

Exécutez ces tests **dans l'ordre** après avoir terminé la configuration des deux étudiants.

---

## 🧪 Test 1 : SSH via Bastion

### 1.1 Connexion directe au Bastion

```bash
# Depuis la machine hôte
ssh -i ~/.ssh/tp_linux_key etudiant@192.168.56.5

# Résultat attendu : connexion réussie, pas de demande de mot de passe
```

**Validation :**
```
Welcome to Debian GNU/Linux 12 (bookworm)
Last login: Mon Jan 10 14:30:00 2024 from 192.168.56.1
etudiant@vm-bastion:~$
```

### 1.2 Test du blocage mot de passe

```bash
# Tenter une connexion sans la clé (doit échouer)
ssh etudiant@192.168.56.5
# Doit retourner : Permission denied (publickey).
```

### 1.3 Jump SSH via Bastion

```bash
# Se connecter à vm-services-a via le bastion
ssh -J etudiant@192.168.56.5 etudiant@192.168.56.10

# Ou si ~/.ssh/config est configuré :
ssh services-a
```

### 1.4 Vérification du log d'authentification

Sur **vm-bastion** :

```bash
sudo grep "Accepted publickey" /var/log/auth.log | tail -5
# Exemple de sortie :
# Jan 10 14:30:00 vm-bastion sshd[1234]: Accepted publickey for etudiant from 192.168.56.1
```

---

## 🧪 Test 2 : Résolution DNS

### 2.1 Résolution directe (nom → IP)

Depuis **vm-services-a** :

```bash
dig @127.0.0.1 web1.tp.local +short
# Attendu : 192.168.56.30

dig @127.0.0.1 web2.tp.local +short
# Attendu : 192.168.56.31

dig @127.0.0.1 www.tp.local +short
# Attendu : 192.168.56.40

dig @127.0.0.1 bastion.tp.local +short
# Attendu : 192.168.56.5

dig @127.0.0.1 ftp.tp.local +short
# Attendu : 192.168.56.10
```

### 2.2 Résolution inverse (IP → nom)

```bash
dig @127.0.0.1 -x 192.168.56.30 +short
# Attendu : web1.tp.local.

dig @127.0.0.1 -x 192.168.56.40 +short
# Attendu : www.tp.local.
```

### 2.3 Test des enregistrements MX

```bash
dig @127.0.0.1 tp.local MX +short
# Attendu : 10 mail.tp.local.
```

### 2.4 Test de résolution externe (forwarder)

```bash
dig @127.0.0.1 google.com +short
# Doit retourner des IPs Google (via forwarder 8.8.8.8)
```

### 2.5 Test depuis une autre VM

Sur **vm-bastion** (avec DNS configuré sur 192.168.56.10) :

```bash
# S'assurer que /etc/resolv.conf contient :
cat /etc/resolv.conf
# nameserver 192.168.56.10

# Tester
nslookup web1.tp.local
# Server: 192.168.56.10
# Address: 192.168.56.10#53
# Name: web1.tp.local
# Address: 192.168.56.30
```

---

## 🧪 Test 3 : Serveurs Web individuels

### 3.1 Test Serveur Web 1 (Apache - 192.168.56.30:8080)

```bash
# Test HTTP basique
curl -s -o /dev/null -w "%{http_code}" http://192.168.56.30:8080
# Attendu : 200

# Test du contenu
curl -s http://192.168.56.30:8080 | grep -o "Serveur Web [0-9]*"
# Attendu : Serveur Web 1

# Test avec en-têtes
curl -I http://192.168.56.30:8080
# Attendu : Server: Apache/2.4.x (Debian)
```

### 3.2 Test Serveur Web 2 (Nginx - 192.168.56.31:8081)

```bash
# Test HTTP basique
curl -s -o /dev/null -w "%{http_code}" http://192.168.56.31:8081
# Attendu : 200

# Test du contenu
curl -s http://192.168.56.31:8081 | grep -o "Serveur Web [0-9]*"
# Attendu : Serveur Web 2

# Test avec en-têtes
curl -I http://192.168.56.31:8081
# Attendu : Server: nginx/1.x.x
```

---

## 🧪 Test 4 : Load Balancer et répartition

### 4.1 Accès via le Load Balancer

```bash
curl -s -o /dev/null -w "%{http_code}" http://192.168.56.40
# Attendu : 200
```

### 4.2 Test de répartition round-robin

```bash
# Script de test de répartition
for i in $(seq 1 10); do
    result=$(curl -s http://192.168.56.40 | grep -o 'Serveur Web [0-9]*')
    echo "Requête $i : $result"
done
```

Résultat attendu :
```
Requête 1 : Serveur Web 1
Requête 2 : Serveur Web 2
Requête 3 : Serveur Web 1
Requête 4 : Serveur Web 2
Requête 5 : Serveur Web 1
...
```

### 4.3 Test de haute disponibilité

```bash
# Sur vm-web1 : arrêter Apache
sudo systemctl stop apache2

# Depuis la machine hôte : les requêtes doivent aller vers Serveur 2
for i in $(seq 1 5); do
    result=$(curl -s http://192.168.56.40 | grep -o 'Serveur Web [0-9]*')
    echo "Requête $i : $result"
done
# Toutes doivent retourner : Serveur Web 2

# Redémarrer Apache sur vm-web1
sudo systemctl start apache2
```

### 4.4 Vérification des logs du LB

```bash
# Sur vm-lb
sudo tail -20 /var/log/nginx/lb_access.log
```

---

## 🧪 Test 5 : FTP - Transfert de fichiers

### 5.1 Connexion FTP

```bash
# Depuis vm-bastion
ftp 192.168.56.10
```

```
Connected to 192.168.56.10.
220 Bienvenue sur le serveur FTP du TP Linux
Name (192.168.56.10:etudiant): ftpuser1
331 Please specify the password.
Password: ftp123
230 Login successful.
Remote system type is UNIX.
Using binary mode to transfer files.
ftp>
```

### 5.2 Upload de fichier

```bash
# Créer un fichier de test
echo "Test FTP - $(date)" > /tmp/test_upload.txt

# Se connecter et uploader
ftp -n 192.168.56.10 << 'EOF'
user ftpuser1 ftp123
cd uploads
put /tmp/test_upload.txt
ls
bye
EOF
```

### 5.3 Download de fichier

```bash
# Récupérer le fichier uploadé
ftp -n 192.168.56.10 << 'EOF'
user ftpuser1 ftp123
cd uploads
get test_upload.txt /tmp/test_download.txt
bye
EOF

# Vérifier le fichier téléchargé
cat /tmp/test_download.txt
```

### 5.4 Test de refus de l'accès anonyme

```bash
ftp 192.168.56.10
# Name: anonymous
# Attendu : 530 Permission denied.
```

---

## 🧪 Test 6 : Flux d'accès complet

Ce test simule un scénario complet d'utilisation de l'infrastructure.

### Scénario : Accès web via bastion et DNS

```bash
# 1. Configurer le DNS sur vm-bastion
echo "nameserver 192.168.56.10" | sudo tee /etc/resolv.conf

# 2. Vérifier la résolution DNS
nslookup www.tp.local
# Doit retourner 192.168.56.40

# 3. Accéder au load balancer via le nom DNS
curl -s http://www.tp.local | grep "Serveur Web"

# 4. Répéter 4 fois pour voir le round-robin
for i in 1 2 3 4; do
    curl -s http://www.tp.local | grep "Serveur Web"
done
```

### Scénario complet documenté

```
[Machine Hôte]
    │
    │ 1. ssh -i tp_linux_key etudiant@192.168.56.5
    ▼
[Bastion SSH] ──── Connexion authentifiée par clé RSA
    │
    │ 2. ssh -J bastion etudiant@192.168.56.10
    ▼
[vm-services-a] ──── DNS répond aux requêtes tp.local
    │
    │ 3. dig www.tp.local → 192.168.56.40
    ▼
[Load Balancer] ──── Reçoit la requête HTTP sur :80
    │
    │ 4. Distribue en round-robin
    ├──────────────────────┐
    ▼                      ▼
[Web1 Apache:8080]    [Web2 Nginx:8081]
```

---

## ✅ Checklist finale

### SSH / Bastion
- [ ] `ssh bastion` fonctionne (connexion par clé)
- [ ] Tentative de connexion par mot de passe échoue
- [ ] Jump SSH vers autres VMs fonctionne
- [ ] Logs auth.log montrent les connexions

### DNS
- [ ] `dig web1.tp.local` → 192.168.56.30
- [ ] `dig www.tp.local` → 192.168.56.40
- [ ] `dig -x 192.168.56.30` → web1.tp.local
- [ ] `dig google.com` fonctionne (forwarder)

### Serveurs Web
- [ ] `curl http://192.168.56.30:8080` → HTML Serveur 1
- [ ] `curl http://192.168.56.31:8081` → HTML Serveur 2
- [ ] En-têtes Apache confirmés sur web1
- [ ] En-têtes Nginx confirmés sur web2

### Load Balancer
- [ ] `curl http://192.168.56.40` → 200 OK
- [ ] 10 requêtes alternent entre les serveurs
- [ ] Arrêt d'un backend → l'autre continue
- [ ] Logs LB enregistrent toutes les requêtes

### FTP
- [ ] Connexion ftpuser1 réussie
- [ ] Upload d'un fichier réussi
- [ ] Download d'un fichier réussi
- [ ] Connexion anonyme refusée

---

## 📊 Logs de référence

### Log SSH correct
```
Jan 10 14:30:01 vm-bastion sshd[1234]: Accepted publickey for etudiant from 192.168.56.1 port 52234 ssh2
```

### Log DNS correct
```
Jan 10 14:30:05 vm-services-a named[5678]: client @0x7f... 192.168.56.1#53042 (web1.tp.local): query: web1.tp.local IN A +E(0)D (192.168.56.10)
```

### Log Load Balancer correct
```
192.168.56.1 - - [10/Jan/2024:14:30:10 +0100] "GET / HTTP/1.1" 200 1024 "-" "curl/7.88.1"
```

### Log FTP correct
```
Mon Jan 10 14:30:15 2024 [pid 9012] CONNECT: Client "192.168.56.5"
Mon Jan 10 14:30:16 2024 [pid 9012] [ftpuser1] LOGIN OK
Mon Jan 10 14:30:20 2024 [pid 9012] [ftpuser1] OK UPLOAD: Client "192.168.56.5", "/home/ftpuser1/uploads/test_upload.txt"
```
