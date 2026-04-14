# TEMPLATE RAPPORT FINAL - TP Linux Infrastructure Réseau en Binôme

---

**Établissement :** ___________________________
**Formation :** ___________________________
**Enseignant :** ___________________________
**Date :** ___________________________

---

**Étudiant A :** ___________________________
**Étudiant B :** ___________________________

---

## 1. Résumé exécutif

*[Écrire ici un résumé de 10-15 lignes décrivant ce que vous avez accompli dans ce TP.
Mentionner les services déployés, les difficultés rencontrées et ce que vous avez appris.]*

---

## 2. Architecture implémentée

### 2.1 Schéma réseau

```
[Coller ici votre schéma réseau avec les IPs réelles utilisées]

Exemple :
                    RÉSEAU HOST-ONLY vboxnet0 (192.168.56.0/24)
                              │
       ┌──────────────────────┼────────────────────────┐
       │                      │                        │
[vm-bastion]           [vm-services-a]            [vm-lb]
192.168.56.5           192.168.56.10          192.168.56.40
   SSH:22                DNS:53                  HTTP:80
                          FTP:21                    │
                                              ┌─────┴─────┐
                                         [vm-web1]   [vm-web2]
                                         192.168.56.30 192.168.56.31
                                         Apache:8080  Nginx:8081
```

### 2.2 Tableau des machines virtuelles

| VM | Rôle | IP | OS | RAM | Services |
|----|------|----|----|-----|---------|
| vm-bastion | Bastion SSH | 192.168.56.__ | Debian 12 | __ Mo | OpenSSH |
| vm-services-a | DNS + FTP | 192.168.56.__ | Debian 12 | __ Mo | BIND9, vsftpd |
| vm-web1 | Serveur Web 1 | 192.168.56.__ | Debian 12 | __ Mo | Apache2 |
| vm-web2 | Serveur Web 2 | 192.168.56.__ | Debian 12 | __ Mo | Nginx |
| vm-lb | Load Balancer | 192.168.56.__ | Debian 12 | __ Mo | Nginx LB |

---

## 3. Configuration des serveurs

### 3.1 Bastion SSH (Étudiant A)

**Fichier `/etc/ssh/sshd_config` (extraits importants) :**

```
[Coller ici les lignes modifiées de votre sshd_config]
PasswordAuthentication no
PubkeyAuthentication yes
PermitRootLogin no
MaxAuthTries 3
...
```

**Clé RSA générée :**
- Type : RSA 4096 bits
- Fichier : ~/.ssh/tp_linux_key
- Clé publique déployée dans : /home/etudiant/.ssh/authorized_keys

**Résultat des tests :**
- [ ] Connexion par clé : ✅ Fonctionnelle
- [ ] Blocage mot de passe : ✅ Refusé
- [ ] Jump SSH : ✅ Fonctionnel

---

### 3.2 Serveur DNS BIND9 (Étudiant A)

**Configuration `/etc/bind/named.conf.options` (extraits) :**

```
[Coller ici votre configuration]
listen-on { 127.0.0.1; 192.168.56.10; };
forwarders { 8.8.8.8; 8.8.4.4; };
...
```

**Enregistrements de zone tp.local :**

| Nom | Type | Valeur |
|-----|------|--------|
| dns.tp.local | A | 192.168.56.__ |
| bastion.tp.local | A | 192.168.56.__ |
| web1.tp.local | A | 192.168.56.__ |
| web2.tp.local | A | 192.168.56.__ |
| www.tp.local | A | 192.168.56.__ |

**Résultats des tests DNS :**

```bash
$ dig @192.168.56.10 web1.tp.local +short
[Coller ici le résultat réel]

$ dig @192.168.56.10 www.tp.local +short
[Coller ici le résultat réel]

$ dig @192.168.56.10 -x 192.168.56.30 +short
[Coller ici le résultat réel]
```

---

### 3.3 Serveur FTP vsftpd (Étudiant A)

**Configuration `/etc/vsftpd.conf` (extraits) :**

```
[Coller ici les paramètres importants de votre vsftpd.conf]
anonymous_enable=NO
local_enable=YES
write_enable=YES
chroot_local_user=YES
...
```

**Utilisateurs créés :**
- ftpuser1 : répertoire /home/ftpuser1
- ftpuser2 : répertoire /home/ftpuser2

**Résultats des tests FTP :**

```
[Coller ici la sortie de votre session FTP de test]
```

---

### 3.4 Serveurs Web (Étudiant B)

**Serveur Web 1 - Apache2 (vm-web1:8080) :**

```bash
$ curl -I http://192.168.56.30:8080
[Coller ici la sortie réelle]
```

**Serveur Web 2 - Nginx (vm-web2:8081) :**

```bash
$ curl -I http://192.168.56.31:8081
[Coller ici la sortie réelle]
```

---

### 3.5 Load Balancer Nginx (Étudiant B)

**Configuration `/etc/nginx/conf.d/load_balancer.conf` :**

```nginx
[Coller ici votre configuration complète du load balancer]
```

**Résultats du test de répartition (10 requêtes) :**

```
Requête 1 : [Serveur Web __]
Requête 2 : [Serveur Web __]
Requête 3 : [Serveur Web __]
...
Requête 10 : [Serveur Web __]
```

**Test de haute disponibilité :**
```
[Décrire les résultats du test quand un backend est arrêté]
```

---

## 4. Résultats des tests

### 4.1 Tableau de synthèse des tests

| Test | Description | Résultat | Remarques |
|------|-------------|----------|-----------|
| SSH-01 | Connexion bastion par clé | ✅/❌ | |
| SSH-02 | Blocage mot de passe | ✅/❌ | |
| SSH-03 | Jump SSH | ✅/❌ | |
| DNS-01 | Résolution web1.tp.local | ✅/❌ | |
| DNS-02 | Résolution www.tp.local | ✅/❌ | |
| DNS-03 | Résolution inverse | ✅/❌ | |
| DNS-04 | Forwarder externe | ✅/❌ | |
| WEB-01 | Apache:8080 accessible | ✅/❌ | |
| WEB-02 | Nginx:8081 accessible | ✅/❌ | |
| LB-01 | LB:80 accessible | ✅/❌ | |
| LB-02 | Round-robin vérifié | ✅/❌ | |
| LB-03 | HA (panne d'un backend) | ✅/❌ | |
| FTP-01 | Connexion ftpuser1 | ✅/❌ | |
| FTP-02 | Upload fichier | ✅/❌ | |
| FTP-03 | Download fichier | ✅/❌ | |
| FTP-04 | Refus anonyme | ✅/❌ | |

---

## 5. Analyse technique

### 5.1 Analyse du Bastion SSH

**Avantages observés :**

1. *[Décrire les avantages constatés]*
2. *[Ex: Centralisation des logs d'authentification]*
3. *[Ex: Réduction de la surface d'attaque]*

**Limitations identifiées :**

1. *[Ex: Single Point of Failure - si le bastion tombe, tout est inaccessible]*
2. *[Décrire d'autres limitations]*

**Propositions d'amélioration :**

1. *[Ex: Mettre en place un bastion secondaire pour la haute disponibilité]*
2. *[Ex: Ajouter fail2ban pour bloquer les tentatives de brute force]*
3. *[Ex: Configurer le port knocking pour masquer le port SSH]*

---

### 5.2 Analyse du DNS

**Avantages :**

1. *[Ex: Abstraction des IPs - modification sans impacter les clients]*
2. *[Ex: Convivialité des noms par rapport aux IPs]*

**Limitations :**

1. *[Ex: SPOF - si BIND9 tombe, la résolution de noms est impossible]*
2. *[Ex: TTL à configurer avec précaution]*

**Propositions d'amélioration :**

1. *[Ex: Configurer un DNS slave pour la redondance]*
2. *[Ex: Implémenter DNSSEC pour sécuriser les réponses DNS]*

---

### 5.3 Analyse du Load Balancer

**Avantages :**

1. *[Ex: Répartition de la charge entre les serveurs]*
2. *[Ex: Haute disponibilité - un backend peut tomber sans interruption]*

**Métriques de performance :**

*[Coller ici les résultats d'Apache Benchmark si vous avez fait le test]*
```
Requests per second: __ [#/sec]
Time per request: __ [ms]
Failed requests: __
```

**Limitations :**

1. *[Ex: Configuration round-robin non adaptée si les serveurs ont des capacités différentes]*

**Propositions d'amélioration :**

1. *[Ex: Utiliser least_conn pour un meilleur équilibrage]*
2. *[Ex: Ajouter des health checks actifs (Nginx Plus ou HAProxy)]*
3. *[Ex: Mettre en place une session persistence (IP hash)]*

---

### 5.4 Analyse du FTP

**Configuration mise en place :**
- Accès anonyme désactivé
- Chroot activé (confinement des utilisateurs)
- Mode passif configuré

**Risques de sécurité :**

1. **Transmission en clair** : *[Expliquer pourquoi c'est un problème]*
2. **Ports passifs** : *[Expliquer la surface d'attaque]*

**Propositions d'amélioration :**

1. **Court terme** : Migrer vers SFTP (déjà disponible via OpenSSH)
2. **Moyen terme** : Configurer FTPS avec certificat TLS
3. **Long terme** : Remplacer FTP par des solutions modernes (SFTP, rsync, HTTPS upload)

---

## 6. Difficultés rencontrées et solutions

| Problème rencontré | Service | Solution appliquée |
|-------------------|---------|-------------------|
| *[Ex: Permission denied publickey]* | SSH | *[Correction des permissions .ssh]* |
| *[Ex: Zone non rechargée]* | DNS | *[Incrémentation du serial]* |
| *[Ajouter vos vrais problèmes]* | | |

---

## 7. Conclusion

### Ce que nous avons appris

*[Décrire les compétences acquises pendant ce TP. Ex:]*
- *Configuration d'un bastion SSH sécurisé*
- *Gestion des zones DNS avec BIND9*
- *Mise en place d'un load balancer avec Nginx*
- *Travail en équipe sur une infrastructure commune*

### Appréciation globale

*[Donner votre avis sur le TP : difficulté, intérêt pédagogique, points à améliorer]*

---

## 8. Annexes

### Annexe A : Fichier sshd_config complet

```
[Coller ici votre fichier /etc/ssh/sshd_config complet]
```

### Annexe B : Fichiers de zone DNS

**Zone directe (/etc/bind/zones/db.tp.local) :**
```
[Coller ici votre zone DNS complète]
```

**Zone inverse (/etc/bind/zones/db.56.168.192) :**
```
[Coller ici votre zone inverse complète]
```

### Annexe C : Configuration vsftpd.conf

```
[Coller ici votre vsftpd.conf complet]
```

### Annexe D : Configuration Load Balancer Nginx

```nginx
[Coller ici votre nginx load_balancer.conf complet]
```

### Annexe E : Logs de tests

```
[Coller ici les logs importants collectés pendant les tests]
```
