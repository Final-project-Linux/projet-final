#!/bin/bash
# Statistiques de visites du site à partir des logs Docker
# Usage : ./scripts/stats.sh [nom-du-conteneur]
# Nom du conteneur : premier argument, "site" par défaut
conteneur="${1:-site}"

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

# Nombre total de requêtes, calculé à partir des lignes de logs HTTP du conteneur
requetes=$(echo "$logs" | wc -l)
# Nombre d'erreurs 404
erreurs=$(echo "$logs" | cut -d' ' -f9 | grep -c '^404$')
# IP la plus active
ip=$(echo "$logs" | cut -d' ' -f1 | sort | uniq -c | sort -rn | head -n 1 | awk '{print $2}')
# Page la plus demandée
page=$(echo "$logs" | cut -d' ' -f7 | sort | uniq -c | sort -rn | head -n 1 | awk '{print $2}')

# Afficher les quatre statistiques calculées avec des pipes
echo "Requêtes             : $requetes"
echo "Erreurs 404          : $erreurs"
echo "IP la plus active    : $ip"
echo "Page la plus demandée : $page"
