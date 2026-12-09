#!/usr/bin/env bash
# Uitvoeren op de LABVM. Deployt de laatste versie uit GitHub naar de Linux-server:
# git clone/pull -> prep.sh -> start.sh
#
# Gebruik:   ./scripts/deploy.sh <user@server> [ssh-poort]
# Voorbeeld: ./scripts/deploy.sh cisco@192.168.0.50 2222
# De repo-URL komt van "git remote get-url origin" (bv. git@github.com:<user>/week7_flask_deploy.git).
# De server heeft daarvoor een eigen SSH-sleutel nodig, toegevoegd als Deploy key (read-only) op GitHub.
# Andere repo: REPO_URL=git@github.com:<user>/<repo>.git ./scripts/deploy.sh ...
set -euo pipefail

TARGET="${1:?Gebruik: $0 <user@server> [ssh-poort]}"
PORT="${2:-22}"
REPO_URL="${REPO_URL:-$(git -C "$(dirname "$0")/.." remote get-url origin)}"
REMOTE_DIR="week7_flask_deploy"   # map in de home-directory op de server

echo "== [deploy] $REPO_URL -> $TARGET:~/$REMOTE_DIR (ssh-poort $PORT)"

ssh -p "$PORT" "$TARGET" bash -s -- "$REPO_URL" "$REMOTE_DIR" <<'EOF'
set -euo pipefail
REPO_URL="$1"
DIR="$HOME/$2"
# origin via SSH: host key van github.com de eerste keer automatisch aanvaarden (geen interactieve vraag)
export GIT_SSH_COMMAND="ssh -o StrictHostKeyChecking=accept-new"
command -v git >/dev/null || { sudo apt-get update -qq && sudo apt-get install -y -qq git; }
if [ -d "$DIR/.git" ]; then
    echo "== [deploy] git pull (laatste versie)"
    git -C "$DIR" pull --ff-only
else
    echo "== [deploy] git clone"
    git clone "$REPO_URL" "$DIR"
fi
git -C "$DIR" log -1 --format='== [deploy] Versie: %h %s (%ci)'
bash "$DIR/scripts/prep.sh"
bash "$DIR/scripts/start.sh"
EOF

echo "== [deploy] Klaar"
