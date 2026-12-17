# Image de base : PHP 8.4 avec le serveur Apache integre
FROM php:8.4-apache

# Copie uniquement le dossier site/ dans le dossier servi par Apache
COPY site/ /var/www/html/

# Apache ecoute sur le port 80 dans le conteneur.
# EXPOSE documente seulement ce port, il ne le publie pas :
# c'est l'option -p de docker run qui le publie (ex : docker run -p 8080:80 ...)
EXPOSE 80
