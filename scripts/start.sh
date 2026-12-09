#!/usr/bin/env bash
# Stopt oude instanties en start beide Flask-apps in de venv, op de achtergrond.
set -euo pipefail

APP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PY="$APP_DIR/venv/bin/python"
LOGS="$APP_DIR/logs"

echo "== [start] Oude instanties stoppen"
pkill -f "$PY flask_app" || true
sleep 1

echo "== [start] Apps starten"
# setsid + </dev/null: proces blijft draaien nadat de SSH-sessie sluit
# geen "cd && ... &": die subshell zou de SSH-sessie openhouden
cd "$APP_DIR/flask_app"
setsid nohup "$PY" flask_app.py > "$LOGS/flask_app.log" 2>&1 < /dev/null &
cd "$APP_DIR/flask_app_login"
setsid nohup "$PY" flask_app_login.py > "$LOGS/flask_app_login.log" 2>&1 < /dev/null &

echo "== [start] Wachten tot beide apps antwoorden"
for i in $(seq 1 20); do
    a=$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:5050/ || true)
    b=$(curl -sk -o /dev/null -w '%{http_code}' https://127.0.0.1:5555/ || true)
    if [ "$a" = 200 ] && [ "$b" = 200 ]; then
        echo "flask_app       http://<server>:5050   -> $a"
        echo "flask_app_login https://<server>:5555  -> $b"
        echo "== [start] OK"
        exit 0
    fi
    sleep 1
done

echo "== [start] FOUT: apps antwoorden niet (flask_app=$a, flask_app_login=$b)" >&2
tail -n 20 "$LOGS"/*.log >&2
exit 1
