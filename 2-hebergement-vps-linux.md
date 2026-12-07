# Guide 2 — Héberger EgliseApp sur un serveur loué (VPS Linux + nom de domaine)

Dans ce mode, EgliseApp tourne sur un **serveur loué chez un hébergeur**, allumé 24 h/24.
Elle est accessible à **votre propre adresse**, en HTTPS, par exemple :

```
https://egliseapp.moneglise.org
```

Aucun PC de l'église ne doit rester allumé. Un **script d'installation** fait tout le travail :
il suffit de copier-coller quelques commandes, en suivant ce guide.

[← Retour à l'accueil](https://benitossavi.github.io/egliseapp-installation/)

---

## Sommaire

1. [Ce qu'il vous faut](#1-ce-quil-vous-faut)
2. [Louer le serveur (VPS)](#2-louer-le-serveur-vps)
3. [Acheter le nom de domaine](#3-acheter-le-nom-de-domaine)
4. [Faire pointer le domaine vers le serveur](#4-faire-pointer-le-domaine-vers-le-serveur)
5. [Se connecter au serveur](#5-se-connecter-au-serveur)
6. [Installer EgliseApp](#6-installer-egliseapp)
7. [Premier accès](#7-premier-accès)
8. [Au quotidien : sauvegardes et mises à jour](#8-au-quotidien--sauvegardes-et-mises-à-jour)
9. [En cas de problème](#9-en-cas-de-problème)

---

## 1. Ce qu'il vous faut

| Élément | Détail |
|---|---|
| **Un VPS Linux** | **Ubuntu 24.04 LTS** (ou 22.04, ou Debian 12), processeur x86_64. **2 vCPU, 4 Go de mémoire, 40 Go de disque** au minimum. |
| **Un nom de domaine** | Ex. `moneglise.org`. EgliseApp utilisera un sous-domaine, ex. `egliseapp.moneglise.org`. |
| **L'adresse e-mail de l'église** | Pour les comptes chez l'hébergeur et le registraire, et les avis du certificat HTTPS. |
| **Un PC Windows** | Pour se connecter au serveur (PowerShell, déjà présent dans Windows). |
| **Du temps** | 45 à 60 minutes, plus le délai d'activation du nom de domaine (de quelques minutes à quelques heures). |

> **Assistant IA (Benito IA)** : si vous comptez l'utiliser, prévoyez **8 Go de mémoire**.

---

## 2. Louer le serveur (VPS)

1. Choisissez un hébergeur de **VPS** (serveur privé virtuel), par exemple Contabo, Hostinger,
   OVHcloud, Hetzner…
2. Choisissez une offre avec au moins **2 vCPU, 4 Go de RAM et 40 Go de disque**.
3. Système d'exploitation : **Ubuntu 24.04 LTS** (sans panneau de contrôle, sans application
   préinstallée).
4. Choisissez un **mot de passe root** solide (ou une clé SSH) et **notez-le**.
5. Une fois le serveur prêt, l'hébergeur vous envoie (souvent par e-mail) :
   - l'**adresse IP** du serveur, ex. `203.0.113.25` ;
   - l'utilisateur **root** et son mot de passe.

**Notez l'adresse IP**, elle sert aux deux étapes suivantes.

---

## 3. Acheter le nom de domaine

1. Chez un **registraire** (Namecheap, OVHcloud, Gandi…, ou l'hébergeur lui-même), achetez le
   nom de domaine de l'église, ex. `moneglise.org`.
2. Choisissez le **sous-domaine** de l'application, ex. `egliseapp.moneglise.org`.

---

## 4. Faire pointer le domaine vers le serveur

Dans l'espace client du registraire, ouvrez la **gestion DNS** du domaine et ajoutez :

| Type | Nom (hôte) | Valeur | TTL |
|---|---|---|---|
| **A** | `egliseapp` | l'adresse IP du serveur, ex. `203.0.113.25` | Automatique (ou 300) |

Le changement prend de **quelques minutes à quelques heures**. Pour vérifier, sur votre PC, dans
PowerShell :

```powershell
nslookup egliseapp.moneglise.org
```

La réponse doit afficher l'**adresse IP du serveur**. Vous pouvez continuer avant : le script
active alors le HTTPS plus tard (voir l'étape 6).

---

## 5. Se connecter au serveur

Sur votre PC Windows, ouvrez **PowerShell** (menu Démarrer > tapez *PowerShell*), puis :

```powershell
ssh root@203.0.113.25
```

*(Remplacez par l'adresse IP de votre serveur.)*

- À la première connexion, tapez **yes** pour accepter le serveur.
- Saisissez le **mot de passe root** : rien ne s'affiche pendant la frappe, c'est normal.
- Vous êtes connecté quand l'invite ressemble à `root@nom-du-serveur:~#`.

> **Coller une commande** dans PowerShell : **clic droit** dans la fenêtre.

---

## 6. Installer EgliseApp

### 6.1 Mettre le serveur à jour

```bash
apt update && apt -y upgrade
```

S'il le demande, redémarrez (`reboot`), patientez une minute, puis reconnectez-vous (étape 5).

### 6.2 Télécharger le script et l'application

```bash
cd /root
curl -fLO https://raw.githubusercontent.com/benitossavi/egliseapp-installation/main/linux/installer-egliseapp.sh
curl -fL -o egliseapp-linux-x64.tar.gz "https://drive.usercontent.google.com/download?id=ID_ARCHIVE_LINUX&export=download&confirm=t"
```

### 6.3 Lancer l'installation

```bash
sudo bash installer-egliseapp.sh
```

Le script vous demande :

| Question | Réponse |
|---|---|
| **Adresse du site** | Le sous-domaine choisi, ex. `egliseapp.moneglise.org` (sans `https://`). |
| **E-mail de l'église** | Il reçoit les avis du certificat HTTPS. |
| **Mot de passe de la base de données** | À choisir : 8 caractères au moins, sans espace, guillemet, apostrophe, ni `; % ^ & \| < >`. Saisi deux fois, il ne s'affiche pas. **Notez-le.** |

Il fait ensuite tout seul, en 8 étapes (5 à 15 minutes) :

1. installation de PostgreSQL (base de données), Nginx (serveur web) et Certbot (certificat HTTPS) ;
2. vérification que le nom de domaine pointe vers le serveur ;
3. installation d'EgliseApp dans `/opt/egliseapp` ;
4. création de la base de données (réglages de base, aucune donnée d'église) ;
5. démarrage de l'application, qui redémarre aussi toute seule avec le serveur ;
6. publication du site sur votre adresse ;
7. pare-feu (seuls SSH, HTTP et HTTPS sont ouverts) et **certificat HTTPS** gratuit (Let's Encrypt, renouvelé automatiquement) ;
8. sauvegarde automatique chaque soir à 19 h 30.

À la fin, il affiche **l'adresse du site**. Les informations d'installation, dont le mot de
passe de la base, sont enregistrées dans `/root/egliseapp-acces.txt`, lisible par root seulement.

### 6.4 Si le HTTPS n'a pas pu être activé

C'est le cas si le nom de domaine ne pointait pas encore vers le serveur. Le site fonctionne
alors en `http://`. Quand `nslookup` affiche la bonne adresse IP (étape 4), lancez :

```bash
sudo certbot --nginx -d egliseapp.moneglise.org -m email@eglise.org --agree-tos --redirect
```

*(Remplacez l'adresse du site et l'e-mail.)*

---

## 7. Premier accès

1. Ouvrez `https://egliseapp.moneglise.org` dans un navigateur : la page de connexion s'affiche.
2. **Envoyez cette adresse** à l'éditeur : **benitossavi@ymail.com**.
3. L'éditeur s'y connecte à distance et crée :
   - votre **église** ;
   - le **compte de votre administrateur**, qui doit être un **membre** de l'église.
4. Vous recevez l'identifiant et le mot de passe provisoire : **changez-le** dès la première
   connexion (menu **Mon profil**).

**Période d'essai et abonnement** : l'application est utilisable gratuitement pendant la période
d'essai. L'abonnement se paie ensuite en ligne depuis **Paramètres > Abonnement**.

**Traduction automatique** : si le navigateur propose de traduire la page, refusez
(**Ne jamais traduire ce site**) : elle empêche l'application de réagir aux clics.

---

## 8. Au quotidien : sauvegardes et mises à jour

### Sauvegardes
- Automatiques **chaque soir à 19 h 30**, dans `/var/backups/egliseapp` (30 jours conservés).
- Sauvegarde immédiate :
  ```bash
  sudo egliseapp-sauvegarde
  ```
- **Copiez régulièrement les sauvegardes hors du serveur**. Depuis votre PC, dans PowerShell :
  ```powershell
  scp root@203.0.113.25:/var/backups/egliseapp/*.backup .
  ```
- Activez aussi, si possible, les **sauvegardes (snapshots)** proposées par l'hébergeur.

### Mises à jour
Quand l'éditeur annonce une nouvelle version, connectez-vous au serveur (étape 5) puis :

```bash
cd /root
rm -f installer-egliseapp.sh egliseapp-linux-x64.tar.gz
curl -fLO https://raw.githubusercontent.com/benitossavi/egliseapp-installation/main/linux/installer-egliseapp.sh
curl -fL -o egliseapp-linux-x64.tar.gz "https://drive.usercontent.google.com/download?id=ID_ARCHIVE_LINUX&export=download&confirm=t"
sudo bash installer-egliseapp.sh --mise-a-jour
```

Le script **sauvegarde la base**, remplace l'application en **gardant votre configuration**, met
la base à jour, puis redémarre. En cas d'échec, il **revient automatiquement à la version
précédente**.

### Sécurité du serveur
- Gardez le système à jour, une fois par mois : `apt update && apt -y upgrade`.
- Ne communiquez jamais le mot de passe root ni celui de la base.

---

## 9. En cas de problème

| Problème | Que faire |
|---|---|
| `ssh` : *Connection timed out* | Vérifiez l'adresse IP et que le serveur est démarré (espace client de l'hébergeur). |
| `ssh` : *Permission denied* | Mot de passe root incorrect : réinitialisez-le depuis l'espace client de l'hébergeur. |
| « … pointe vers rien au lieu de … » | Le DNS n'est pas encore actif ou mal saisi (étape 4). L'installation continue ; activez le HTTPS plus tard (6.4). |
| Le certificat HTTPS échoue | Vérifiez avec `nslookup` que le domaine pointe vers le serveur, attendez, puis relancez la commande de l'étape 6.4. |
| Le site affiche *502 Bad Gateway* | L'application est arrêtée ou en cours de démarrage. Patientez 30 secondes, puis : `sudo systemctl restart egliseapp-api egliseapp-site` |
| Les boutons ne réagissent plus | Désactivez la **traduction automatique** du navigateur, puis rechargez la page (F5). |
| « L'installation s'est arrêtée (ligne …) » | Faites une **capture de l'écran** et envoyez-la à l'éditeur. |

**Commandes utiles pour l'assistance** (à envoyer à l'éditeur avec une capture) :

```bash
sudo systemctl status egliseapp-api egliseapp-site --no-pager
sudo journalctl -u egliseapp-site -n 50 --no-pager
sudo journalctl -u egliseapp-api -n 50 --no-pager
```

Écrivez à **benitossavi@ymail.com** en précisant l'**étape** concernée. Ne transmettez jamais vos
mots de passe.

[← Retour à l'accueil](https://benitossavi.github.io/egliseapp-installation/)
