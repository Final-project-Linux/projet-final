# Image de base : PHP 8.4 avec le serveur Apache integre
FROM php:8.4-apache

# Copie uniquement le dossier site/ dans le dossier servi par Apache
COPY site/ /var/www/html/

# Apache ecoute sur le port 80 dans le conteneur
EXPOSE 80
