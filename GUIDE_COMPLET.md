# 📚 GUIDE COMPLET - TP Linux Infrastructure Réseau en Binôme

## Vue d'ensemble du projet

Ce guide centralise toutes les ressources nécessaires pour réaliser le TP Linux en binôme : déploiement d'une infrastructure réseau sécurisée comprenant un bastion SSH, un serveur DNS, un service FTP, des serveurs web et un load balancer.

---

## 🗺️ Index des guides

| # | Fichier | Description | Durée |
|---|---------|-------------|-------|
| 1 | [1-INTRODUCTION.md](1-INTRODUCTION.md) | Contexte, objectifs, prérequis | 30 min |
| 2 | [2-DEMARRAGE_RAPIDE.md](2-DEMARRAGE_RAPIDE.md) | Installation et démarrage rapide | 1-2h |
| 3 | [3-PLANIFICATION.md](3-PLANIFICATION.md) | Architecture, schéma réseau, plan IP | 1h |
| 4 | [4-ETUDIANT_A_GUIDE.md](4-ETUDIANT_A_GUIDE.md) | Bastion SSH + DNS + FTP | 6-8h |
| 5 | [5-ETUDIANT_B_GUIDE.md](5-ETUDIANT_B_GUIDE.md) | Serveurs Web + Load Balancer | 6-7h |
| 6 | [6-TESTS_COMPLETS.md](6-TESTS_COMPLETS.md) | Tests et validation | 2-3h |
| 7 | [7-ANALYSE_RAPPORT.md](7-ANALYSE_RAPPORT.md) | Analyse technique et rapport | 2-3h |
| 8 | [8-COMMANDES_REFERENCE.md](8-COMMANDES_REFERENCE.md) | Référence rapide des commandes | référence |
| 9 | [9-TROUBLESHOOTING.md](9-TROUBLESHOOTING.md) | Solutions aux problèmes | référence |
| 10 | [10-PLANNING.md](10-PLANNING.md) | Planning détaillé 3 jours | référence |
| 11 | [TEMPLATE_RAPPORT.md](TEMPLATE_RAPPORT.md) | Template rapport final | - |

---

## 🏗️ Architecture globale

```
Internet
    |
[Bastion SSH] ──── [Étudiant A]
    |
[Réseau Interne 192.168.1.0/24]
    |
    ├── [DNS Server]      192.168.1.10
    ├── [FTP Server]      192.168.1.20
    ├── [Web Server 1]    192.168.1.30
    ├── [Web Server 2]    192.168.1.31
    └── [Load Balancer]   192.168.1.40  ──── [Étudiant B]
```

---

## 👥 Répartition des rôles

### Étudiant A
- **Bastion SSH** : Point d'entrée sécurisé, gestion des clés
- **DNS interne** : Résolution de noms, zones internes
- **FTP** : Transfert de fichiers

### Étudiant B
- **Serveur Web 1** : Apache2 sur port 8080
- **Serveur Web 2** : Nginx sur port 8081
- **Load Balancer** : Nginx en reverse proxy

---

## 📁 Structure du repository

```
tp-linux-binome/
├── README.md
├── GUIDE_COMPLET.md          ← Vous êtes ici
├── 1-INTRODUCTION.md
├── 2-DEMARRAGE_RAPIDE.md
├── 3-PLANIFICATION.md
├── 4-ETUDIANT_A_GUIDE.md
├── 5-ETUDIANT_B_GUIDE.md
├── 6-TESTS_COMPLETS.md
├── 7-ANALYSE_RAPPORT.md
├── 8-COMMANDES_REFERENCE.md
├── 9-TROUBLESHOOTING.md
├── 10-PLANNING.md
├── TEMPLATE_RAPPORT.md
├── docs/
│   └── schema_reseau.md
├── etudiant_a/
│   ├── bastion/
│   ├── dns/
│   └── ftp/
├── etudiant_b/
│   ├── web_servers/
│   └── load_balancer/
└── tests/
```

---

## 🚀 Par où commencer ?

1. **Lire** [1-INTRODUCTION.md](1-INTRODUCTION.md)
2. **Planifier** avec [3-PLANIFICATION.md](3-PLANIFICATION.md)
3. **Étudiant A** → [4-ETUDIANT_A_GUIDE.md](4-ETUDIANT_A_GUIDE.md)
4. **Étudiant B** → [5-ETUDIANT_B_GUIDE.md](5-ETUDIANT_B_GUIDE.md)
5. **Valider** avec [6-TESTS_COMPLETS.md](6-TESTS_COMPLETS.md)
6. **Rédiger** avec [TEMPLATE_RAPPORT.md](TEMPLATE_RAPPORT.md)
