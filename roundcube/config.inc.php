<?php
/* ==========================================================================
   OpenMail – Roundcube Webmail-Konfiguration
   Roundcube verbindet sich interne mit dovecot (IMAP) und postfix (SMTP).
   ========================================================================== */

$config = array();

/* Datenbank: SQLite-Datei im Roundcube-Data-Volume (Schema wird beim
   ersten Start automatisch initialisiert) */
$config['db_dsn'] = 'sqlite:///' . __DIR__ . '/../data/roundcube.db';

$config['default_host']   = 'dovecot';
$config['default_port']   = 993;

/* IMAP: gesichert über SSL (Port 993) */
$config['imap_host']   = 'ssl://dovecot';
$config['imap_port']   = 993;
$config['imap_ssl']    = true;

/* SMTP: Submission-Port 587 mit STARTTLS (tls://-Prefix aktiviert
   STARTTLS). Roundcube liegt im Docker-Netz, das Postfix als
   vertrauenswürdig (mynetworks) betrachtet -> kein Login nötig. */
$config['smtp_host']   = 'tls://postfix';
$config['smtp_port']   = 587;
$config['smtp_user']   = '';
$config['smtp_pass']   = '';

/* PHP-Konfiguration */
$config['temp_dir']    = '/tmp/roundcube';

/* Standard-Plugins (GMX-like: Filter/Sieve, Archiv) */
$config['plugins'] = array(
  'archive',
  'managesieve',
  'zipdownload',
);

/* Erweiterungen */
$config['enable_autocreate'] = false;   // Nutzer/Ordner werden nicht auto-erstellt

/* Interne Einstellungen (Keep default) */
$config['db_table']        = 'roundcube';
$config['skin']            = 'larry';
$config['use_same_username'] = false;

/* Kompression der Daten */
$config['compress_gzip']   = true;
