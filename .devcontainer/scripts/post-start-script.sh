#!/bin/bash
# Script exécuté à chaque démarrage du conteneur
# Plus léger que post-create.sh, vérifie juste l'état et démarre les services si configuré

set -e

# Couleurs pour les messages
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

# Si AUTO_START_SERVER est défini et qu'un projet existe
if [ "${AUTO_START_SERVER}" = "true" ] && [ -f "mix.exs" ]; then
    echo -e "${BLUE}[INFO]${NC} Démarrage automatique du serveur Phoenix..."
    
    # Vérification rapide que les dépendances sont installées
    if [ ! -d "deps" ] || [ ! -d "_build" ]; then
        echo -e "${BLUE}[INFO]${NC} Installation rapide des dépendances..."
        mix deps.get
        mix deps.compile
    fi
    
    # Démarrage du serveur en arrière-plan
    echo -e "${GREEN}[SUCCESS]${NC} Serveur Phoenix accessible sur http://localhost:4000"
    mix phx.server &
    
    # Sauvegarde du PID pour pouvoir arrêter le serveur plus tard si nécessaire
    echo $! > /tmp/phoenix.pid
else
    echo -e "${BLUE}[INFO]${NC} Environnement prêt. Utilisez 'mix phx.server' pour démarrer Phoenix."
fi

# Affichage rapide des URLs importantes si le projet existe
if [ -f "mix.exs" ]; then
    echo ""
    echo "🔗 URLs disponibles :"
    echo "  • Application : http://localhost:4000"
    echo "  • LiveDashboard : http://localhost:4000/dashboard"
    if [ "${ENABLE_POSTGRES}" = "true" ]; then
        echo "  • PostgreSQL : localhost:5432"
    fi
    echo ""
fi