# 3 - Planification de l'Infrastructure

## 🗺️ Schéma réseau détaillé

```
                         INTERNET
                             │
                    ┌────────┴────────┐
                    │   Machine Hôte  │
                    │  192.168.56.1   │
                    └────────┬────────┘
                             │ Réseau Host-Only vboxnet0
                    192.168.56.0/24
              ┌──────────────┼──────────────┐
              │              │              │
    ┌─────────┴──────┐       │    ┌─────────┴──────┐
    │  vm-bastion    │       │    │  vm-services-a │
    │ 192.168.56.5   │       │    │ 192.168.56.10  │
    │                │       │    │  [DNS + FTP]   │
    │ [Bastion SSH]  │       │    │                │
    └────────────────┘       │    └────────────────┘
                             │
              ┌──────────────┼──────────────┐
              │              │              │
    ┌─────────┴──────┐  ┌────┴────────┐  ┌─┴──────────────┐
    │   vm-web1      │  │   vm-web2   │  │    vm-lb       │
    │ 192.168.56.30  │  │192.168.56.31│  │ 192.168.56.40  │
    │                │  │             │  │                │
    │ [Apache :8080] │  │[Nginx :8081]│  │[Load Balancer] │
    └────────────────┘  └─────────────┘  └────────────────┘
```

---

## 📋 Plan d'adressage IP complet

| Hôte | Rôle | IP | Port(s) | OS |
|------|------|----|---------|----|
| Machine hôte | Poste de travail | 192.168.56.1 | - | Linux/Windows |
| vm-bastion | Bastion SSH | 192.168.56.5 | 22 | Debian 12 |
| vm-services-a | DNS + FTP | 192.168.56.10 | 53, 21 | Debian 12 |
| vm-web1 | Serveur Web Apache | 192.168.56.30 | 8080 | Debian 12 |
| vm-web2 | Serveur Web Nginx | 192.168.56.31 | 8081 | Debian 12 |
| vm-lb | Load Balancer | 192.168.56.40 | 80 | Debian 12 |

### Sous-réseau
- **Réseau** : 192.168.56.0
- **Masque** : 255.255.255.0 (/24)
- **Broadcast** : 192.168.56.255
- **Passerelle** : 192.168.56.1 (machine hôte)

---

## 🖥️ Rôle de chaque serveur

### vm-bastion (192.168.56.5)
- **Rôle** : Point d'entrée unique et sécurisé au réseau interne
- **Services** : OpenSSH avec authentification par clés uniquement
- **Sécurité** : Désactivation des mots de passe, fail2ban, port knocking (optionnel)
- **Flux** : Toutes les connexions SSH passent par lui

### vm-services-a (192.168.56.10)
- **Rôle** : Services de support pour le réseau interne
- **DNS (port 53)** : Résolution de noms pour le domaine `tp.local`
- **FTP (port 21)** : Transfert de fichiers entre étudiants

### vm-web1 (192.168.56.30)
- **Rôle** : Premier backend web
- **Service** : Apache2 sur le port 8080
- **Contenu** : Page HTML identifiant "Serveur 1 - Apache"

### vm-web2 (192.168.56.31)
- **Rôle** : Second backend web
- **Service** : Nginx sur le port 8081
- **Contenu** : Page HTML identifiant "Serveur 2 - Nginx"

### vm-lb (192.168.56.40)
- **Rôle** : Répartiteur de charge et reverse proxy
- **Service** : Nginx en mode load balancer
- **Algorithme** : Round-robin (par défaut), least_conn (optionnel)
- **Backends** : vm-web1:8080 et vm-web2:8081

---

## 🔄 Flux réseau

### Accès web via Load Balancer
```
Client → vm-lb:80 → [Round-Robin] → vm-web1:8080
                                  → vm-web2:8081
```

### Accès SSH via Bastion
```
Client SSH → vm-bastion:22 → [SSH Jump] → vm-services-a:22
                                        → vm-web1:22
                                        → vm-lb:22
```

### Résolution DNS
```
Client → vm-services-a:53 → Réponse DNS (tp.local)
                          → Forward vers 8.8.8.8 (noms publics)
```

### Transfert FTP
```
Client FTP → vm-services-a:21 → Authentification vsftpd
                              → Accès /srv/ftp/[utilisateur]
```

---

## 🔐 Diagramme de sécurité

```
ZONE EXTERNE (Internet/Hôte)
┌─────────────────────────────────────────────────┐
│  Seul le port 22 du Bastion est exposé          │
│  Authentification par clé RSA 4096 bits         │
└─────────────────────┬───────────────────────────┘
                      │ SSH (clés uniquement)
ZONE INTERNE (192.168.56.0/24)
┌─────────────────────┴───────────────────────────┐
│  Bastion → accès aux autres VMs                 │
│  DNS → résolution interne uniquement            │
│  Load Balancer → frontend public interne        │
│  Serveurs Web → backend non-exposés directement │
└─────────────────────────────────────────────────┘
```

---

## 📝 Domaine DNS interne

| Nom FQDN | Type | Valeur | Description |
|----------|------|--------|-------------|
| tp.local | SOA | dns.tp.local | Origine de zone |
| dns.tp.local | A | 192.168.56.10 | Serveur DNS |
| bastion.tp.local | A | 192.168.56.5 | Bastion SSH |
| ftp.tp.local | A | 192.168.56.10 | Serveur FTP |
| web1.tp.local | A | 192.168.56.30 | Serveur Web 1 |
| web2.tp.local | A | 192.168.56.31 | Serveur Web 2 |
| www.tp.local | A | 192.168.56.40 | Load Balancer |
| mail.tp.local | MX | 192.168.56.10 | Mail (fictif) |

---

## ✅ Checklist de planification

- [ ] Les deux étudiants ont lu ce document
- [ ] Le plan d'adressage IP est validé
- [ ] Les rôles sont clairement répartis
- [ ] Chaque étudiant a son guide individuel
- [ ] Le planning (10-PLANNING.md) est consulté
- [ ] Les VMs sont créées (voir 2-DEMARRAGE_RAPIDE.md)

---

**Étudiant A** → [4-ETUDIANT_A_GUIDE.md](4-ETUDIANT_A_GUIDE.md)
**Étudiant B** → [5-ETUDIANT_B_GUIDE.md](5-ETUDIANT_B_GUIDE.md)
