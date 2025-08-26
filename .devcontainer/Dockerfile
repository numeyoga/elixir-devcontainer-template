# Arguments de build pour permettre la personnalisation des versions
ARG ELIXIR_VERSION=1.17
ARG ALPINE_VERSION=3.20

# Image de base Elixir officielle avec Alpine pour la légèreté
FROM elixir:${ELIXIR_VERSION}-alpine AS base

# Réinstallation des arguments après FROM pour les utiliser dans le build
ARG NODE_VERSION=20

# Métadonnées de l'image pour la traçabilité
LABEL maintainer="Your Name <your.email@example.com>" \
      description="Environnement de développement Elixir/Phoenix avec support SQLite et PostgreSQL" \
      elixir.version="${ELIXIR_VERSION}" \
      alpine.version="${ALPINE_VERSION}" \
      node.version="${NODE_VERSION}"

# Configuration des variables d'environnement système
ENV LANG=C.UTF-8 \
    LANGUAGE=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    HOME=/home/vscode \
    TERM=xterm-256color

# Installation des dépendances système en une seule couche pour optimiser la taille
RUN apk update && apk upgrade && apk add --no-cache \
    # === Outils de build essentiels ===
    build-base \
    gcc \
    g++ \
    make \
    cmake \
    autoconf \
    automake \
    libtool \
    # === Bibliothèques système ===
    libc-dev \
    linux-headers \
    ncurses-dev \
    openssl-dev \
    unixodbc-dev \
    # === Support des bases de données ===
    postgresql16-client \
    postgresql16-dev \
    sqlite \
    sqlite-dev \
    # === Node.js et gestionnaires de paquets JavaScript ===
    nodejs \
    npm \
    # === Outils de surveillance de fichiers pour le hot-reload ===
    inotify-tools \
    # === Outils de développement et debugging ===
    git \
    bash \
    bash-completion \
    curl \
    wget \
    jq \
    htop \
    tree \
    vim \
    nano \
    # === Support SSL/TLS et certificats ===
    ca-certificates \
    openssl \
    # === Outils système pour la gestion utilisateur ===
    sudo \
    shadow \
    # === Support de l'internationalisation ===
    gettext \
    # === Outils de compression ===
    tar \
    gzip \
    bzip2 \
    xz \
    # === Support ImageMagick pour le traitement d'images ===
    imagemagick \
    imagemagick-dev \
    # === Support Python (pour certains outils Node.js) ===
    python3 \
    py3-pip \
    # === Outils réseau pour le debugging ===
    iputils \
    net-tools \
    bind-tools \
    # === Support Docker CLI pour Docker-in-Docker ===
    docker-cli \
    docker-compose \
    && rm -rf /var/cache/apk/*

# Installation de pnpm et yarn comme alternatives à npm
RUN npm install -g pnpm@latest yarn@latest

# Création de l'utilisateur de développement non-root
RUN addgroup -g 1000 vscode && \
    adduser -D -u 1000 -G vscode -s /bin/bash vscode && \
    # Ajout au groupe docker pour Docker-in-Docker
    addgroup vscode docker && \
    # Configuration sudo sans mot de passe pour le développement
    echo "vscode ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers.d/vscode && \
    chmod 0440 /etc/sudoers.d/vscode

# Création de la structure de répertoires avec les bonnes permissions
RUN mkdir -p /workspace \
             /home/vscode/.mix \
             /home/vscode/.hex \
             /home/vscode/.cache \
             /home/vscode/.config \
             /workspace/deps \
             /workspace/_build \
             /workspace/assets/node_modules \
             /workspace/priv/database \
             /workspace/priv/plts && \
    chown -R vscode:vscode /workspace /home/vscode

# Passage à l'utilisateur non-root
USER vscode
WORKDIR /home/vscode

# Installation globale des outils Elixir pour l'utilisateur
RUN mix local.hex --force && \
    mix local.rebar --force

# Installation des archives Mix essentielles
RUN mix archive.install hex phx_new --force && \
    mix archive.install hex ex_doc --force

# Configuration du shell Bash avec autocomplétion et personnalisation
RUN echo 'export PS1="\[\033[1;32m\]🧪 \[\033[1;34m\]\w\[\033[0m\] $ "' >> ~/.bashrc && \
    echo 'alias ll="ls -la"' >> ~/.bashrc && \
    echo 'alias gs="git status"' >> ~/.bashrc && \
    echo 'alias gc="git commit"' >> ~/.bashrc && \
    echo 'alias gp="git push"' >> ~/.bashrc && \
    echo 'alias mix-reset="mix ecto.drop && mix ecto.create && mix ecto.migrate && mix run priv/repo/seeds.exs"' >> ~/.bashrc && \
    echo 'alias iex-app="iex -S mix phx.server"' >> ~/.bashrc && \
    echo 'alias test-watch="mix test.watch"' >> ~/.bashrc && \
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc

# Configuration Git globale pour l'utilisateur
RUN git config --global init.defaultBranch main && \
    git config --global pull.rebase false && \
    git config --global core.editor nano

# Changement vers le répertoire de travail
WORKDIR /workspace

# Configuration des variables d'environnement Elixir/Phoenix
ENV MIX_ENV=dev \
    HEX_HOME=/home/vscode/.hex \
    MIX_HOME=/home/vscode/.mix \
    PATH="/home/vscode/.local/bin:/home/vscode/.mix/escripts:$PATH"

# Exposition des ports standards
# 4000: Phoenix HTTP
# 4001: Phoenix LiveReload WebSocket
# 4002: Phoenix LiveDashboard (optionnel)
# 5432: PostgreSQL (si utilisé)
EXPOSE 4000 4001 4002 5432

# Healthcheck pour vérifier que le conteneur est opérationnel
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD elixir --version || exit 1

# Point d'entrée par défaut
ENTRYPOINT ["/bin/bash"]

# Commande par défaut (sera remplacée par docker-compose)
CMD ["-c", "sleep infinity"]