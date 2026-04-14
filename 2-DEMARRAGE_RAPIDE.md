# 2 - Démarrage Rapide

## 🖥️ Installation de VirtualBox

### Téléchargement

```bash
# Sur Ubuntu/Debian (machine hôte)
sudo apt update
sudo apt install virtualbox virtualbox-ext-pack

# Ou télécharger depuis https://www.virtualbox.org/wiki/Downloads
```

### Vérification de l'installation

```bash
vboxmanage --version
# Attendu : 7.x.x ou similaire
```

---

## 🗄️ Création des machines virtuelles

Vous aurez besoin de **3 à 5 VMs** selon votre configuration. Le minimum recommandé est :

| VM | Rôle | RAM | Disque |
|----|------|-----|--------|
| vm-bastion | Bastion SSH | 512 Mo | 10 Go |
| vm-services-a | DNS + FTP | 1 Go | 10 Go |
| vm-web1 | Serveur Web 1 (Apache) | 512 Mo | 10 Go |
| vm-web2 | Serveur Web 2 (Nginx) | 512 Mo | 10 Go |
| vm-lb | Load Balancer | 512 Mo | 10 Go |

> **Astuce** : Si vous manquez de RAM, combinez DNS+FTP sur une même VM et Web1+Web2 sur une autre.

### Création d'une VM (exemple pour vm-bastion)

1. Ouvrir VirtualBox → **Nouvelle**
2. Nom : `vm-bastion`, Type : **Linux**, Version : **Debian (64-bit)**
3. RAM : **512 Mo**
4. Créer un disque dur virtuel : **10 Go, VDI, Allocation dynamique**
5. Après création : **Paramètres → Stockage → Ajouter le CD ISO** (Debian ou Ubuntu)

### Installation de l'OS (Debian 12 recommandé)

```
1. Démarrer la VM → choisir "Install"
2. Langue : Français
3. Fuseau horaire : Europe/Paris
4. Partitionnement : Tout sur une seule partition (simple)
5. Mot de passe root : noter dans votre document
6. Créer un utilisateur : etudiant / mot de passe au choix
7. Sélection des logiciels : décocher tout sauf "Utilitaires système"
8. Installer GRUB sur /dev/sda
```

---

## 🌐 Configuration réseau

### Architecture réseau VirtualBox

```
[Machine hôte]
      │
      ├── Réseau NAT (accès Internet pour les VMs)
      └── Réseau interne "tp-linux" (communication entre VMs)
```

### Créer un réseau hôte uniquement (Host-Only)

```
VirtualBox → Fichier → Gestionnaire de réseau hôte → Créer
  Adresse IPv4 : 192.168.56.1
  Masque : 255.255.255.0
  Activer le serveur DHCP : Non (IP fixes uniquement)
```

### Configurer chaque VM : 2 cartes réseau

Dans **Paramètres → Réseau** de chaque VM :

- **Adaptateur 1** : NAT (pour Internet/mises à jour)
- **Adaptateur 2** : Réseau hôte uniquement → `vboxnet0`

### Configuration IP fixe sur les VMs (Debian)

Éditer `/etc/network/interfaces` :

```bash
sudo nano /etc/network/interfaces
```

```
# Interface NAT (accès Internet)
auto enp0s3
iface enp0s3 inet dhcp

# Interface réseau interne (IP fixe)
auto enp0s8
iface enp0s8 inet static
    address 192.168.56.10    # Changer selon la VM
    netmask 255.255.255.0
    network 192.168.56.0
```

Redémarrer le réseau :

```bash
sudo systemctl restart networking
ip addr show enp0s8    # Vérifier l'IP
```

### Plan d'adressage IP

| VM | Interface | Adresse IP |
|----|-----------|------------|
| vm-bastion | enp0s8 | 192.168.56.5 |
| vm-services-a | enp0s8 | 192.168.56.10 |
| vm-web1 | enp0s8 | 192.168.56.30 |
| vm-web2 | enp0s8 | 192.168.56.31 |
| vm-lb | enp0s8 | 192.168.56.40 |

---

## 🔧 Préparation de l'environnement

### Sur chaque VM, exécuter :

```bash
# Mise à jour du système
sudo apt update && sudo apt upgrade -y

# Outils de base indispensables
sudo apt install -y \
    curl wget net-tools \
    vim nano \
    openssh-server \
    git \
    htop tree

# Vérifier SSH
sudo systemctl enable ssh
sudo systemctl start ssh
sudo systemctl status ssh
```

### Tester la connectivité entre VMs

Depuis vm-bastion :
```bash
ping -c 3 192.168.56.10    # vm-services-a
ping -c 3 192.168.56.30    # vm-web1
ping -c 3 192.168.56.40    # vm-lb
```

---

## ✅ Checklist de démarrage

Avant de continuer, vérifiez que :

- [ ] VirtualBox installé et fonctionnel
- [ ] Toutes les VMs créées et OS installé
- [ ] Réseau Host-Only configuré (192.168.56.0/24)
- [ ] Chaque VM a son IP fixe
- [ ] Les VMs se pinguent entre elles
- [ ] SSH accessible sur chaque VM
- [ ] `apt update` fonctionne (connexion Internet via NAT)
- [ ] Le repository tp-linux-binome cloné sur la machine hôte

```bash
# Sur machine hôte
git clone https://github.com/aykisw/tp-linux-binome.git
cd tp-linux-binome
```

---

**Suivant** : [3-PLANIFICATION.md](3-PLANIFICATION.md) →
