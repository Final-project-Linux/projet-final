# Projet final : Linux, GitHub et Docker (équipe Final-project-Linux)

Déploiement d'un site web avec Linux, Docker et GitHub

![Docker](https://img.shields.io/badge/Docker-php%3A8.4--apache-blue)
![GitHub Actions](https://img.shields.io/badge/GitHub%20Actions-build%20obligatoire-green)
![Bash](https://img.shields.io/badge/Bash-deploy%20%2B%20stats-black)

## Sommaire

- [Présentation](#présentation)
- [Architecture](#architecture)
- [Arborescence du dépôt](#arborescence-du-dépôt)
- [Installation sur un serveur neuf](#installation-sur-un-serveur-neuf)
- [Utilisation au quotidien](#utilisation-au-quotidien)
- [Docker](#docker)
- [Les scripts Bash](#les-scripts-bash)
- [Intégration continue](#intégration-continue)
- [Méthode de travail GitHub](#méthode-de-travail-github)
- [Qui a fait quoi](#qui-a-fait-quoi)
- [Captures](#captures)
- [Dépannage](#dépannage)

## Présentation

Ce projet déploie le site vitrine **TechNova**, une page de présentation d'entreprise technologique (accueil, services — développement web, intelligence artificielle, cloud et DevOps, cybersécurité —, à propos et contact), écrite en HTML, CSS et JavaScript dans le dossier `site/`.

L'objectif n'était pas seulement d'afficher une page : le site est **conteneurisé avec Docker**, **déployé par un script Bash** qui met à jour le code, reconstruit l'image, remplace le conteneur et vérifie tout seul que le site répond, **supervisé par un second script** qui calcule les statistiques de visites à partir des logs, et **protégé par GitHub** : chaque modification passe par une issue, une branche, une pull request relue par un autre membre de l'équipe et un contrôle automatique qui construit l'image avant toute fusion.

## Architecture

```text
Navigateur / curl
      │  http://final-project-linux.test:8081
      ▼
Machine Linux (port 8081)
      │  publication de port 8081 → 80
      ▼
Conteneur Docker « site » (image projet-final, php:8.4-apache)
      │
      ▼
Apache sert /var/www/html/  ←  copie du dossier site/
```

- Le domaine local `final-project-linux.test` pointe vers `127.0.0.1` grâce au fichier `/etc/hosts`.
- Le port **8081** de la machine est publié vers le port **80** d'Apache dans le conteneur.
- Seul le dossier `site/` entre dans l'image : les scripts, le README et la configuration GitHub restent à l'extérieur.

## Arborescence du dépôt

```text
projet-final/
├── .github/
│   └── workflows/
│       └── docker.yml      # Workflow GitHub Actions : construit l'image à chaque PR
├── scripts/
│   ├── deploy.sh           # Déploiement complet en une commande
│   └── stats.sh            # Statistiques de visites depuis les logs Docker
├── site/
│   ├── index.html          # Page TechNova
│   ├── style.css           # Mise en forme du site
│   └── script.js           # Interactions (menu, etc.)
├── .dockerignore           # Fichiers exclus du contexte Docker
├── Dockerfile              # Image php:8.4-apache + copie de site/
└── README.md               # Ce fichier
```

## Installation sur un serveur neuf

Prérequis : **Git** et **Docker** installés, et un utilisateur ayant le droit d'utiliser Docker.

```bash
# 1. Cloner le dépôt
git clone https://github.com/Final-project-Linux/projet-final.git
cd projet-final

# 2. Ajouter le domaine local du projet
echo "127.0.0.1 final-project-linux.test" | sudo tee -a /etc/hosts

# 3. Déployer le site (mise à jour, construction, lancement, vérification)
./scripts/deploy.sh

# 4. Vérifier que le site répond
curl http://final-project-linux.test:8081
```

Si tout se passe bien, `deploy.sh` affiche **« Déploiement réussi »** et le site est accessible dans le navigateur à l'adresse **http://final-project-linux.test:8081**.

## Utilisation au quotidien

| Besoin | Commande |
| --- | --- |
| Mettre le site à jour après un nouveau commit sur `main` | `./scripts/deploy.sh` |
| Voir les statistiques de visites | `./scripts/stats.sh` |
| Statistiques d'un autre conteneur | `./scripts/stats.sh nom-du-conteneur` |
| Vérifier le site en ligne de commande | `curl http://final-project-linux.test:8081` |
| Voir l'état du conteneur | `docker ps` |
| Lire les logs du site | `docker logs site` |
| Arrêter le site | `docker stop site` |

## Docker

Le `Dockerfile` est volontairement simple et commenté ligne par ligne :

```dockerfile
# Image de base : PHP 8.4 avec le serveur Apache intégré
FROM php:8.4-apache

# Copie uniquement le dossier site/ dans le dossier servi par Apache
COPY site/ /var/www/html/

# Apache écoute sur le port 80 dans le conteneur.
EXPOSE 80
```

- **`FROM php:8.4-apache`** : image officielle contenant PHP 8.4 et Apache déjà configuré.
- **`COPY site/ /var/www/html/`** : seul le site entre dans l'image, rien d'autre.
- **`EXPOSE 80`** : documente le port d'Apache ; c'est l'option `-p 8081:80` de `docker run` qui publie réellement le port sur la machine.

Le fichier `.dockerignore` exclut `.git`, `.github`, `scripts` et `README.md` du contexte de construction : l'image reste propre, légère et ne contient que ce qui sert à afficher le site.

## Les scripts Bash

Les deux scripts sont commentés et se terminent avec un code de sortie clair : `0` si tout va bien, `1` en cas d'erreur.

### `scripts/deploy.sh` — déployer en une commande

1. Se place à la racine du dépôt, quel que soit le dossier depuis lequel on l'appelle.
2. Récupère les dernières modifications avec `git pull`.
3. Reconstruit l'image Docker `projet-final`.
4. Supprime l'ancien conteneur `site` s'il existe.
5. Lance le nouveau conteneur en arrière-plan, avec le port 8081 publié vers le port 80.
6. Vérifie le site avec `curl`, en réessayant jusqu'à **10 fois** à une seconde d'intervalle pour laisser Apache démarrer.
7. Affiche « Déploiement réussi » et sort avec le code `0`, ou « Échec du déploiement » avec le code `1` si le site ne répond toujours pas.

### `scripts/stats.sh` — les visites en un coup d'œil

```bash
./scripts/stats.sh          # conteneur « site » par défaut
./scripts/stats.sh site     # nom du conteneur en argument
```

Le script vérifie d'abord que le conteneur existe, récupère ses logs Docker, ne garde que les lignes de requêtes HTTP, puis calcule quatre statistiques en enchaînant les commandes avec des **pipes** (`grep`, `cut`, `sort`, `uniq`, `awk`, `wc`) :

```text
Requêtes             : 42
Erreurs 404          : 3
IP la plus active    : 172.17.0.1
Page la plus demandée : /
```

Si le conteneur n'existe pas ou si aucune visite n'est enregistrée, le script affiche un message d'erreur explicite et se termine avec le code `1`.

## Intégration continue

Le workflow GitHub Actions `.github/workflows/docker.yml`, nommé **« Docker »**, se déclenche à **chaque pull request**. Son job `build`, exécuté sur `ubuntu-latest`, récupère le code du dépôt (`actions/checkout@v4`) puis construit l'image avec `docker build -t projet-final .`.

Ce contrôle n'est pas décoratif : le check **`build` est obligatoire** dans le ruleset de la branche `main`. Si l'image ne se construit pas, la fusion est bloquée.

## Méthode de travail GitHub

Chaque tâche de l'équipe a suivi le même circuit, sans exception :

1. Une **issue** attribuée à un membre.
2. Une **branche** dédiée, par exemple `feat/6-workflow-docker` ou `fix/18-stats-commentaire`.
3. Au moins **trois commits** au format `type: description`.
4. Une **pull request** contenant `Closes #numéro`, avec un relecteur désigné.
5. Le relecteur commente au moins une ligne et demande une modification (**Request changes**).
6. L'auteur pousse un **commit de correction**.
7. Le relecteur **approuve**.
8. Fusion en **Squash and merge** : l'issue se ferme automatiquement et la branche est supprimée.

La branche `main` est protégée par le ruleset **`protect-main`** : pull request obligatoire, au moins une approbation, check `build` obligatoire, suppressions et force-push bloqués. Un **conflit Git volontaire** sur le titre du README a également été créé entre deux branches, puis résolu en fusionnant `main` dans la branche concernée, comme demandé dans le sujet.

## Qui a fait quoi

| Membre | Travail réalisé |
| --- | --- |
| **Moheieddine** | Le site TechNova (`site/`) et le script de déploiement `scripts/deploy.sh` |
| **Aymen** | Le `Dockerfile`, le `.dockerignore` et le workflow GitHub Actions |
| **Nassim** | Le script de statistiques `scripts/stats.sh` et ce README |

## Captures

### Déploiement réussi avec `deploy.sh`

![Déploiement réussi](docs/captures/deploy.png)

### Statistiques de visites avec `stats.sh`

![Statistiques du site](docs/captures/stats.png)

### Vérification du site avec `curl`

![Vérification avec curl](docs/captures/curl.png)

## Dépannage

- **`curl` ne répond pas** : vérifier que le conteneur tourne avec `docker ps`, puis relancer `./scripts/deploy.sh`.
- **« Le conteneur 'site' n'existe pas »** dans `stats.sh` : le site n'est pas déployé, lancer d'abord `./scripts/deploy.sh`.
- **« Aucune visite enregistrée »** : ouvrir le site une fois dans le navigateur ou avec `curl`, puis relancer `./scripts/stats.sh`.
- **Le domaine ne répond pas mais `localhost:8081` fonctionne** : vérifier la ligne `127.0.0.1 final-project-linux.test` dans `/etc/hosts`.
- **Port 8081 déjà utilisé** : arrêter le conteneur ou le programme qui occupe le port, puis relancer le déploiement.
