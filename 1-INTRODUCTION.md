# 1 - Introduction au TP Linux en Binôme

## 📖 Contexte du projet

Ce TP s'inscrit dans le cadre d'un cours d'administration système Linux. Les étudiants travaillent en binôme pour déployer une infrastructure réseau sécurisée simulant un environnement professionnel réel.

Vous allez configurer plusieurs services Linux interconnectés : un point d'accès SSH sécurisé (bastion), un système de noms de domaine interne (DNS), un service de transfert de fichiers (FTP), des serveurs web avec équilibrage de charge.

---

## 🎯 Objectifs pédagogiques

À la fin de ce TP, vous serez capables de :

- **Sécurité SSH** : Configurer un bastion SSH avec authentification par clés, restreindre les accès, appliquer le hardening
- **DNS** : Installer et configurer BIND9, créer des zones internes, gérer les enregistrements A, MX, NS, CNAME
- **FTP** : Déployer vsftpd, gérer les utilisateurs, sécuriser les transferts
- **Serveurs Web** : Configurer Apache2 et Nginx, créer des virtual hosts
- **Load Balancing** : Mettre en place un reverse proxy Nginx avec plusieurs backends
- **Diagnostic réseau** : Utiliser les outils de débogage (dig, nslookup, curl, ss, netstat)
- **Documentation** : Rédiger un rapport technique professionnel

---

## 📋 Prérequis techniques

### Connaissances requises
- Commandes Linux de base (ls, cd, mkdir, cp, mv, cat, grep)
- Édition de fichiers avec vim ou nano
- Notions de réseau IP (adresses, masques, routage)
- Notions de services systemd (start, stop, enable, status)

### Prérequis système
- Poste avec au moins 8 Go de RAM
- 50 Go d'espace disque disponible
- Connexion Internet pour télécharger les packages
- Droits administrateur sur la machine hôte

---

## 🛠️ Outils nécessaires

### Sur votre machine hôte

| Outil | Version recommandée | Utilisation |
|-------|---------------------|-------------|
| VirtualBox | 7.x ou plus | Virtualisation |
| Debian/Ubuntu ISO | 12 (Bookworm) ou 22.04 LTS | OS invité |
| SSH Client | Intégré Linux/Mac, PuTTY Windows | Connexions SSH |
| Git | Dernière version | Cloner ce repo |

### Sur les machines virtuelles

| Service | Paquet | Serveur |
|---------|--------|---------|
| SSH Server | openssh-server | Bastion |
| DNS | bind9 | Étudiant A |
| FTP | vsftpd | Étudiant A |
| Web Apache | apache2 | Étudiant B |
| Web Nginx | nginx | Étudiant B |
| Load Balancer | nginx | Étudiant B |

---

## ⏱️ Estimation du temps

| Phase | Durée | Activité |
|-------|-------|----------|
| Planification | 1h | Architecture, plan IP, répartition |
| Démarrage | 1-2h | VirtualBox, VMs, réseau |
| Étudiant A - Bastion | 2-3h | SSH, clés, hardening |
| Étudiant A - DNS | 2-3h | BIND9, zones, enregistrements |
| Étudiant A - FTP | 1-2h | vsftpd, utilisateurs |
| Étudiant B - Web | 2-3h | Apache2, Nginx, pages HTML |
| Étudiant B - LB | 2-3h | Reverse proxy, round-robin |
| Tests d'intégration | 2-3h | Validation complète |
| Rapport | 2-3h | Analyse, rédaction |
| **Total** | **~18-23h** | |

---

## 📐 Plan du TP

```
Jour 1 (matin)   → Planification + Démarrage
Jour 1 (après-midi) → Configuration initiale des VMs
Jour 2 (matin)   → Étudiant A: DNS | Étudiant B: Serveurs Web
Jour 2 (après-midi) → Étudiant A: FTP | Étudiant B: Load Balancer
Jour 3 (matin)   → Tests d'intégration
Jour 3 (après-midi) → Analyse et Rapport
```

---

## ⚡ Conseil de démarrage

> Commencez par lire **intégralement** [3-PLANIFICATION.md](3-PLANIFICATION.md) ensemble avant de toucher à quoi que ce soit. Un bon plan réseau évite 80% des problèmes !

**Suivant** : [2-DEMARRAGE_RAPIDE.md](2-DEMARRAGE_RAPIDE.md) →
