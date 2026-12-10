#!/bin/bash
# Nom du conteneur
conteneur="site"

# Vérifier que le conteneur existe
if ! docker inspect "$conteneur" > /dev/null 2>&1; then
    echo "Erreur : le conteneur '$conteneur' n'existe pas."
    exit 1
fi

# Garder uniquement les lignes de requêtes HTTP
logs=$(docker logs "$conteneur" 2>/dev/null | grep -E '"[A-Z]+ [^ ]+ HTTP/')

# S'arrêter s'il n'y a aucune visite
if [ -z "$logs" ]; then
    echo "Aucune visite enregistrée pour le conteneur '$conteneur'."
    exit 1
fi