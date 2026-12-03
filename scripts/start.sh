#!/usr/bin/env bash
# ==========================================================================
#  OpenMail – Einmal-Setup und Start
#
#  Folgendes wird ausgeführt:
#   1. .env anlegen (falls noch nicht vorhanden)
#   2. TLS-Zertifikat erzeugen
#   3. Docker-Stack starten
#   4. Roundcube-Datenbank initialisieren (erledigt sich beim ersten Start)
#
#  Voraussetzung: Docker + Docker Compose sind installiert.
# ==========================================================================
set -euo pipefail

cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
  echo "Erstelle .env aus .env.example ..."
  cp .env.example .env
  echo "Bitte .env mit deinen Daten anpassen, dann erneut ./scripts/start.sh ausführen."
  exit 0
fi

if [ ! -f certs/mail.crt ]; then
  echo "Erzeuge TLS-Zertifikat ..."
  ./scripts/gen-certs.sh
fi

mkdir -p dovecot-sockets

echo "Starte Docker-Stack ..."
docker compose up -d

echo
echo "OpenMail ist gestartet:"
echo "  Webmail:        http://$(hostname -I 2>/dev/null | awk '{print $1}' || echo localhost):8080"
echo "  SMTP:           localhost:587 (TLS) / 25"
echo "  IMAP:           localhost:993 (SSL) / 143"
echo "  POP3:           localhost:995 (SSL) / 110"
echo
echo "Accounts anlegen: ./scripts/mail-user.sh add <name>"
