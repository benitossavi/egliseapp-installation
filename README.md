# EgliseApp — Installation

**EgliseApp** est une application web de gestion d'église : membres, ouvriers, nouveaux venus,
discipolat, trésorerie, comptabilité, mariages, agenda, secrétariat…

Ce dépôt contient **le programme d'installation** et **les guides** pour qu'une église installe
EgliseApp elle-même, sans déplacement de l'éditeur.

> Site de présentation : <https://benitossavi.github.io/egliseapp/>
> Contact de l'éditeur : **benitossavi@ymail.com**

---

## Quel mode d'installation choisir ?

| | **Mode 1 — PC de l'église + Tailscale Funnel** | **Mode 2 — Serveur loué chez un hébergeur** |
|---|---|---|
| Où tourne l'application | Sur un PC Windows de l'église | Sur un serveur (VPS Linux) loué |
| Adresse Internet | `https://<nom>.<réseau>.ts.net` (gratuite) | Votre propre nom de domaine, ex. `https://egliseapp.moneglise.org` |
| Coût | Gratuit (hors électricité et Internet) | Location du serveur + nom de domaine (par an) |
| Disponibilité | Seulement quand le PC est allumé et connecté | 24 h/24 |
| Compétences | Savoir lancer un programme d'installation | Savoir copier-coller des commandes (guidé pas à pas) |
| Durée | 30 à 45 minutes | 45 à 60 minutes, + délai du nom de domaine |
| Guide | **[Guide 1](https://github.com/benitossavi/egliseapp-installation/blob/main/guides/1-installation-windows-tailscale-funnel.md)** | **[Guide 2](https://github.com/benitossavi/egliseapp-installation/blob/main/guides/2-hebergement-vps-linux.md)** |

**En résumé :** pour commencer simplement, choisissez le **mode 1**. Si l'application doit être
accessible à tout moment, ou si plusieurs églises l'utilisent, choisissez le **mode 2**.

---

## Téléchargements

Les fichiers à télécharger sont dans le
**[dossier de téléchargement EgliseApp (Google Drive)](https://drive.google.com/drive/folders/ID_DOSSIER_DRIVE)** :

| Fichier | Pour |
|---|---|
| `Setup_EgliseApp_<version>.exe` | Mode 1 — PC Windows de l'église |
| `egliseapp-linux-x64.tar.gz` | Mode 2 — serveur Linux |
| `installer-egliseapp.sh` | Mode 2 — script d'installation du serveur (aussi dans ce dépôt, dossier [`linux/`](https://github.com/benitossavi/egliseapp-installation/blob/main/linux/installer-egliseapp.sh)) |

L'installation est **neuve et vide** : elle ne contient que les réglages de base (rôles, menus,
pays…). Aucune donnée d'une autre église n'est fournie.

---

## Après l'installation

1. **Envoyez l'adresse de votre application** à l'éditeur (benitossavi@ymail.com).
   Il crée à distance votre église et le compte de votre administrateur.
2. **Période d'essai** : l'application est utilisable gratuitement pendant la période d'essai.
   L'abonnement se paie ensuite en ligne, depuis le menu **Paramètres > Abonnement**.
   Sans abonnement, l'application reste consultable mais plus aucune saisie n'est possible.
3. **Mises à jour** : elles sont proposées automatiquement dans l'application ; un administrateur
   les valide.

---

## Besoin d'aide ?

Écrivez à **benitossavi@ymail.com** en indiquant :
- le mode d'installation (1 ou 2) ;
- l'étape où vous êtes bloqué ;
- une **photo ou capture** du message d'erreur.

Ne communiquez jamais vos mots de passe (PostgreSQL, Tailscale, comptes de l'application) par
e-mail ou par WhatsApp.
