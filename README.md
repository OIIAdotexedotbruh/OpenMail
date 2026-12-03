# OpenMail – Eigener E-Mail-Server à la GMX

OpenMail hostet deine eigenen E-Mail-Adressen – wie bei GMX, aber selbst verwaltet:
Webmail, IMAP/POP3/SMTP, Plus-Adressierung, eigene Domain und vollständige
Mailbox-Steuerung. Die Stack besteht aus drei Containern:

| Service | Aufgabe | Ports |
|---|---|---|
| **Postfix** | SMTP-Server (empfangen & versenden) | 25, 465, 587 |
| **Dovecot** | IMAP/POP3 + Authentifizierung | 143, 993, 110, 995 |
| **Roundcube** | Webmail-Oberfläche (GMX-Look) | 8080 |

## Voraussetzungen

- Linux-Server oder Desktop mit **Docker** und **Docker Compose**
- Eine **Domain** (z. B. `example.de`) mit gängigem DNS-Panel
- **Port 25 (SMTP)** im Internet erreichbar – viele deutsche Provider
  (insbesondere Glasfaser-Anschlüsse) **sperren den ausgehenden Port 25**.
  Bestimme vorher, ob Port 25 frei ist, sonst können keine externen Mails
  empfangen/verschickt werden.

## Schnellstart

```bash
# 1. Umgebungsvariablen anpassen
cp .env.example .env
#   MAIL_HOSTNAME=mail.example.de
#   MAIL_DOMAIN=example.de
#   entsprechend deiner Domain anpassen

# 2. Stack starten (erzeugt Zertifikat + startet alle Dienste)
./scripts/start.sh
```

Danach läuft die Webmail unter `http://<Server-IP>:8080`.

## Mail-Accounts verwalten

Mail-Accounts sind System-Users, deren Maildirs in `~/Maildir` liegen.

```bash
./scripts/mail-user.sh add max          # Account „max“ erstellen
./scripts/mail-user.sh pass max        # Passwort setzen
./scripts/mail-user.sh list            # alle Accounts auflisten
./scripts/mail-user.sh del max         # Account + Mails entfernen
```

Damit lautet die E-Mail-Adresse **`max@example.de`**. Plus-Adressierung
funktioniert: `max+newsletter@example.de` geht in das Maildir von `max`.

## Domain aufsetzen – DNS-Einträge

Im DNS-Panel deiner Domain die folgenden Einträge anlegen:

```
# MX-Eintrag: Mails an deinem Server
@    MX    10    mail.example.de

# SPF: erlaubt nur deinen Server als Versender
@    TXT   "v=spf1 mx a:mail.example.de ~all"

# DMARC: Empfänger-Schutz
_dmarc  TXT  "v=DMARC1; p=quarantine; rua=mailto:postmaster@example.de"

# Hostname auf Server-IP zeigen (falls noch nicht vorhanden)
mail  A    <Server-IP>
```

> **Hinweis:** Das in `./certs` erzeugte Zertifikat ist **selbstsigniert** –
> das funktioniert für SMTP/IMAP/POP3 (Clients fragen dann nur nach
> Bestätigung), aber für die Webmail empfiehlt sich später ein echtes
> Let's-Encrypt-Zertifikat über einen Reverse-Proxy (nginx/Traefik).

## Mail-Clients einrichten

Mit einem Account `max`:

| Einstellung | Wert |
|---|---|
| SMTP-Server | `mail.example.de` (oder Server-IP), Port **587**, TLS/STARTTLS |
| IMAP-Server | `mail.example.de`, Port **993**, SSL |
| POP3-Server | `mail.example.de`, Port **995**, SSL |
| Benutzername | `max` |
| Kennwort | das über `mail-user.sh pass` gesetzte |

## Webmail (Roundcube)

- Öffne `http://<Server-IP>:8080` im Browser.
- Logge dich mit **Benutzername** (nur `max`, ohne Domain) und Kennwort ein.
- In „Einstellungen → Sieve“ kannst du Filter wie bei GMX einrichten.
- Um die Webmail im Browser mit HTTPS zu nutzen, einen Reverse-Proxy
  (nginx/Caddy) mit Let's-Encrypt vor die Port-8080-Ports setzen.

## Abgesicherte JSON-Konfiguration & Anpassungen

- Postfix-Hauptkonfiguration: `postfix/main.cf`
  (Domain, SASL, TLS, Relay-Schutz)
- Dovecot: `dovecot/10-mail.conf`, `10-auth.conf`, `10-master.conf`, `10-ssl.conf`
- Roundcube: `roundcube/config.inc.php`

## Sicherheitshinweise

1. **TLS** – SMTP/IMAP/POP3 laufen mit TLS; das selbstsignierte Zertifikat
   kann im Client als unbekannt akzeptiert werden. Für öffentlichen Einsatz
   ein echtes Zertifikat einrichten.
2. **Port 25** – prüfe die Ausgangssperre beim Provider.
3. **SASL-Socket** – der Dovecot-Auth-Socket ist auf das lokale Docker-Netz
   beschränkt; der Socket-Berechtigungsmodus `0660` ließ sich in der
   Homelab-Konfiguration aus Gründen der Container-User-Berechtigungen
   auf `0666` einstellen – bei Production-Einsatz auf `0660` mit
   passenden Container-UIDs umstellen.
4. **Firewall** – offene nur die benötigten Ports (25, 465, 587, 993, 995,
   8080) in die Richtung des Servers.
5. **Backup** – stelle Backups der Docker-Volumes (`postfix-data`,
   `dovecot-data`, `roundcube-data`) und der `~/Maildir`-Verzeichnisse
   her.

## Fehlersuche

- **Keine Mails ankommen**: MX-Eintrag prüfen, Port 25 inbound/outbound
  prüfen, `docker compose logs postfix` ansehen.
- **Login im Client nicht möglich**: Dovecot-Auth prüfen
  (`docker compose logs dovecot`), Passwort via `mail-user.sh pass` setzen.
- **Webmail blank/leer**: Roundcube-DB-Initialisierung nach erstem Start
  ein zweites Mal ausführen (`docker compose restart roundcube`).

## Struktur

```
.
├── docker-compose.yml        # Stack: postfix + dovecot + roundcube
├── .env.example              # Umgebungsvariablen (Domain/Hostname)
├── postfix/                  # Postfix-Konfiguration (main.cf, master.cf)
├── dovecot/                  # Dovecot-Konfiguration
├── roundcube/                # Webmail-Konfiguration
├── scripts/
│   ├── start.sh              # Einmal-Setup & Start
│   ├── gen-certs.sh          # TLS-Zertifikat erzeugen
│   └── mail-user.sh          # Accounts verwalten
└── certs/                    # Zertifikate (git-ignored, per Script erzeugt)
```
