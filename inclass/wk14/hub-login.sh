#!/usr/bin/env bash
# Week 14, in class: the copying half of "add the hub login" (README.md, step 1).
#
#   cd <your team repo>                                  # the folder with api/ and web/
#   bash ../itws2110-course/inclass/wk14/hub-login.sh    # the path to your copy of the course repo
#
# It only ADDS things, and it is safe to run twice:
#   1. packages/hub-auth-laravel and packages/rpi-ui     copied from the pantry example
#   2. api/composer.json, api/composer.lock              require rpi-platform/hub-auth from ../packages
#   3. api/database/migrations/..._add_hub_columns...    hub_id on users, password nullable
#   4. api/.env.example                                  PRD=false and the four HUB_ settings
#   5. web/package.json, web/package-lock.json           @rpi-platform/ui from ../packages
#
# Steps 2 and 5 run Composer and npm in Docker, so you need Docker running and nothing else.
# It changes none of your own code: the rest of README.md is yours to type.
#
# Mac: Terminal. Windows: Git Bash or WSL (not PowerShell), as for check-deploy.sh.
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
PANTRY="$HERE/../../project/pantry-example-final"
MIGRATION=2026_11_01_000000_add_hub_columns_to_users_table.php

say()  { printf '\n== %s\n' "$1"; }
stop() { printf '\nSTOPPED: %s\n' "$1" >&2; exit 1; }

[ -f api/composer.json ] && [ -f web/package.json ] ||
  stop "run this from the root of your team repo: the folder that holds api/ and web/."
[ -d "$PANTRY/packages/hub-auth-laravel" ] ||
  stop "cannot find the pantry example next to this script. Run 'git pull' in your copy of the course repo."
docker info >/dev/null 2>&1 || stop "Docker is not running. Start Docker Desktop and run this again."

# Windows, Git Bash: Docker wants C:/Users/... (`pwd -W` prints that; elsewhere it fails and
# plain pwd is used), and Git Bash must not rewrite /repo/api inside the docker commands.
ROOT=$(pwd -W 2>/dev/null || pwd)
export MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*'

# Linux and WSL: run as you, not as root, so the files Composer and npm write stay yours.
AS=()
case "$(uname -s)" in
  Linux*) AS=(--user "$(id -u):$(id -g)" -e HOME=/tmp -e COMPOSER_HOME=/tmp/composer) ;;
esac
[ -n "${HUB_LOGIN_AS_USER:-}" ] && AS=(--user "$(id -u):$(id -g)" -e HOME=/tmp -e COMPOSER_HOME=/tmp/composer)

docker run --rm -v "$ROOT":/repo composer:2 test -f /repo/api/composer.json ||
  stop "Docker cannot see this folder ($ROOT). In Docker Desktop: Settings, Resources, File sharing. Or do step 1 by hand: see Troubleshooting in README.md."

say "1 of 5  packages/"
mkdir -p packages
for p in hub-auth-laravel rpi-ui; do
  rm -rf "packages/$p"
  cp -R "$PANTRY/packages/$p" "packages/$p"
  echo "   packages/$p"
done

say "2 of 5  api/composer.json: require rpi-platform/hub-auth (Composer, in Docker; about a minute)"
docker run --rm ${AS[@]+"${AS[@]}"} -v "$ROOT":/repo -w /repo/api composer:2 sh -c '
  composer config repositories.hub-auth "{\"type\": \"path\", \"url\": \"../packages/hub-auth-laravel\", \"options\": {\"symlink\": false}}" &&
  composer require "rpi-platform/hub-auth:*" --no-install --no-scripts --no-interaction --ignore-platform-reqs'

say "3 of 5  the migration"
if ls api/database/migrations/*add_hub_columns_to_users_table.php >/dev/null 2>&1; then
  echo "   already there"
else
  cp "$PANTRY/api/database/migrations/$MIGRATION" api/database/migrations/
  echo "   api/database/migrations/$MIGRATION"
fi

say "4 of 5  api/.env.example"
if grep -q '^HUB_URL=' api/.env.example 2>/dev/null; then
  echo "   already there"
else
  cat >> api/.env.example <<'EOF'

# Is this the copy on the course platform? true = log in through the hub with an RPI
# account; false = this app's own login (config/app.php). Only the platform sets true.
PRD=false

# The platform hub (packages/hub-auth-laravel). Used only when PRD=true. The instructor
# issues the client id and secret when the hub approves the project.
HUB_URL=https://ta.biggermatrix.com
HUB_INTERNAL_URL=https://ta.biggermatrix.com
HUB_CLIENT_ID=
HUB_CLIENT_SECRET=
EOF
  echo "   added PRD and the four HUB_ settings"
fi

say "5 of 5  web/package.json: @rpi-platform/ui (npm, in Docker; about a minute)"
docker run --rm ${AS[@]+"${AS[@]}"} -v "$ROOT":/repo -w /repo/web node:22-bookworm-slim \
  npm install ../packages/rpi-ui --package-lock-only --no-audit --no-fund

say "Done. What changed:"
git status --short 2>/dev/null || true
printf '\nNext: step 2 of README.md (three small changes in api/).\n'
