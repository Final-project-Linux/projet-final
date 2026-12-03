#!/bin/bash
# Se placer à la racine du dépôt
cd "$(dirname "$0")/.." || exit 1
# Récupérer les dernières modifications
git pull || exit 1
# Reconstruire l'image
docker build -t projet-final . || exit 1
# Supprimer l'ancien conteneur
docker rm -f site
# Lancer le nouveau conteneur sur le port 8081
docker run -d --name site -p 8081:80 projet-final || exit 1
