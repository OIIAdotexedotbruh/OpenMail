#!/usr/bin/env bash
# ==========================================================================
#  OpenMail – Verwaltung der Mail-Accounts
#  Die Accounts sind Linux-System-User; ihre Maildirs liegen in
#  ~/Maildir und werden von Postfix (delivery) und Dovecot (Zugriff)
#  gemeinsam genutzt.
#
#  Aufruf:
#    ./scripts/mail-user.sh list
#    ./scripts/mail-user.sh add <name>            # Account erstellen
#    ./scripts/mail-user.sh pass <name>           # Passwort setzen
#    ./scripts/mail-user.sh del <name>            # Account + Maildir entfernen
# ==========================================================================
set -euo pipefail

ACTION="${1:-}"
NAME="${2:-}"

usage() {
  sed -n '2,13p' "$0"
  exit 1
}

[ -n "$ACTION" ] || usage

case "$ACTION" in
  list)
    echo "Angelegte Mail-Accounts:"
    while IFS=: read -r user x uid gid gecos home shell; do
      if [ -d "${home}/Maildir" ] || [ -d "/home/${user}/Maildir" ]; then
        echo "  $user"
      fi
    done < /etc/passwd
    ;;

  add)
    [ -n "$NAME" ] || { echo "Fehler: ./scripts/mail-user.sh add <name>"; exit 1; }
    if id "$NAME" >/dev/null 2>&1; then
      echo "Fehler: Nutzer '$NAME' existiert bereits."
      exit 1
    fi
    useradd -m -s /usr/sbin/nologin "$NAME"
    mkdir -p "/home/$NAME/Maildir"
    chown -R "$NAME:$NAME" "/home/$NAME"
    echo "Account '$NAME' erstellt. Passwort setzen mit: ./scripts/mail-user.sh pass $NAME"
    ;;

  pass)
    [ -n "$NAME" ] || { echo "Fehler: ./scripts/mail-user.sh pass <name>"; exit 1; }
    id "$NAME" >/dev/null 2>&1 || { echo "Fehler: Nutzer '$NAME' nicht gefunden."; exit 1; }
    passwd "$NAME"
    echo "Passwort für '$NAME' gesetzt."
    ;;

  del)
    [ -n "$NAME" ] || { echo "Fehler: ./scripts/mail-user.sh del <name>"; exit 1; }
    id "$NAME" >/dev/null 2>&1 || { echo "Fehler: Nutzer '$NAME' nicht gefunden."; exit 1; }
    read -r -p "'$NAME' und alle Mails wirklich entfernen? [y/N] " ans
    [ "$ans" = "y" ] || [ "$ans" = "Y" ] || exit 1
    userdel -r "$NAME"
    echo "Account '$NAME' entfernt."
    ;;

  *)
    usage
    ;;
esac
