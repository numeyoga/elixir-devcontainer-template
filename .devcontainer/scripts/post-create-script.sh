#!/bin/bash
# Script d'initialisation post-création du conteneur
# Ce script est exécuté une seule fois après la création du conteneur

set -e # Arrêt en cas d'erreur

# Couleurs pour les messages
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Fonction d'affichage des messages
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# En-tête de bienvenue
echo ""
echo "═══════════════════════════════════════════════════════════════"
echo "   🧪 Initialisation de l'environnement Elixir/Phoenix"
echo "═══════════════════════════════════════════════════════════════"
echo ""

# Vérification des variables d'environnement
log_info "Configuration détectée :"
echo "  • Type de base de données : ${DATABASE_TYPE:-sqlite}"
echo "  • PostgreSQL activé : ${ENABLE_POSTGRES:-false}"
echo "  • SQLite activé : ${ENABLE_SQLITE:-true}"
echo "  • Environnement Mix : ${MIX_ENV:-dev}"
echo ""

# Mise à jour des outils Elixir globaux
log_info "Mise à jour des outils Elixir..."
mix local.hex --force --if-missing
mix local.rebar --force --if-missing

# Installation/mise à jour de Phoenix si nécessaire
if ! mix archive | grep -q "phx_new"; then
    log_info "Installation de Phoenix..."
    mix archive.install hex phx_new --force
else
    log_success "Phoenix est déjà installé"
fi

# Vérification de la présence d'un projet Phoenix
if [ -f "mix.exs" ]; then
    log_info "Projet Phoenix détecté, installation des dépendances..."
    
    # Installation des dépendances Elixir
    log_info "Installation des dépendances Elixir..."
    mix deps.get
    
    # Compilation des dépendances
    log_info "Compilation des dépendances..."
    mix deps.compile
    
    # Configuration de la base de données selon le type
    if [ "${DATABASE_TYPE}" = "postgres" ] || [ "${ENABLE_POSTGRES}" = "true" ]; then
        log_info "Configuration de PostgreSQL..."
        
        # Attente que PostgreSQL soit prêt
        if [ "${ENABLE_POSTGRES}" = "true" ]; then
            log_info "Attente de la disponibilité de PostgreSQL..."
            max_attempts=30
            attempt=0
            
            while [ $attempt -lt $max_attempts ]; do
                if pg_isready -h db -U ${POSTGRES_USER:-postgres} > /dev/null 2>&1; then
                    log_success "PostgreSQL est prêt"
                    break
                fi
                
                attempt=$((attempt + 1))
                echo -n "."
                sleep 1
            done
            
            if [ $attempt -eq $max_attempts ]; then
                log_warning "PostgreSQL n'est pas encore disponible, configuration manuelle nécessaire"
            fi
        fi
        
        # Création de la base de données si elle n'existe pas
        if mix ecto.create 2>/dev/null; then
            log_success "Base de données PostgreSQL créée"
        else
            log_info "Base de données PostgreSQL déjà existante"
        fi
        
        # Migration de la base de données
        if [ -d "priv/repo/migrations" ] && [ "$(ls -A priv/repo/migrations 2>/dev/null)" ]; then
            log_info "Exécution des migrations..."
            mix ecto.migrate
            log_success "Migrations appliquées"
        else
            log_info "Aucune migration à appliquer"
        fi
        
    elif [ "${DATABASE_TYPE}" = "sqlite" ] || [ "${ENABLE_SQLITE}" = "true" ]; then
        log_info "Configuration de SQLite..."
        
        # Création du répertoire pour SQLite si nécessaire
        mkdir -p priv/database
        
        # Configuration de la base de données SQLite
        if [ -f "config/dev.exs" ]; then
            if grep -q "Ecto.Adapters.SQLite3" config/dev.exs 2>/dev/null; then
                log_info "Configuration SQLite détectée"
                
                # Création et migration de la base SQLite
                if mix ecto.create 2>/dev/null; then
                    log_success "Base de données SQLite créée"
                else
                    log_info "Base de données SQLite déjà existante"
                fi
                
                if [ -d "priv/repo/migrations" ] && [ "$(ls -A priv/repo/migrations 2>/dev/null)" ]; then
                    log_info "Exécution des migrations SQLite..."
                    mix ecto.migrate
                    log_success "Migrations SQLite appliquées"
                fi
            else
                log_warning "Configuration SQLite non détectée dans config/dev.exs"
                log_info "Assurez-vous d'avoir configuré Ecto avec SQLite3"
            fi
        fi
    fi
    
    # Seeds de la base de données si disponibles
    if [ -f "priv/repo/seeds.exs" ]; then
        log_info "Exécution des seeds..."
        mix run priv/repo/seeds.exs
        log_success "Seeds appliqués"
    fi
    
    # Installation des dépendances JavaScript si nécessaire
    if [ -f "assets/package.json" ]; then
        log_info "Installation des dépendances JavaScript..."
        cd assets
        
        # Détection du gestionnaire de paquets préféré
        if [ -f "pnpm-lock.yaml" ]; then
            log_info "Utilisation de pnpm..."
            pnpm install
        elif [ -f "yarn.lock" ]; then
            log_info "Utilisation de yarn..."
            yarn install
        else
            log_info "Utilisation de npm..."
            npm install
        fi
        
        cd ..
        log_success "Dépendances JavaScript installées"
    fi
    
    # Compilation des assets
    if [ -f "assets/webpack.config.js" ] || [ -f "assets/tailwind.config.js" ]; then
        log_info "Compilation des assets..."
        mix assets.deploy
        log_success "Assets compilés"
    fi
    
    # Création du répertoire pour Dialyzer PLTs
    mkdir -p priv/plts
    
    # Configuration de Dialyzer (analyse statique)
    if grep -q "dialyxir" mix.exs 2>/dev/null; then
        log_info "Configuration de Dialyzer pour l'analyse statique..."
        log_warning "La création des PLTs peut prendre plusieurs minutes la première fois"
        mix dialyzer --plt || true
        log_success "Dialyzer configuré"
    fi
    
else
    log_warning "Aucun projet Phoenix détecté dans /workspace"
    log_info "Pour créer un nouveau projet Phoenix :"
    echo ""
    echo "  ${GREEN}# Application standard avec PostgreSQL :${NC}"
    echo "  mix phx.new . --app mon_app"
    echo ""
    echo "  ${GREEN}# Application avec SQLite3 :${NC}"
    echo "  mix phx.new . --app mon_app --database sqlite3"
    echo ""
    echo "  ${GREEN}# API REST uniquement :${NC}"
    echo "  mix phx.new . --app mon_app --no-html --no-assets"
    echo ""
    echo "  ${GREEN}# Application LiveView :${NC}"
    echo "  mix phx.new . --app mon_app --live"
    echo ""
fi

# Configuration Git si nécessaire
if [ ! -d ".git" ]; then
    log_info "Initialisation du dépôt Git..."
    git init
    
    # Création d'un .gitignore si absent
    if [ ! -f ".gitignore" ]; then
        cat > .gitignore << 'EOF'
# Elixir/Phoenix
/_build/
/cover/
/deps/
/doc/
/.fetch
erl_crash.dump
*.ez
*.beam
/config/*.secret.exs
.elixir_ls/
/priv/plts/*.plt
/priv/plts/*.plt.hash

# Database
/priv/database/*.db
/priv/database/*.db-shm
/priv/database/*.db-wal

# Static artifacts
/assets/node_modules/
/priv/static/

# Environment
.env
.env.local
.env.*.local

# IDE
.vscode/
.idea/
*.swp
*.swo
*~
.DS_Store

# Test coverage
/cover/

# Logs
/logs/
*.log
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# Temporary files
/tmp/
EOF
        log_success "Fichier .gitignore créé"
    fi
    
    log_success "Dépôt Git initialisé"
fi

# Création du fichier .env si absent
if [ ! -f ".env" ] && [ -f ".env.example" ]; then
    log_info "Création du fichier .env depuis .env.example..."
    cp .env.example .env
    log_success "Fichier .env créé (pensez à le personnaliser)"
fi

# Affichage des informations finales
echo ""
echo "═══════════════════════════════════════════════════════════════"
echo "   ✅ Environnement initialisé avec succès !"
echo "═══════════════════════════════════════════════════════════════"
echo ""
echo "📚 Commandes utiles :"
echo ""
echo "  ${GREEN}mix phx.server${NC}     - Démarrer le serveur Phoenix"
echo "  ${GREEN}iex -S mix${NC}         - Lancer une console interactive"
echo "  ${GREEN}mix test${NC}           - Exécuter les tests"
echo "  ${GREEN}mix format${NC}         - Formater le code"
echo "  ${GREEN}mix credo${NC}          - Analyser la qualité du code"
echo "  ${GREEN}mix docs${NC}           - Générer la documentation"
echo ""

# Vérification de la santé de l'environnement
log_info "Vérification finale de l'environnement..."
elixir --version
echo ""
node --version
echo ""

log_success "Environnement prêt pour le développement ! 🚀"