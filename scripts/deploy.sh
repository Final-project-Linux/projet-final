#!/bin/bash
# Se placer à la racine du dépôt
cd "$(dirname "$0")/.." || exit 1
# Récupérer les dernières modifications
git pull || exit 1
