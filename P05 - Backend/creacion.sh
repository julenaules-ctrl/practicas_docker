#!/usr/bin/env bash
set -euo pipefail

# Crea la estructura inicial del proyecto backend-docker.
# Uso: bash crear-estructura.sh [directorio_destino]

PROJECT_DIR="${backend}"

mkdir -p \
  "$PROJECT_DIR/api/bin" \
  "$PROJECT_DIR/api/lib/config" \
  "$PROJECT_DIR/api/lib/database/postgres" \
  "$PROJECT_DIR/api/lib/database/mongodb" \
  "$PROJECT_DIR/api/lib/middleware" \
  "$PROJECT_DIR/api/lib/models" \
  "$PROJECT_DIR/api/lib/repositories" \
  "$PROJECT_DIR/api/lib/routes" \
  "$PROJECT_DIR/api/lib/services" \
  "$PROJECT_DIR/api/test" \
  "$PROJECT_DIR/postgres/init/common" \
  "$PROJECT_DIR/postgres/init/dev" \
  "$PROJECT_DIR/mongodb/init/common" \
  "$PROJECT_DIR/mongodb/init/dev" \
  "$PROJECT_DIR/config"

# Archivos iniciales: se crean vacíos para completarlos en cada fase.
touch \
  "$PROJECT_DIR/api/pubspec.yaml" \
  "$PROJECT_DIR/api/bin/dev.dart" \
  "$PROJECT_DIR/api/bin/prod.dart" \
  "$PROJECT_DIR/api/Dockerfile" \
  "$PROJECT_DIR/api/.dockerignore" \
  "$PROJECT_DIR/postgres/Dockerfile" \
  "$PROJECT_DIR/postgres/init/common/01-roles.sql" \
  "$PROJECT_DIR/postgres/init/common/02-schema.sql" \
  "$PROJECT_DIR/postgres/init/dev/90-seed.sql" \
  "$PROJECT_DIR/mongodb/init/common/01-init.js" \
  "$PROJECT_DIR/mongodb/init/dev/90-seed.js" \
  "$PROJECT_DIR/config/.env.dev.example" \
  "$PROJECT_DIR/config/.env.prod.example" \
  "$PROJECT_DIR/compose.dev.yml" \
  "$PROJECT_DIR/compose.prod.yml" \
  "$PROJECT_DIR/README.md"

cat > "$PROJECT_DIR/.gitignore" <<'GITIGNORE'
# Variables privadas
config/.env.dev
config/.env.prod

# Dart
.dart_tool/
.packages
build/
coverage/

# Temporales y sistema operativo
*.log
*.tmp
.DS_Store
Thumbs.db
GITIGNORE

cat > "$PROJECT_DIR/api/.dockerignore" <<'DOCKERIGNORE'
.dart_tool/
build/
coverage/
.git/
.env
.env.*
*.log
*.tmp
DOCKERIGNORE

cat > "$PROJECT_DIR/compose.dev.yml" <<'COMPOSEDEV'
name: backend-dev

services: {}
COMPOSEDEV

cat > "$PROJECT_DIR/compose.prod.yml" <<'COMPOSEPROD'
name: backend-prod

services: {}
COMPOSEPROD

printf '\nEstructura creada correctamente en: %s\n' "$PROJECT_DIR"
printf 'Siguiente paso: completar la API Dart y los Dockerfile en las fases correspondientes.\n'
