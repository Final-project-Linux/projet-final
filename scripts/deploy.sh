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
# Réessayer le curl jusqu'à 10 fois
for i in $(seq 1 10); do
    # Si le site répond, on sort de la boucle
    if curl -fs http://localhost:8081 > /dev/null; then
        # Afficher le succès
        echo "Déploiement réussi"
        # Quitter avec succès
        exit 0
    fi
    # Attendre 1 seconde avant le prochain essai
    sleep 1
done

# Aucun essai n'a réussi : afficher l'échec
echo "Échec du déploiement"
# Quitter avec un code d'erreur
exit 1
