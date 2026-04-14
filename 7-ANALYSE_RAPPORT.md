# 7 - Guide d'Analyse Technique et Rapport

**Durée estimée : 2-3 heures**

Ce guide vous aide à analyser votre infrastructure et à rédiger un rapport technique de qualité.

---

## 📊 Analyse du Bastion SSH

### Analyse de sécurité

**Ce que vous avez mis en place :**

1. **Authentification par clé RSA 4096 bits** : bien plus robuste qu'un mot de passe (résistant aux attaques par force brute)
2. **PasswordAuthentication no** : élimination de la principale vecteur d'attaque SSH
3. **PermitRootLogin no** : empêche la connexion directe en root
4. **MaxAuthTries 3** : limitation des tentatives d'authentification

**Avantages du bastion :**

| Avantage | Explication |
|----------|-------------|
| Surface d'attaque réduite | Un seul point d'entrée SSH exposé au lieu de 5 |
| Auditabilité | Toutes les connexions loguées en un seul endroit |
| Contrôle centralisé | Révocation d'accès : supprimer la clé sur le bastion |
| Segmentation réseau | Les VMs internes ne sont pas directement accessibles |

**Questions à traiter dans le rapport :**
- Que se passe-t-il si le bastion tombe ? (SPOF - Single Point of Failure)
- Comment améliorer la disponibilité ? (bastion secondaire, HA)
- Quelles autres mesures de sécurité pourrait-on ajouter ? (fail2ban, port knocking, MFA)

---

## 📊 Analyse DNS

### Avantages du DNS interne

| Avantage | Explication |
|----------|-------------|
| Noms conviviaux | `web1.tp.local` au lieu de `192.168.56.30` |
| Flexibilité | Changer l'IP sans reconfigurer tous les clients |
| Centralisation | Un seul endroit pour gérer les noms |
| Résolution inverse | Facilite le débogage réseau |

### Limitations identifiées

- **SPOF** : Si le DNS tombe, tout le réseau interne est impacté
- **Solution** : DNS secondaire (slave) avec `allow-transfer`
- **TTL bas** : facilite les changements mais augmente les requêtes

### Métriques à relever pour le rapport

```bash
# Temps de réponse DNS
time dig @192.168.56.10 web1.tp.local
# Analyser la section "Query time:"

# Test avec dig stats
dig @192.168.56.10 web1.tp.local +stats | grep "Query time"
```

---

## 📊 Analyse Load Balancer

### Performance et haute disponibilité

**Round-Robin vs Least-Connections :**

| Algorithme | Avantages | Inconvénients | Cas d'usage |
|------------|-----------|---------------|-------------|
| Round-Robin | Simple, équilibré | Ne tient pas compte de la charge | Serveurs identiques, requêtes courtes |
| Least Connections | Adaptatif | Plus complexe | Requêtes longues, serveurs hétérogènes |
| IP Hash | Sessions persistantes | Déséquilibre possible | Applications avec sessions |

**Test de performance :**

```bash
# Installer Apache Benchmark
sudo apt install -y apache2-utils

# Simuler 100 requêtes avec 10 concurrentes
ab -n 100 -c 10 http://192.168.56.40/

# Analyser les résultats :
# Requests per second
# Time per request
# Transfer rate
```

**Analyse des résultats ab :**
```
Requests per second: XX [#/sec]    → Plus c'est élevé, mieux c'est
Time per request: XX [ms]          → Plus c'est bas, mieux c'est
Failed requests: 0                 → Doit être 0
```

### Test de haute disponibilité (HA)

```bash
# Script de test de disponibilité
#!/bin/bash
echo "=== Test de Haute Disponibilité ==="

echo "1. Les deux backends actifs :"
for i in 1 2 3 4; do
    curl -s http://192.168.56.40/ | grep -o 'Serveur Web [0-9]*'
done

echo ""
echo "2. Arrêt de Web1 (Apache)..."
ssh web1 sudo systemctl stop apache2
sleep 2

echo "3. Test après panne de Web1 :"
for i in 1 2 3 4; do
    result=$(curl -s http://192.168.56.40/ | grep -o 'Serveur Web [0-9]*')
    echo "  → $result"
done

echo ""
echo "4. Redémarrage de Web1..."
ssh web1 sudo systemctl start apache2
sleep 2

echo "5. Test après récupération :"
for i in 1 2 3 4; do
    curl -s http://192.168.56.40/ | grep -o 'Serveur Web [0-9]*'
done
```

---

## 📊 Analyse FTP

### Risques de sécurité de FTP

| Risque | Explication | Mitigation |
|--------|-------------|------------|
| Transmission en clair | Login/password visibles | Utiliser SFTP ou FTPS |
| Ports passifs | Range 40000-41000 exposé | Firewall restrictif |
| Chroot escape | Accès hors du répertoire | `chroot_local_user=YES` |
| Accès anonyme | N'importe qui peut se connecter | `anonymous_enable=NO` |

**Comparaison FTP vs SFTP :**

| Critère | FTP | SFTP |
|---------|-----|------|
| Chiffrement | Non (données en clair) | Oui (tunnel SSH) |
| Ports | 21 (contrôle) + passifs | 22 (port SSH) |
| Complexité | Simple | Utilise les clés SSH |
| Utilisation | Legacy, intranet | Recommandé en production |

### Propositions d'amélioration

1. **Court terme** : Passer à SFTP (inclus dans OpenSSH)
2. **Moyen terme** : Mettre en place FTPS avec certificat TLS
3. **Long terme** : Utiliser des solutions modernes (SFTP, SCP, rsync)

---

## 📝 Template d'analyse

Utilisez ce template pour chaque service dans votre rapport :

### Template par service

```
## Analyse : [Nom du service]

### 1. Description
[Quel est le rôle de ce service dans l'architecture ?]

### 2. Configuration appliquée
[Quels paramètres importants avez-vous configuré et pourquoi ?]

### 3. Tests effectués
[Quels tests avez-vous faits ? Quels résultats avez-vous obtenu ?]

### 4. Avantages observés
[Qu'est-ce que ce service apporte à l'architecture ?]

### 5. Limitations et risques
[Quels problèmes potentiels avez-vous identifiés ?]

### 6. Propositions d'amélioration
[Comment amélioriez-vous ce service en production ?]
```

---

## 📊 Métriques à collecter

### Pour le rapport, relevez ces données :

```bash
# Temps de réponse SSH
time ssh bastion echo "test"

# Temps de réponse DNS
time dig @192.168.56.10 web1.tp.local

# Temps de réponse HTTP
time curl -s -o /dev/null http://192.168.56.40/

# Utilisation ressources (sur chaque VM)
top -bn1 | head -5
free -h
df -h
```

### Tableau de résultats type

| Service | Temps de réponse | Disponibilité | Score sécurité |
|---------|-----------------|---------------|----------------|
| SSH Bastion | < 200ms | 100% | ★★★★☆ |
| DNS | < 10ms | 99% | ★★★☆☆ |
| Load Balancer | < 100ms | 99% | ★★★☆☆ |
| FTP | < 500ms | 98% | ★★☆☆☆ |

---

## 📋 Structure recommandée du rapport

1. **Page de garde** : Titre, noms étudiants, date
2. **Résumé exécutif** : 1 page max, vue d'ensemble
3. **Architecture** : Schéma réseau commenté
4. **Configuration** : Par service, avec fichiers de config
5. **Tests** : Résultats des tests avec captures
6. **Analyse** : Avantages, limites, améliorations
7. **Conclusion** : Ce que vous avez appris
8. **Annexes** : Fichiers de config complets

> Pour le template complet du rapport → [TEMPLATE_RAPPORT.md](TEMPLATE_RAPPORT.md)
