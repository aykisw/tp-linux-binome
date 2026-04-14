# 8 - Référence Rapide des Commandes

---

## 🔑 Commandes SSH

```bash
# Générer une paire de clés RSA 4096 bits
ssh-keygen -t rsa -b 4096 -C "commentaire" -f ~/.ssh/ma_cle

# Copier la clé publique vers un serveur
ssh-copy-id -i ~/.ssh/ma_cle.pub utilisateur@192.168.56.5

# Se connecter avec une clé spécifique
ssh -i ~/.ssh/ma_cle utilisateur@192.168.56.5

# Connexion via un bastion (jump host)
ssh -J utilisateur@bastion:22 utilisateur@192.168.56.10

# Connexion verbose (débogage)
ssh -v utilisateur@192.168.56.5
ssh -vv utilisateur@192.168.56.5   # Plus verbeux

# Vérifier la syntaxe de sshd_config
sudo sshd -t

# Recharger SSH sans couper les sessions actives
sudo systemctl reload ssh

# Afficher les clés chargées dans l'agent SSH
ssh-add -l

# Ajouter une clé à l'agent SSH
ssh-add ~/.ssh/ma_cle

# Supprimer une clé d'hôte connue (Host key changed)
ssh-keygen -R 192.168.56.5

# Tester la connectivité SSH (port ouvert ?)
nc -zv 192.168.56.5 22

# Voir les logs SSH en temps réel
sudo journalctl -u ssh -f
sudo tail -f /var/log/auth.log

# SCP : copier un fichier via SSH
scp -i ~/.ssh/ma_cle fichier.txt utilisateur@192.168.56.5:/tmp/
scp -r dossier/ utilisateur@192.168.56.5:/home/utilisateur/

# Tunnel SSH (port forwarding)
ssh -L 8080:192.168.56.30:8080 utilisateur@192.168.56.5
```

---

## 🌐 Commandes DNS (dig, nslookup, named)

### dig - Outil de diagnostic DNS

```bash
# Résolution simple
dig web1.tp.local
dig @192.168.56.10 web1.tp.local      # Utiliser un serveur DNS spécifique

# Afficher uniquement l'IP (+short)
dig @192.168.56.10 web1.tp.local +short

# Résolution inverse (IP → nom)
dig -x 192.168.56.30
dig @192.168.56.10 -x 192.168.56.30 +short

# Types d'enregistrements spécifiques
dig @192.168.56.10 tp.local MX        # Enregistrements mail
dig @192.168.56.10 tp.local NS        # Serveurs de noms
dig @192.168.56.10 tp.local SOA       # Start of Authority
dig @192.168.56.10 web1 CNAME         # Alias

# Mode trace (voir tous les sauts DNS)
dig +trace web1.tp.local

# Statistiques de réponse
dig @192.168.56.10 web1.tp.local +stats

# Tous les enregistrements d'une zone
dig @192.168.56.10 tp.local ANY
```

### nslookup - Alternative à dig

```bash
# Résolution simple
nslookup web1.tp.local
nslookup web1.tp.local 192.168.56.10   # Avec DNS spécifique

# Résolution inverse
nslookup 192.168.56.30

# Mode interactif
nslookup
> server 192.168.56.10
> web1.tp.local
> set type=MX
> tp.local
> exit
```

### named - Administration BIND9

```bash
# Vérifier la configuration BIND9
sudo named-checkconf

# Vérifier un fichier de zone
sudo named-checkzone tp.local /etc/bind/zones/db.tp.local
sudo named-checkzone 56.168.192.in-addr.arpa /etc/bind/zones/db.56.168.192

# Recharger les zones sans redémarrer BIND9
sudo rndc reload

# Recharger une zone spécifique
sudo rndc reload tp.local

# Vider le cache DNS
sudo rndc flush

# Statut BIND9
sudo rndc status

# Démarrer/Arrêter/Redémarrer BIND9
sudo systemctl start bind9
sudo systemctl stop bind9
sudo systemctl restart bind9
sudo systemctl reload bind9

# Logs BIND9
sudo journalctl -u bind9 -f
sudo tail -f /var/log/syslog | grep named
```

---

## 📁 Commandes FTP

```bash
# Connexion FTP interactive
ftp 192.168.56.10

# Commandes dans le mode interactif FTP :
# ls, dir          → lister les fichiers
# cd répertoire    → changer de répertoire
# pwd              → répertoire courant
# get fichier      → télécharger
# put fichier      → uploader
# mget *.txt       → télécharger plusieurs fichiers
# mput *.txt       → uploader plusieurs fichiers
# ascii            → mode texte
# binary           → mode binaire (pour fichiers non-texte)
# passive          → activer/désactiver le mode passif
# bye, quit, exit  → quitter

# FTP non-interactif (script)
ftp -n 192.168.56.10 << 'EOF'
user ftpuser1 monmotdepasse
cd uploads
put /tmp/fichier.txt
ls
bye
EOF

# Vérifier les logs vsftpd
sudo tail -f /var/log/vsftpd.log

# Tester la connexion FTP
nc -zv 192.168.56.10 21
```

---

## 🌍 Commandes Web (curl, wget)

### curl

```bash
# GET basique
curl http://192.168.56.40/

# Afficher seulement le code HTTP
curl -s -o /dev/null -w "%{http_code}" http://192.168.56.40/

# Afficher les en-têtes HTTP (sans le corps)
curl -I http://192.168.56.40/

# Afficher les en-têtes ET le corps
curl -i http://192.168.56.40/

# Verbose (débogage complet)
curl -v http://192.168.56.40/

# Suivre les redirections
curl -L http://192.168.56.40/

# Envoyer un POST
curl -X POST -d "param=valeur" http://192.168.56.40/api

# Avec en-têtes personnalisés
curl -H "Accept: application/json" http://192.168.56.40/

# Télécharger un fichier
curl -O http://192.168.56.40/fichier.txt
curl -o /tmp/sauvegarde.html http://192.168.56.40/

# Test de performance
curl -s -w "DNS: %{time_namelookup}s | Connect: %{time_connect}s | Total: %{time_total}s\n" \
    -o /dev/null http://192.168.56.40/
```

### wget

```bash
# Télécharger une page
wget http://192.168.56.40/

# Afficher le contenu sans sauvegarder
wget -qO- http://192.168.56.40/

# Télécharger récursivement
wget -r http://192.168.56.40/

# Test de disponibilité
wget -q --spider http://192.168.56.40/
echo $?    # 0 = accessible, autre = erreur
```

---

## 🔧 Commandes réseau

### ping

```bash
ping 192.168.56.30                    # Ping continu
ping -c 4 192.168.56.30               # 4 paquets seulement
ping -i 0.2 192.168.56.30             # Intervalle 0.2 seconde
ping -c 4 web1.tp.local               # Ping par nom DNS
```

### ss (Socket Statistics - remplace netstat)

```bash
# Lister tous les ports en écoute
ss -tlnp                    # TCP en écoute, avec PID
ss -ulnp                    # UDP en écoute, avec PID
ss -tlnp | grep :80         # Filtrer sur port 80
ss -tlnp | grep :22         # Vérifier SSH

# Connexions établies
ss -tn                      # TCP établies
ss -an                      # Toutes les connexions
```

### netstat (ancien, mais disponible)

```bash
# Installer si absent
sudo apt install net-tools

# Ports en écoute
sudo netstat -tlnp
sudo netstat -ulnp

# Connexions actives
sudo netstat -an | grep ESTABLISHED
```

### traceroute / tracepath

```bash
# Tracer le chemin réseau
traceroute 192.168.56.40
tracepath 192.168.56.40    # Plus simple, sans sudo

# Tracer avec noms DNS
traceroute -n 192.168.56.40    # -n = sans résolution DNS (plus rapide)
```

### ip / ifconfig

```bash
# Afficher les interfaces réseau
ip addr show
ip a                        # Raccourci
ifconfig                    # Ancien (nécessite net-tools)

# Afficher la table de routage
ip route show
ip r                        # Raccourci
route -n                    # Ancien

# Ajouter une route temporaire
sudo ip route add 10.0.0.0/8 via 192.168.56.1

# Informations sur une interface
ip link show enp0s8
```

---

## 🛠️ Commandes utiles (administration)

```bash
# Gestion des services (systemd)
sudo systemctl start    nom_service
sudo systemctl stop     nom_service
sudo systemctl restart  nom_service
sudo systemctl reload   nom_service    # Recharger config sans couper
sudo systemctl enable   nom_service    # Démarrage automatique
sudo systemctl disable  nom_service
sudo systemctl status   nom_service
sudo systemctl is-active nom_service   # Vérifier si actif

# Logs systemd
sudo journalctl -u nom_service         # Logs du service
sudo journalctl -u nom_service -f      # En temps réel
sudo journalctl -u nom_service --since "1 hour ago"
sudo journalctl -xe                    # Dernières erreurs système

# Gestion des fichiers
sudo cp fichier fichier.bak            # Toujours sauvegarder avant modification
sudo diff fichier.original fichier     # Voir les différences
sudo less /var/log/syslog              # Lire un fichier long

# Permissions
sudo chown utilisateur:groupe fichier  # Changer propriétaire
sudo chmod 600 fichier                 # Permissions (600=propriétaire seul)
sudo chmod 755 répertoire              # Permissions répertoire

# Processus
ps aux | grep nom_processus            # Trouver un processus
sudo kill -9 PID                       # Tuer un processus
htop                                   # Moniteur de ressources interactif
top                                    # Version basique

# Réseau
sudo ufw status                        # Statut du firewall UFW
sudo ufw allow 22/tcp                  # Ouvrir le port 22
sudo ufw allow from 192.168.56.0/24   # Autoriser tout un réseau
sudo ufw deny 21/tcp                   # Bloquer le port 21
```

---

## 📋 Exemples combinés d'utilisation

```bash
# Vérifier qu'un service fonctionne et écoute sur le bon port
sudo systemctl status apache2 && ss -tlnp | grep :8080

# Boucle de test round-robin
for i in $(seq 1 10); do
    curl -s http://192.168.56.40/ | grep -o 'Serveur [0-9]*'
done

# Analyser les connexions SSH en cours
sudo ss -tnp | grep :22

# Voir tous les services qui écoutent sur le réseau
ss -tlnp | grep -v "127.0.0.1"
```
