#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Scaffold a new project using the venture studio starters.

Usage:
  bash venture-studio-guidelines/scripts/scaffold.sh <project-dir> [options]

Options:
  --frontend            Scaffold only the frontend (Next.js)
  --backend             Scaffold only the backend (NestJS + Prisma)
  --install             Run package installs in created apps (default)
  --no-install          Skip installing dependencies
  --git                 Initialize a git repo in <project-dir>
  --pkg-manager <pm>    Force package manager: npm | pnpm | yarn | bun
  -h, --help            Show this help

Examples:
  bash venture-studio-guidelines/scripts/scaffold.sh my-app
  bash venture-studio-guidelines/scripts/scaffold.sh my-api --backend --no-install
USAGE
}

PROJECT_DIR=""
DO_FRONTEND=1
DO_BACKEND=1
DO_INSTALL=1
DO_GIT=0
PM=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --frontend)
      DO_FRONTEND=1; DO_BACKEND=0; shift ;;
    --backend)
      DO_BACKEND=1; DO_FRONTEND=0; shift ;;
    --install)
      DO_INSTALL=1; shift ;;
    --no-install)
      DO_INSTALL=0; shift ;;
    --git)
      DO_GIT=1; shift ;;
    --pkg-manager)
      PM="${2:-}"; shift 2 ;;
    -h|--help)
      usage; exit 0 ;;
    *)
      if [[ -z "$PROJECT_DIR" ]]; then PROJECT_DIR="$1"; shift; else echo "Unexpected arg: $1"; exit 1; fi ;;
  esac
done

if [[ -z "$PROJECT_DIR" ]]; then
  usage; exit 1
fi

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_FRONTEND="$ROOT_DIR/EXAMPLES/frontend-starter"
SRC_BACKEND="$ROOT_DIR/EXAMPLES/backend-starter"

mkdir -p "$PROJECT_DIR"
PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"
PROJECT_NAME="$(basename "$PROJECT_DIR")"

echo "Scaffolding into: $PROJECT_DIR"

copy_dir() {
  local src="$1"; local dst="$2"
  if command -v rsync >/dev/null 2>&1; then
    rsync -a --exclude node_modules --exclude .next --exclude dist "$src/" "$dst/"
  else
    mkdir -p "$dst"
    cp -R "$src"/. "$dst"/
    rm -rf "$dst/node_modules" "$dst/.next" "$dst/dist" 2>/dev/null || true
  fi
}

update_pkg_name() {
  local pkg_path="$1"; local new_name="$2"
  if [[ -f "$pkg_path" ]]; then
    # Portable sed replacement for "name" field
    if sed --version >/dev/null 2>&1; then
      sed -i -E "s/(\"name\"\s*:\s*)\"[^\"]+\"/\1\"${new_name}\"/" "$pkg_path"
    else
      # macOS/BSD sed
      sed -i '' -E "s/(\"name\"\s*:\s*)\"[^\"]+\"/\1\"${new_name}\"/" "$pkg_path"
    fi
  fi
}

detect_pm() {
  if [[ -n "$PM" ]]; then echo "$PM"; return; fi
  if command -v pnpm >/dev/null 2>&1; then echo pnpm; return; fi
  if command -v bun  >/dev/null 2>&1; then echo bun; return; fi
  if command -v yarn >/dev/null 2>&1; then echo yarn; return; fi
  echo npm
}

install_deps() {
  local dir="$1"; local pm="$2"
  ( cd "$dir" &&
    case "$pm" in
      pnpm) pnpm install ;;
      bun) bun install ;;
      yarn) yarn install ;;
      *) npm install ;;
    esac
  )
}

write_compose() {
  cat > "$PROJECT_DIR/docker-compose.yml" <<'YAML'
version: "3.9"
services:
  db:
    image: postgres:16-alpine
    environment:
      POSTGRES_USER: app
      POSTGRES_PASSWORD: app
      POSTGRES_DB: app
    ports:
      - "5432:5432"
    volumes:
      - db_data:/var/lib/postgresql/data

  backend:
    build: ./backend
    environment:
      DATABASE_URL: postgresql://app:app@db:5432/app?schema=public
      PORT: 4000
    depends_on:
      - db
    ports:
      - "4000:4000"
    command: sh -c "npx prisma migrate deploy && node dist/main.js"

  frontend:
    build: ./frontend
    environment:
      NEXT_TELEMETRY_DISABLED: "1"
    depends_on:
      - backend
    ports:
      - "3000:3000"

volumes:
  db_data:
YAML
}

if [[ "$DO_FRONTEND" -eq 1 ]]; then
  echo "• Copying frontend starter"
  copy_dir "$SRC_FRONTEND" "$PROJECT_DIR/frontend"
  update_pkg_name "$PROJECT_DIR/frontend/package.json" "$PROJECT_NAME-frontend"
fi

if [[ "$DO_BACKEND" -eq 1 ]]; then
  echo "• Copying backend starter"
  copy_dir "$SRC_BACKEND" "$PROJECT_DIR/backend"
  update_pkg_name "$PROJECT_DIR/backend/package.json" "$PROJECT_NAME-backend"
fi

if [[ "$DO_FRONTEND" -eq 1 && "$DO_BACKEND" -eq 1 ]]; then
  echo "• Writing docker-compose.yml"
  write_compose
fi

if [[ "$DO_GIT" -eq 1 ]]; then
  echo "• Initializing git repo"
  ( cd "$PROJECT_DIR" && git init >/dev/null 2>&1 || true )
fi

if [[ "$DO_INSTALL" -eq 1 ]]; then
  PM_USE="$(detect_pm)"
  echo "• Installing dependencies with: $PM_USE"
  [[ "$DO_FRONTEND" -eq 1 ]] && install_deps "$PROJECT_DIR/frontend" "$PM_USE"
  [[ "$DO_BACKEND" -eq 1 ]] && install_deps "$PROJECT_DIR/backend" "$PM_USE"
  # Generate Prisma client if backend exists and prisma is available
  if [[ "$DO_BACKEND" -eq 1 ]]; then
    ( cd "$PROJECT_DIR/backend" && npx --yes prisma generate >/dev/null 2>&1 || true )
  fi
fi

echo "\nDone. Next steps:"
echo "  cd $PROJECT_DIR"
if [[ "$DO_BACKEND" -eq 1 ]]; then
  echo "  - Backend: cd backend && npm run build && npm start"
fi
if [[ "$DO_FRONTEND" -eq 1 ]]; then
  echo "  - Frontend: cd frontend && npm run dev"
fi

