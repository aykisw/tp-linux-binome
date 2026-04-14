# Schéma Réseau - TP Linux en Binôme

## Architecture globale

```
                              INTERNET
                                  │
                         ┌────────┴────────┐
                         │  Machine Hôte   │
                         │  192.168.56.1   │
                         │  (vboxnet0 GW)  │
                         └────────┬────────┘
                                  │
              ════════════════════╪════════════════════
                   Réseau Host-Only 192.168.56.0/24
              ════════════════════╪════════════════════
                                  │
        ┌─────────────────────────┼─────────────────────────┐
        │                         │                         │
┌───────┴────────┐      ┌─────────┴──────────┐   ┌─────────┴──────────┐
│  vm-bastion    │      │   vm-services-a    │   │      vm-lb         │
│ 192.168.56.5   │      │  192.168.56.10     │   │  192.168.56.40     │
│                │      │                    │   │                    │
│  ┌──────────┐  │      │  ┌─────────────┐   │   │  ┌─────────────┐  │
│  │ OpenSSH  │  │      │  │   BIND9     │   │   │  │ Nginx LB    │  │
│  │  :22     │  │      │  │  DNS :53    │   │   │  │    :80      │  │
│  └──────────┘  │      │  └─────────────┘   │   │  └──────┬──────┘  │
│                │      │  ┌─────────────┐   │   │         │         │
│  Point entrée  │      │  │  vsftpd     │   │   │  Round  │ Robin   │
│  sécurisé      │      │  │  FTP :21    │   │   │         │         │
└────────────────┘      │  └─────────────┘   │   └─────────┼─────────┘
                        │                    │             │
                        └────────────────────┘     ┌───────┴───────┐
                                                   │               │
                                         ┌─────────┴──────┐  ┌────┴──────────────┐
                                         │   vm-web1      │  │     vm-web2       │
                                         │ 192.168.56.30  │  │  192.168.56.31    │
                                         │                │  │                   │
                                         │ ┌──────────┐   │  │  ┌──────────┐    │
                                         │ │ Apache2  │   │  │  │  Nginx   │    │
                                         │ │  :8080   │   │  │  │  :8081   │    │
                                         │ └──────────┘   │  │  └──────────┘    │
                                         └────────────────┘  └──────────────────┘
```

---

## Flux de données

### Flux 1 : Accès SSH sécurisé

```
[Client SSH]
     │
     │ ssh -i clé_privée etudiant@192.168.56.5
     ▼
[vm-bastion :22]
     │ Authentification par clé RSA
     │ Log dans /var/log/auth.log
     │
     │ ssh -J bastion etudiant@192.168.56.10
     ▼
[vm-services-a :22]
```

### Flux 2 : Résolution DNS

```
[Client (n'importe quelle VM)]
     │
     │ dig web1.tp.local
     ▼
[vm-services-a :53] ──── BIND9
     │
     ├── Si nom dans tp.local → Réponse depuis la zone locale
     │
     └── Si nom externe → Forward vers 8.8.8.8 (Google DNS)
```

### Flux 3 : Accès Web via Load Balancer

```
[Client HTTP]
     │
     │ curl http://192.168.56.40/
     ▼
[vm-lb :80] ──── Nginx Load Balancer
     │
     │ upstream web_backends { round-robin }
     │
     ├──── Requête 1 → [vm-web1 Apache :8080]
     ├──── Requête 2 → [vm-web2 Nginx :8081]
     ├──── Requête 3 → [vm-web1 Apache :8080]
     └──── Requête 4 → [vm-web2 Nginx :8081]
```

### Flux 4 : Transfert FTP

```
[Client FTP]
     │
     │ ftp 192.168.56.10
     ▼
[vm-services-a :21] ──── vsftpd
     │
     │ Authentification : ftpuser1 / mot_de_passe
     │ Chroot vers /home/ftpuser1/
     │
     ├──── PUT fichier (upload)
     └──── GET fichier (download)
```

---

## Plan d'adressage IP

```
Réseau   : 192.168.56.0
Masque   : 255.255.255.0 (/24)
Passerelle: 192.168.56.1
Broadcast: 192.168.56.255

┌──────────────────┬───────────────┬─────────────────────┐
│ Machine          │ Adresse IP    │ Services             │
├──────────────────┼───────────────┼─────────────────────┤
│ Machine Hôte     │ 192.168.56.1  │ Passerelle vboxnet0  │
│ vm-bastion       │ 192.168.56.5  │ SSH :22              │
│ vm-services-a    │ 192.168.56.10 │ DNS :53, FTP :21     │
│ vm-web1          │ 192.168.56.30 │ Apache :8080         │
│ vm-web2          │ 192.168.56.31 │ Nginx :8081          │
│ vm-lb            │ 192.168.56.40 │ Nginx LB :80         │
└──────────────────┴───────────────┴─────────────────────┘
```

---

## Zones DNS tp.local

```
Zone : tp.local
Serveur maître : 192.168.56.10

Enregistrements :
  dns.tp.local.     A     192.168.56.10
  bastion.tp.local. A     192.168.56.5
  ftp.tp.local.     A     192.168.56.10
  web1.tp.local.    A     192.168.56.30
  web2.tp.local.    A     192.168.56.31
  www.tp.local.     A     192.168.56.40
  lb.tp.local.      A     192.168.56.40
  mail.tp.local.    A     192.168.56.10
  tp.local.         MX 10 mail.tp.local.
```

---

## Diagramme de sécurité

```
┌─────────────────────────────────────────────────────────────┐
│                    ZONE EXTERNE                             │
│                                                             │
│  ┌───────────────────────────────────────────────────────┐  │
│  │  Seul port exposé : TCP/22 sur vm-bastion             │  │
│  │  Authentification : Clé RSA 4096 bits OBLIGATOIRE     │  │
│  │  PasswordAuthentication : DÉSACTIVÉ                   │  │
│  └───────────────────────────────────────────────────────┘  │
└─────────────────────────────┬───────────────────────────────┘
                              │ SSH Key Auth Only
┌─────────────────────────────┴───────────────────────────────┐
│                    ZONE INTERNE                             │
│                   192.168.56.0/24                           │
│                                                             │
│  vm-bastion ─────────────────────────────────────────────  │
│      │ Jump SSH vers toutes les VMs internes               │
│      │                                                      │
│  vm-services-a                                             │
│      DNS port 53 : accessible depuis 192.168.56.0/24       │
│      FTP port 21 : accessible depuis 192.168.56.0/24       │
│                                                             │
│  vm-lb (Load Balancer)                                     │
│      HTTP port 80 : accessible depuis 192.168.56.0/24      │
│                                                             │
│  vm-web1, vm-web2 (Backends)                               │
│      Ports 8080/8081 : idéalement accessibles LB seul      │
└─────────────────────────────────────────────────────────────┘
```
