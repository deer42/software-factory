#!/usr/bin/env bash
# Meldet die Factory mit deinem ChatGPT-Abo bei Codex an (nur nötig für "agent": "codex" ohne OPENAI_API_KEY).
# Auf dem Server als root ausführen:  ./scripts/codex-login.sh
# Der Login läuft im Job-Image (Codex muss nicht auf dem Server installiert sein) und landet in
# /etc/software-factory/codex/auth.json. Die Jobs bekommen eine Kopie und schreiben erneuerte Logins zurück.
# Vorher in den ChatGPT-Einstellungen (Sicherheit) die Geräte-Code-Anmeldung für Codex erlauben.
set -euo pipefail
CODEX_DIR="${CODEX_DIR:-/etc/software-factory/codex}"
IMAGE="${IMAGE:-software-factory-job:latest}"
[ "$(id -u)" -eq 0 ] || { echo "Bitte als root ausführen (sudo $0)"; exit 1; }
docker image inspect "$IMAGE" >/dev/null 2>&1 || { echo "Job-Image $IMAGE fehlt, zuerst ./setup.sh ausführen"; exit 1; }

CUID=$(docker run --rm --entrypoint id "$IMAGE" -u)
install -d -m 700 "$CODEX_DIR"
chown "$CUID:$CUID" "$CODEX_DIR"
docker run -it --rm -v "$CODEX_DIR:/codex-auth" -e CODEX_HOME=/codex-auth --entrypoint codex "$IMAGE" login --device-auth
chmod 600 "$CODEX_DIR/auth.json"
docker run --rm -v "$CODEX_DIR:/codex-auth" -e CODEX_HOME=/codex-auth --entrypoint codex "$IMAGE" login status
echo "Fertig. In /etc/software-factory/config.json \"agent\": \"codex\" setzen, dann: systemctl restart software-factory"
