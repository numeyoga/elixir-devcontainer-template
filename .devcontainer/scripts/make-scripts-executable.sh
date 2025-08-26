#!/bin/bash
# Script pour rendre les scripts exécutables
# À exécuter localement avant de commiter

chmod +x .devcontainer/scripts/post-create.sh
chmod +x .devcontainer/scripts/post-start.sh
chmod +x .devcontainer/scripts/make-executable.sh

echo "✅ Scripts rendus exécutables"