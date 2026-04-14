# 10 - Planning Détaillé sur 3 Jours

---

## Vue d'ensemble

| Jour | Matin (3-4h) | Après-midi (3-4h) | Livrables |
|------|-------------|-------------------|-----------|
| Jour 1 | Planification + Setup | Config initiale VMs | VMs prêtes, plan validé |
| Jour 2 | A: DNS \| B: Web | A: FTP \| B: LB | Services configurés |
| Jour 3 | Tests d'intégration | Analyse + Rapport | Rapport final |

---

## 📅 Jour 1 Matin (3 heures) - Planification

### Heure 1 : Lecture et compréhension (en binôme)

```
☐ 09:00 - Lire GUIDE_COMPLET.md ensemble
☐ 09:15 - Lire 1-INTRODUCTION.md
☐ 09:30 - Lire 3-PLANIFICATION.md
☐ 09:45 - Valider le plan d'adressage IP
```

### Heure 2 : Répartition et préparation

```
☐ 10:00 - Attribuer les rôles (Étudiant A et B)
☐ 10:10 - Étudiant A lit 4-ETUDIANT_A_GUIDE.md (sections en-tête)
☐ 10:10 - Étudiant B lit 5-ETUDIANT_B_GUIDE.md (sections en-tête)
☐ 10:30 - Discuter des dépendances (A fournit DNS à B, etc.)
☐ 10:45 - Télécharger les ISOs si pas encore fait
```

### Heure 3 : Installation VirtualBox

```
☐ 11:00 - Installer VirtualBox (si pas encore installé)
☐ 11:15 - Créer le réseau Host-Only (192.168.56.0/24)
☐ 11:30 - Créer les premières VMs (vm-bastion minimum)
☐ 11:45 - Point de situation et ajustements
```

**🏁 Livrable Jour 1 Matin :** Plan réseau documenté, VirtualBox prêt

---

## 📅 Jour 1 Après-midi (4 heures) - Configuration initiale

### Étudiant A et B travaillent en parallèle

```
Étudiant A                          Étudiant B
─────────────────────────────────   ─────────────────────────────────
13:00 Installer Debian sur          13:00 Installer Debian sur
      vm-bastion                          vm-web1

13:45 Configurer réseau vm-bastion  13:45 Configurer réseau vm-web1
      (IP fixe 192.168.56.5)               (IP fixe 192.168.56.30)

14:30 Installer SSH, mise à jour    14:30 Créer vm-web2, installer Debian
      sudo apt update && upgrade          vm-web2 IP: 192.168.56.31

15:00 Créer vm-services-a          15:00 Installer Debian sur vm-lb
      IP: 192.168.56.10                   IP: 192.168.56.40

16:00 Test ping entre toutes les VMs (en binôme)
16:30 Vérifier SSH accessible sur chaque VM
17:00 Bilan de fin de journée
```

**🏁 Livrable Jour 1 Après-midi :**
- Toutes les VMs créées et démarrées
- Toutes les IPs configurées
- Ping entre toutes les VMs fonctionnel
- SSH accessible sur chaque VM

---

## 📅 Jour 2 Matin (4 heures) - Services principaux

### Étudiant A : Configuration DNS

```
08:30 Lire Partie 2 de 4-ETUDIANT_A_GUIDE.md
09:00 Installer BIND9 sur vm-services-a
09:30 Configurer named.conf.options (forwarders, listen-on)
10:00 Configurer named.conf.local (zones tp.local et inverse)
10:30 Créer /etc/bind/zones/db.tp.local
11:00 Créer /etc/bind/zones/db.56.168.192
11:30 Tests : named-checkconf, named-checkzone
12:00 Tests : dig @192.168.56.10 web1.tp.local
```

### Étudiant B : Serveurs Web

```
08:30 Lire Partie 1 de 5-ETUDIANT_B_GUIDE.md
09:00 Installer Apache2 sur vm-web1
09:30 Configurer Apache sur port 8080
10:00 Créer page HTML Serveur 1 (rouge, Apache)
10:30 Installer Nginx sur vm-web2
11:00 Configurer Nginx sur port 8081
11:30 Créer page HTML Serveur 2 (vert, Nginx)
12:00 Tests : curl http://192.168.56.30:8080 et :8081
```

**🏁 Livrable Jour 2 Matin :**
- DNS interne fonctionnel (toutes les résolutions OK)
- Serveurs web individuels accessibles et identifiables
- Tests unitaires validés

---

## 📅 Jour 2 Après-midi (4 heures) - Services secondaires

### Étudiant A : Configuration FTP

```
13:00 Lire Partie 3 de 4-ETUDIANT_A_GUIDE.md
13:30 Installer vsftpd sur vm-services-a
14:00 Configurer vsftpd.conf (chroot, passif, logs)
14:30 Créer utilisateurs FTP (ftpuser1, ftpuser2)
15:00 Tests de connexion FTP
15:30 Test d'upload et download de fichiers
16:00 Documenter les tests
16:30 Aider Étudiant B si nécessaire
```

### Étudiant B : Load Balancer

```
13:00 Lire Partie 2 de 5-ETUDIANT_B_GUIDE.md
13:30 Installer Nginx sur vm-lb
14:00 Créer /etc/nginx/conf.d/load_balancer.conf
14:30 Configurer upstream avec web1:8080 et web2:8081
15:00 Test : curl http://192.168.56.40/
15:30 Test round-robin : 10 requêtes, vérifier alternance
16:00 Test HA : arrêter web1, vérifier que web2 prend le relais
16:30 Documenter les tests
```

**🏁 Livrable Jour 2 Après-midi :**
- FTP fonctionnel avec upload/download testé
- Load Balancer avec round-robin vérifié
- Test de haute disponibilité réussi

---

## 📅 Jour 3 Matin (3 heures) - Tests d'intégration

### 9h00 - 12h00 : Tests complets

```
☐ 09:00 Lire 6-TESTS_COMPLETS.md
☐ 09:15 Test 1 : SSH via Bastion (connexion par clé)
☐ 09:30 Test 2 : DNS (toutes les résolutions)
☐ 09:45 Test 3 : Serveurs Web individuels
☐ 10:00 Test 4 : Load Balancer et répartition
☐ 10:30 Test 5 : FTP upload et download
☐ 11:00 Test 6 : Flux complet (DNS → LB → Web)
☐ 11:30 Corriger les problèmes trouvés
☐ 12:00 Valider la checklist finale de 6-TESTS_COMPLETS.md
```

**🏁 Livrable Jour 3 Matin :** Tous les tests de 6-TESTS_COMPLETS.md validés

---

## 📅 Jour 3 Après-midi (3 heures) - Analyse et Rapport

### 13h00 - 16h00 : Rédaction

```
☐ 13:00 Lire 7-ANALYSE_RAPPORT.md
☐ 13:15 Collecter les métriques (temps de réponse, logs)
☐ 13:30 Remplir TEMPLATE_RAPPORT.md

  Étudiant A rédige :
  ☐ 14:00 Section Bastion SSH (analyse sécurité)
  ☐ 14:30 Section DNS (avantages, limitations)
  ☐ 15:00 Section FTP (risques, améliorations)

  Étudiant B rédige :
  ☐ 14:00 Section Serveurs Web (configuration, logs)
  ☐ 14:30 Section Load Balancer (algorithmes, HA)
  ☐ 15:00 Section Conclusion et recommandations

☐ 15:30 Fusionner et relire le rapport ensemble
☐ 16:00 Relecture finale et corrections
```

**🏁 Livrable Jour 3 Après-midi :** Rapport final complet

---

## 📊 Jalons et critères de validation

### Jalon 1 : Infrastructure prête (fin Jour 1)
- [ ] Toutes les VMs démarrées avec IP fixe
- [ ] Ping entre toutes les VMs
- [ ] SSH accessible sur chaque VM
- [ ] Plan réseau documenté

### Jalon 2 : Services configurés (fin Jour 2)
- [ ] Bastion SSH : connexion par clé uniquement
- [ ] DNS : résolution tp.local complète
- [ ] FTP : upload/download fonctionnel
- [ ] Serveurs web : pages HTML distinctes
- [ ] Load Balancer : round-robin vérifié

### Jalon 3 : Tests validés (fin Jour 3 matin)
- [ ] Tous les tests de 6-TESTS_COMPLETS.md OK
- [ ] Test HA réussi
- [ ] Logs collectés

### Jalon 4 : Rapport remis (fin Jour 3)
- [ ] TEMPLATE_RAPPORT.md complété
- [ ] Analyse de chaque service
- [ ] Propositions d'amélioration
- [ ] Rapport relu et corrigé

---

## ⏰ Gestion du temps

### Si vous êtes en avance
- Configurer fail2ban sur le bastion
- Ajouter des enregistrements CNAME au DNS
- Tester l'algorithme least_conn sur le LB
- Ajouter FTPS (SSL) à vsftpd
- Faire des tests de performance avec Apache Benchmark

### Si vous êtes en retard
- **DNS** : Configurer uniquement la zone directe (pas l'inverse)
- **FTP** : Un seul utilisateur suffit
- **Web** : Pages HTML simplifiées
- **LB** : Configuration minimale sans health checks avancés

### Points critiques à ne pas manquer
1. Clé SSH déployée sur le bastion avant `PasswordAuthentication no`
2. Incrémenter le serial DNS après chaque modification
3. `nginx -t` avant chaque `systemctl restart nginx`
4. Sauvegarder les fichiers de config avant modification (`cp fichier fichier.bak`)
