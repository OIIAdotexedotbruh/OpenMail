#!/usr/bin/env bash
# ==========================================================================
#  OpenMail – Erzeugt ein selbstsigniertes TLS-Zertifikat für Postfix & Dovecot
#  Wirkung: ./certs/mail.crt + ./certs/mail.key
# ==========================================================================
set -e

cd "$(dirname "$0")/.."

HOSTNAME_VAL="${MAIL_HOSTNAME:-mail.example.de}"
DOMAIN_VAL="${MAIL_DOMAIN:-example.de}"

mkdir -p certs

echo "Erzeuge TLS-Zertifikat für ${HOSTNAME_VAL} ..."
openssl req -x509 -newkey rsa:2048 -sha256 \
  -keyout certs/mail.key \
  -out certs/mail.crt \
  -days 3650 \
  -nodes \
  -subj "/C=DE" \
  -addext "subjectAltName = DNS:${HOSTNAME_VAL}, DNS:${DOMAIN_VAL}, DNS:localhost"

chmod 600 certs/mail.key
echo "Fertig: certs/mail.crt, certs/mail.key"
