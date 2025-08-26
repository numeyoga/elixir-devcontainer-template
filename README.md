# 🧪 Template DevContainer Elixir/Phoenix

Un template GitHub complet pour démarrer rapidement des projets Elixir/Phoenix avec un environnement de développement containerisé, une intégration CI/CD, et le support flexible de SQLite et PostgreSQL.

## 🎯 Pourquoi utiliser ce template ?

Le développement Elixir/Phoenix peut présenter des défis d'installation et de configuration, particulièrement lorsque vous jonglez entre plusieurs projets avec des versions différentes. Ce template résout ces problèmes en offrant un environnement de développement isolé, reproductible et complet qui fonctionne identiquement sur Windows, macOS et Linux.

Les avantages principaux de cette approche incluent l'isolation complète de chaque projet évitant les conflits de versions, la reproductibilité garantie entre tous les développeurs de votre équipe, la configuration automatique de l'environnement sans installation manuelle, et l'intégration native avec VSCode pour une expérience de développement optimale.

## 📋 Prérequis

Avant de commencer, assurez-vous d'avoir installé les outils suivants sur votre machine. Docker Desktop version 20.10 ou supérieure est nécessaire, disponible sur docker.com pour votre système d'exploitation. Visual Studio Code est requis avec l'extension Dev Containers (ms-vscode-remote.remote-containers) installée depuis le marketplace VSCode. Git doit être installé pour cloner le template et gérer votre code. Un minimum de 4 GB de RAM alloués à Docker est recommandé pour des performances optimales, configurable dans les préférences de Docker Desktop.

## 🚀 Démarrage rapide

### Étape 1 : Créer un nouveau projet depuis ce template

La première étape consiste à créer votre propre repository à partir de ce template. Sur GitHub, cliquez sur le bouton vert "Use this template" en haut de cette page, puis sélectionnez "Create a new repository". Nommez votre nouveau repository selon votre projet, par exemple "mon-app-phoenix". Choisissez la visibilité publique ou privée selon vos besoins, puis cliquez sur "Create repository from template".

### Étape 2 : Cloner votre nouveau projet

Une fois votre repository créé, clonez-le localement sur votre machine :

```bash
git clone https://github.com/VOTRE_USERNAME/votre-projet.git
cd votre-projet
```

### Étape 3 : Configurer l'environnement

La configuration de votre environnement se fait via le fichier `.env`. Commencez par copier le fichier d'exemple :

```bash
cp .env.example .env
```

Ouvrez le fichier `.env` dans votre éditeur et personnalisez les valeurs selon vos besoins. Les paramètres les plus importants à configurer sont le nom du projet qui sera utilisé pour identifier vos conteneurs, le type de base de données principale entre SQLite pour le développement rapide ou PostgreSQL pour les projets plus complexes, et la clé secrète Phoenix que vous devez absolument régénérer pour la sécurité.

### Étape 4 : Ouvrir dans VSCode avec DevContainer

Lancez VSCode dans le dossier de votre projet avec la commande `code .` ou en ouvrant VSCode puis File → Open Folder. Une fois le projet ouvert, VSCode détectera automatiquement la configuration DevContainer. Vous verrez une notification vous proposant de rouvrir le projet dans le conteneur. Cliquez sur "Reopen in Container" ou utilisez la palette de commandes (F1) et tapez "Dev Containers: Reopen in Container".

La première construction du conteneur prendra entre 3 et 5 minutes selon votre connexion internet et les performances de votre machine. Les lancements suivants seront quasi-instantanés grâce au système de cache Docker.

### Étape 5 : Créer votre application Phoenix

Une fois dans le conteneur, le terminal intégré de VSCode s'exécute directement dans l'environnement containerisé. Vous pouvez maintenant créer votre application Phoenix selon vos besoins.

Pour une application standard avec interface web et PostgreSQL :
```bash
mix phx.new . --app mon_app
```

Pour une application utilisant SQLite comme base de données :
```bash
mix phx.new . --app mon_app --database sqlite3
```

Pour une API REST sans interface HTML :
```bash
mix phx.new . --app mon_app --no-html --no-assets
```

Pour une application avec LiveView intégré :
```bash
mix phx.new . --app mon_app --live
```

## 🔧 Configuration détaillée

### Choix de la base de données

Ce template offre une flexibilité totale pour le choix de votre base de données. Vous pouvez utiliser SQLite seul, PostgreSQL seul, ou les deux simultanément selon les besoins de votre projet.

#### Configuration SQLite uniquement

SQLite est parfait pour le prototypage rapide, les petits projets, ou lorsque vous voulez éviter la complexité d'un serveur de base de données séparé. Pour utiliser uniquement SQLite, configurez votre `.env` ainsi :

```bash
DATABASE_TYPE=sqlite
ENABLE_SQLITE=true
ENABLE_POSTGRES=false
SQLITE_PATH=/workspace/priv/database/dev.db
```

Les avantages de SQLite incluent sa simplicité sans serveur à gérer, sa légèreté avec une empreinte mémoire minimale, sa portabilité avec un seul fichier pour toute la base, et sa rapidité pour les opérations de lecture. Les limitations concernent principalement la concurrence limitée pour les écritures simultanées et l'absence de certaines fonctionnalités avancées SQL.

#### Configuration PostgreSQL uniquement

PostgreSQL est recommandé pour les applications de production, les projets nécessitant des fonctionnalités SQL avancées, ou lorsque vous travaillez avec des données complexes. Pour utiliser uniquement PostgreSQL :

```bash
DATABASE_TYPE=postgres
ENABLE_SQLITE=false
ENABLE_POSTGRES=true
POSTGRES_USER=postgres
POSTGRES_PASSWORD=mon_mot_de_passe_securise
POSTGRES_DB=mon_app_dev
```

PostgreSQL offre des fonctionnalités avancées comme les types JSON natifs, les index sophistiqués, les transactions complexes, et une excellente gestion de la concurrence. Il nécessite cependant plus de ressources système et une configuration initiale plus complexe.

#### Configuration double base de données

Pour certains projets, vous pourriez vouloir utiliser les deux bases de données, par exemple SQLite pour les tests rapides et PostgreSQL pour l'environnement de staging. Cette configuration est possible :

```bash
DATABASE_TYPE=postgres  # Base principale
ENABLE_SQLITE=true
ENABLE_POSTGRES=true
```

Dans cette configuration, vous pouvez facilement basculer entre les bases en modifiant votre configuration Ecto selon l'environnement ou les besoins spécifiques.

### Extensions VSCode recommandées

Le template installe automatiquement un ensemble d'extensions VSCode soigneusement sélectionnées pour optimiser votre expérience de développement Elixir/Phoenix. Ces extensions sont organisées en plusieurs catégories pour répondre à tous les aspects du développement.

Les extensions de support du langage Elixir incluent ElixirLS qui fournit l'autocomplétion intelligente, le refactoring et le go-to-definition. L'intégration Credo analyse votre code en temps réel pour maintenir la qualité et la cohérence. Les snippets Elixir accélèrent l'écriture du code avec des modèles prédéfinis.

Pour Phoenix Framework, l'extension officielle Phoenix apporte le support complet des templates HEEX et LiveView avec coloration syntaxique et autocomplétion. Le formateur HEEX garantit un formatage cohérent de vos templates.

Les outils de base de données comprennent des clients intégrés pour PostgreSQL et SQLite permettant d'explorer et requêter vos bases directement depuis VSCode. SQLTools offre une interface unifiée pour travailler avec différents types de bases de données.

### Structure des volumes Docker

La configuration des volumes Docker a été optimisée pour maximiser les performances tout en préservant vos données importantes. Les volumes nommés sont utilisés pour les répertoires à fort trafic I/O, ce qui améliore considérablement les performances, particulièrement sur Windows et macOS.

Le volume `elixir-deps` stocke vos dépendances Hex, évitant de les retélécharger à chaque reconstruction. Le volume `elixir-build` contient les artefacts de compilation, accélérant significativement les recompilations. Le volume `node-modules` isole les dépendances JavaScript du système de fichiers de l'hôte. Le volume `elixir-plts` préserve les fichiers Dialyzer PLT qui prennent du temps à générer.

## 🔄 Workflows GitHub Actions

Le template inclut une configuration CI/CD complète qui s'exécute automatiquement sur GitHub Actions. Cette pipeline assure la qualité et la stabilité de votre code à chaque commit.

### Pipeline de qualité du code

Le job de qualité vérifie automatiquement le formatage du code avec `mix format`, analyse la qualité avec Credo pour détecter les problèmes de style et les code smells, identifie les dépendances obsolètes, et effectue un audit de sécurité des dépendances. Ces vérifications garantissent que votre code reste maintenable et sécurisé.

### Tests multi-bases de données

Les tests sont exécutés en parallèle sur SQLite et PostgreSQL pour garantir la compatibilité avec les deux systèmes. Chaque suite de tests crée sa propre base de données isolée, exécute les migrations, lance tous les tests avec couverture de code, et génère des rapports de couverture téléchargeables.

### Analyse statique avec Dialyzer

Dialyzer effectue une analyse statique approfondie de votre code pour détecter les erreurs de typage, les conditions impossibles, et les bugs subtils que les tests pourraient manquer. Les PLTs (Persistent Lookup Tables) sont mises en cache pour accélérer les analyses suivantes.

### Compilation des assets

Le workflow vérifie que vos assets JavaScript et CSS se compilent correctement, garantissant que l'application est prête pour le déploiement. Il installe les dépendances Node.js, compile les assets avec Webpack ou esbuild, et vérifie la présence des fichiers générés.

## 📚 Commandes utiles

Voici les commandes essentielles pour travailler efficacement avec votre projet Phoenix dans le DevContainer.

Pour la gestion du serveur et de l'application, utilisez `mix phx.server` pour démarrer le serveur Phoenix sur le port 4000, `iex -S mix phx.server` pour démarrer le serveur avec une console interactive permettant d'explorer votre application en temps réel, et `mix phx.routes` pour afficher toutes les routes définies dans votre application.

Les commandes de base de données incluent `mix ecto.create` pour créer la base de données, `mix ecto.migrate` pour exécuter les migrations en attente, `mix ecto.rollback` pour annuler la dernière migration, et `mix ecto.reset` pour réinitialiser complètement la base (drop, create, migrate, seed).

Pour les tests et la qualité du code, utilisez `mix test` pour exécuter tous les tests, `mix test --cover` pour les tests avec rapport de couverture, `mix test.watch` pour exécuter les tests automatiquement à chaque modification (nécessite mix_test_watch), `mix format` pour formater automatiquement votre code selon les standards Elixir, `mix credo --strict` pour une analyse approfondie de la qualité du code, et `mix dialyzer` pour l'analyse statique avec Dialyzer.

La gestion des dépendances se fait avec `mix deps.get` pour télécharger les dépendances, `mix deps.update --all` pour mettre à jour toutes les dépendances, `mix hex.outdated` pour voir les dépendances obsolètes, et `mix hex.audit` pour vérifier les vulnérabilités de sécurité.

## 🔒 Sécurité

### Génération de la clé secrète

La sécurité de votre application Phoenix dépend en grande partie de la clé secrète utilisée pour signer les cookies et tokens. Ne jamais utiliser la clé par défaut en production est une règle absolue. Générez toujours une nouvelle clé avec :

```bash
mix phx.gen.secret
```

Cette commande génère une chaîne aléatoire cryptographiquement sécurisée d'au moins 64 caractères. Copiez cette clé et remplacez la valeur de `SECRET_KEY_BASE` dans votre fichier `.env`.

### Mots de passe PostgreSQL

Les mots de passe par défaut dans `.env.example` sont uniquement pour le développement local. En production ou sur un environnement partagé, utilisez toujours des mots de passe forts et uniques. Un bon mot de passe PostgreSQL devrait contenir au moins 20 caractères, mélanger majuscules, minuscules, chiffres et symboles, et être généré aléatoirement plutôt que basé sur des mots du dictionnaire.

### Variables d'environnement sensibles

Ne commitez jamais votre fichier `.env` contenant des secrets. Le fichier `.gitignore` fourni l'exclut automatiquement, mais restez vigilant. Pour les environnements de production, utilisez des gestionnaires de secrets comme AWS Secrets Manager, HashiCorp Vault, ou les secrets GitHub Actions.

## 🐛 Résolution des problèmes courants

### Le conteneur ne démarre pas

Si votre conteneur refuse de démarrer, vérifiez d'abord que Docker Desktop est bien lancé et fonctionnel. Assurez-vous que vous avez suffisamment d'espace disque disponible (au moins 10 GB recommandés). Tentez une reconstruction complète avec "Dev Containers: Rebuild Container" dans VSCode. Si le problème persiste, examinez les logs Docker avec `docker logs` pour identifier l'erreur spécifique.

### Erreurs de connexion à PostgreSQL

Les erreurs de connexion à PostgreSQL surviennent souvent lors du premier démarrage. Le service PostgreSQL peut prendre quelques secondes à démarrer complètement. Si vous voyez des erreurs de connexion, attendez 10-15 secondes puis réessayez. Vérifiez que `ENABLE_POSTGRES=true` dans votre `.env` et que les credentials correspondent entre votre configuration Ecto et les variables d'environnement.

### Performance lente sur Windows/Mac

Les problèmes de performance sur Windows et macOS sont généralement liés au système de fichiers. Assurez-vous d'utiliser WSL2 sur Windows pour de meilleures performances. Allouez plus de RAM à Docker Desktop (au moins 4 GB, idéalement 8 GB). Les volumes Docker nommés configurés dans ce template devraient déjà optimiser les performances, mais vous pouvez aussi exclure les dossiers `_build` et `deps` de l'antivirus Windows Defender.

### Hot-reload ne fonctionne pas

Si le rechargement automatique ne fonctionne pas, vérifiez que inotify-tools est bien installé (inclus dans le Dockerfile). Sur Linux, vous pourriez devoir augmenter la limite de watchers :

```bash
echo fs.inotify.max_user_watches=524288 | sudo tee -a /etc/sysctl.conf
sudo sysctl -p
```

## 🚀 Déploiement

### Préparation pour la production

Avant de déployer votre application, plusieurs étapes sont essentielles. Générez une nouvelle SECRET_KEY_BASE pour la production. Configurez les variables d'environnement de production dans votre service d'hébergement. Compilez vos assets avec `mix assets.deploy`. Assurez-vous que toutes les migrations sont prêtes avec `mix ecto.migrate`.

### Options de déploiement

Plusieurs options s'offrent à vous pour déployer votre application Phoenix. Fly.io offre un déploiement simple et rapide spécialement optimisé pour Phoenix. Heroku reste une option populaire avec son buildpack Elixir. Pour plus de contrôle, vous pouvez utiliser un VPS avec Docker ou Kubernetes. Les services cloud comme AWS, GCP ou Azure offrent des solutions scalables mais plus complexes.

### Configuration Docker de production

Ce template inclut un Dockerfile de développement, mais pour la production, vous devriez créer un Dockerfile multi-stage optimisé qui compile votre application en mode release, minimise la taille de l'image finale, et n'inclut que les dépendances runtime nécessaires.

## 📖 Ressources et documentation

Pour approfondir vos connaissances et résoudre des problèmes spécifiques, consultez ces ressources essentielles :

- [Documentation officielle Elixir](https://elixir-lang.org/docs.html) - La référence complète du langage
- [Guide Phoenix Framework](https://hexdocs.pm/phoenix/overview.html) - Tout sur Phoenix
- [Phoenix LiveView](https://hexdocs.pm/phoenix_live_view) - Applications interactives sans JavaScript
- [Ecto Documentation](https://hexdocs.pm/ecto) - Le ORM d'Elixir
- [VSCode Dev Containers](https://code.visualstudio.com/docs/devcontainers/containers) - Guide complet des DevContainers
- [Docker Documentation](https://docs.docker.com) - Référence Docker

## 🤝 Contribution

Les contributions sont les bienvenues pour améliorer ce template ! Si vous trouvez un bug, ouvrez une issue avec une description détaillée et les étapes pour reproduire. Pour proposer une amélioration, créez une pull request avec une description claire des changements et leur justification.

## 📝 Licence

Ce template est distribué sous licence MIT. Vous êtes libre de l'utiliser, le modifier et le distribuer dans vos projets commerciaux ou open source. Voir le fichier LICENSE pour plus de détails.

## 🙏 Remerciements

Ce template a été créé grâce aux contributions de la communauté Elixir/Phoenix et s'inspire des meilleures pratiques partagées par de nombreux développeurs. Merci à tous ceux qui contribuent à rendre l'écosystème Elixir plus accessible et plus productif.

---

**Bon développement avec Elixir et Phoenix ! 🚀🧪**