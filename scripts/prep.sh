#!/usr/bin/env bash
# Bereidt de Linux-server voor: systeempakketten, folders, venv en dependencies.
# Mag meerdere keren uitgevoerd worden (idempotent).
set -euo pipefail

APP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
VENV="$APP_DIR/venv"
cd "$APP_DIR"

echo "== [prep] Systeempakketten controleren"
if ! python3 -c "import ensurepip" 2>/dev/null || ! command -v git >/dev/null || ! command -v curl >/dev/null; then
    sudo apt-get update -qq
    sudo apt-get install -y -qq python3-venv python3-pip git curl
fi

echo "== [prep] Folders aanmaken"
mkdir -p "$APP_DIR/logs"

echo "== [prep] Python venv: $VENV"
[ -x "$VENV/bin/python" ] || python3 -m venv "$VENV"

echo "== [prep] Dependencies installeren uit requirements.txt"
"$VENV/bin/pip" install -q --upgrade pip
"$VENV/bin/pip" install -q -r flask_app/requirements.txt -r flask_app_login/requirements.txt

echo "== [prep] Controle"
"$VENV/bin/python" -c "from importlib.metadata import version as v; print('flask', v('flask'), '| requests', v('requests'), '| cryptography', v('cryptography'))"
echo "== [prep] OK"
