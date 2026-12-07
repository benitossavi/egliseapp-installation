# Guide 1 — Installer EgliseApp sur un PC de l'église (Tailscale Funnel)

Dans ce mode, **un PC Windows de l'église sert de serveur**. L'application y est installée avec
sa base de données. Grâce à **Tailscale Funnel** (gratuit), elle devient accessible depuis
Internet, en HTTPS, à une adresse du type :

```
https://egliseapp-secretariat.tail1234.ts.net
```

Tous les autres appareils (téléphones, tablettes, autres PC) l'ouvrent avec un simple navigateur.

[← Retour à l'accueil](https://benitossavi.github.io/egliseapp-installation/)

---

## Sommaire

1. [Ce qu'il vous faut](#1-ce-quil-vous-faut)
2. [Préparer le PC](#2-préparer-le-pc)
3. [Télécharger le setup](#3-télécharger-le-setup)
4. [Lancer l'installation](#4-lancer-linstallation)
5. [Connecter l'accès Internet (Tailscale)](#5-connecter-laccès-internet-tailscale)
6. [Fin de l'installation](#6-fin-de-linstallation)
7. [Premier accès](#7-premier-accès)
8. [Au quotidien](#8-au-quotidien)
9. [En cas de problème](#9-en-cas-de-problème)

---

## 1. Ce qu'il vous faut

| Élément | Détail |
|---|---|
| **Un PC Windows** | Windows 10 ou 11, **64 bits**. 8 Go de mémoire conseillés (4 Go minimum), 10 Go d'espace libre. |
| **Un compte administrateur Windows** | Le setup doit être lancé « en tant qu'administrateur ». |
| **Une connexion Internet** | Stable pendant l'installation (le setup télécharge environ **450 Mo** : PostgreSQL, .NET, Tailscale) et pendant l'utilisation. |
| **L'adresse e-mail de l'église** | Gmail, Outlook… **et son mot de passe** : le compte Tailscale de l'église est créé avec elle. |
| **Du temps** | 30 à 45 minutes, sans éteindre le PC. |

> **Important :** ce PC est le **serveur** de l'église. L'application n'est accessible que
> lorsqu'il est **allumé** et **connecté à Internet**. Choisissez un PC qui reste allumé pendant
> les heures d'utilisation (secrétariat, bureau du pasteur…).

---

## 2. Préparer le PC

1. **Empêchez la mise en veille** :
   *Paramètres > Système > Alimentation et batterie > Écran et veille* → réglez
   « Mettre l'appareil en veille » sur **Jamais** (sur secteur).
2. **Installez les mises à jour Windows** en attente, puis redémarrez.
3. **Ayez sous la main** l'adresse e-mail de l'église et son mot de passe.
4. **Préparez un mot de passe pour la base de données** (PostgreSQL) :
   - 8 caractères au moins ;
   - sans espace, guillemet `"`, apostrophe `'`, ni les caractères `; % ^ & | < >`.

   **Écrivez-le sur papier et rangez-le en lieu sûr** : il sera demandé pour toute intervention
   sur la base (sauvegarde, restauration, assistance).

---

## 3. Télécharger le setup

1. Ouvrez le
   **[dossier de téléchargement EgliseApp (Google Drive)](https://drive.google.com/drive/folders/ID_DOSSIER_DRIVE)**.
2. Faites un clic droit sur **`Setup_EgliseApp_<version>.exe`** (la version la plus récente),
   puis **Télécharger**.
3. Si Google indique qu'il ne peut pas analyser le fichier (antivirus), cliquez sur
   **Télécharger quand même**.
4. Enregistrez le fichier (dans *Téléchargements*, par exemple).

---

## 4. Lancer l'installation

1. Faites un **clic droit** sur `Setup_EgliseApp_<version>.exe` → **Exécuter en tant
   qu'administrateur**.
2. Si Windows affiche **« Windows a protégé votre ordinateur »** : cliquez sur
   **Informations complémentaires**, puis **Exécuter quand même**.
3. **Tâches supplémentaires** : laissez cochée la case
   **« Rendre l'application accessible depuis Internet en HTTPS (Tailscale Funnel) »**.
   *(Décochée, l'application ne sera accessible que sur le réseau local de l'église.)*
4. **Accès depuis Internet** :
   - **E-mail de l'église (compte Tailscale)** : saisissez l'adresse e-mail de l'église ;
   - **Nom du serveur** : le nom proposé convient, cliquez sur **Suivant**.
     Il apparaîtra au début de l'adresse Internet.
5. **Base de données** :
   - si PostgreSQL n'est pas encore installé : **choisissez** le mot de passe préparé à l'étape 2,
     et saisissez-le deux fois ;
   - si PostgreSQL est déjà installé sur ce PC : saisissez **son mot de passe actuel**
     (utilisateur `postgres`). Le setup le vérifie tout de suite.
6. Cliquez sur **Installer**.

Le setup **télécharge** d'abord les logiciels nécessaires, avec une barre de progression
(plusieurs minutes selon la connexion). Il les installe ensuite, tout seul :
- **PostgreSQL** (la base de données), s'il est absent ;
- le **moteur .NET** nécessaire à l'application ;
- **Tailscale** (l'accès Internet) ;
- **EgliseApp** dans `C:\EgliseApp`, puis il **crée la base de données**.

Cette étape peut durer **10 à 20 minutes**. Ne fermez pas la fenêtre. Si Windows demande de
redémarrer, acceptez : l'installation reprend ensuite d'elle-même.

---

## 5. Connecter l'accès Internet (Tailscale)

Vers la fin de l'installation, un message annonce l'ouverture du navigateur.

1. Le navigateur s'ouvre sur **Tailscale**.
2. **Connectez-vous avec l'e-mail de l'église** (bouton Google, Microsoft…), ou créez le compte
   avec cette adresse.
   > Si le navigateur est déjà connecté à un **autre** compte (le vôtre, par exemple),
   > déconnectez-vous d'abord. Le setup vérifie le compte utilisé : s'il ne correspond pas à
   > l'e-mail saisi, il le signale et propose de recommencer.
3. Cliquez sur **Connect**.
4. D'autres pages Tailscale s'ouvrent ensuite pour **activer HTTPS** puis **Funnel** sur le
   compte de l'église : acceptez-les (**Enable**, **Approve**…).
5. Revenez à la fenêtre du setup : elle continue toute seule.

Vous avez **15 minutes** pour terminer la connexion dans le navigateur.

---

## 6. Fin de l'installation

La dernière page du setup affiche :
- l'**adresse Internet** de votre application (`https://….ts.net`) ;
- le **compte Tailscale** de l'église.

Ces informations, ainsi que le mot de passe PostgreSQL, sont aussi enregistrées dans le fichier :

```
C:\EgliseApp\Acces-Installation.txt
```

Ce fichier n'est lisible que par les administrateurs du PC. **Recopiez l'adresse Internet**,
vous en aurez besoin à l'étape suivante.

> L'adresse HTTPS peut mettre **quelques minutes** à répondre la toute première fois, le temps
> que le certificat de sécurité soit créé.

---

## 7. Premier accès

1. **Envoyez l'adresse Internet** de votre application à l'éditeur : **benitossavi@ymail.com**.
2. L'éditeur s'y connecte à distance et crée :
   - votre **église** ;
   - le **compte de votre administrateur**, qui doit être un **membre** de l'église.
3. Vous recevez l'identifiant et le mot de passe provisoire de l'administrateur.
   **Changez ce mot de passe** dès la première connexion (menu **Mon profil**).
4. L'administrateur enregistre ensuite les membres, puis crée les comptes des autres
   utilisateurs : chaque compte est lié à un membre de l'église.

**Période d'essai et abonnement** : l'application est utilisable gratuitement pendant la période
d'essai. L'abonnement se paie ensuite en ligne depuis **Paramètres > Abonnement**.

---

## 8. Au quotidien

### Ouvrir l'application
- Sur **n'importe quel appareil** : ouvrez l'adresse `https://….ts.net` dans le navigateur.
- Sur téléphone, vous pouvez l'**installer comme une application** : bouton **Installer** dans
  l'en-tête, ou menu du navigateur > *Ajouter à l'écran d'accueil*.
- Le PC serveur doit être **allumé et connecté**.

### Désactiver la traduction automatique
Si le navigateur propose de **traduire la page**, refusez (**Ne jamais traduire ce site**) :
la traduction automatique empêche l'application de réagir aux clics.

### Sauvegardes
- Une **sauvegarde automatique** de la base est faite **chaque soir à 19 h 30** si le PC est
  allumé, dans `C:\EgliseApp\Deploiement\Sauvegardes`.
- Copiez régulièrement ce dossier sur une **clé USB** ou un **disque externe**, ou activez la
  **sauvegarde en ligne (Google Drive)** proposée dans l'application.

### Mises à jour
Les nouvelles versions sont **proposées dans l'application**. Un administrateur les valide ;
elles s'installent ensuite toutes seules, avec une sauvegarde préalable de la base.

---

## 9. En cas de problème

| Problème | Que faire |
|---|---|
| « Windows a protégé votre ordinateur » | *Informations complémentaires* > *Exécuter quand même*. |
| « Le téléchargement des logiciels nécessaires a échoué » | Vérifiez la connexion, puis cliquez à nouveau sur **Installer**. Connexion trop faible : demandez à l'éditeur les fichiers à placer dans un dossier `Prerequis`, à côté du setup ; ils sont alors utilisés sans téléchargement. |
| « La préparation de la base de données a échoué » | Prenez une **photo du message complet** (il contient la fin du journal) et envoyez-la à l'éditeur. |
| Mot de passe PostgreSQL refusé | Si PostgreSQL était déjà installé, il faut **son** mot de passe actuel. Sinon, relancez le setup. |
| Le setup dit que Tailscale est connecté au **mauvais compte** | Acceptez de recommencer, déconnectez l'autre compte dans le navigateur, puis connectez-vous avec l'e-mail de l'église. |
| L'adresse `https://….ts.net` ne s'ouvre pas | Vérifiez que le **PC serveur est allumé et connecté**, et que l'icône **Tailscale** (près de l'horloge) indique *Connected*. Patientez quelques minutes après un redémarrage. |
| L'application fonctionne au bureau mais pas sur les téléphones | Même vérification : PC allumé, Tailscale connecté. Essayez aussi en données mobiles. |
| Les boutons ne réagissent plus | Désactivez la **traduction automatique** du navigateur, puis rechargez la page (F5). |
| Mot de passe d'un utilisateur oublié | Bouton **Mot de passe oublié** sur la page de connexion (questions de sécurité), ou demandez à l'administrateur. |

Pour toute autre difficulté, écrivez à **benitossavi@ymail.com** avec une **capture du message**
et l'**étape** concernée. Ne transmettez jamais vos mots de passe.

[← Retour à l'accueil](https://benitossavi.github.io/egliseapp-installation/)
