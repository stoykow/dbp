---
lang: de-DE
title: "PHP-Fundbüro mit JSON-API"
module: "Datenbanken und Programmieren"
toc: false
---

# PHP-Fundbüro mit JSON-API

Du speicherst einen fiktiven Gegenstand über ein Formular, liest ihn als JSON und baust eine Suche im Browser. Das Fundbüro verwendet eine eigene MariaDB-Datenbank im Stack.

## Vorhandenes Fundbüro weiterverwenden

Wenn das PHP-Fundbüro aus DB2 bereits unter Port `8105` läuft, kopiere [funde-api.php](html/funde-api.php) in den vorhandenen Ordner `/srv/docker/PHP-Fundbuero/html`. Damit kannst du direkt zum Funktionstest springen.

## Fundbüro einrichten

1. Richte auf der Debian-VM bei Bedarf die [SMB-Freigabe](https://github.com/stoykow/db2/blob/main/00-anleitung-debian-docker-portainer.md#smb-freigabe-einrichten) ein.
2. Lege mit [stack.yaml](stack.yaml) in Portainer einen Stack namens `php-fundbuero` an. Hinterlege unter **Environment variables** ein eigenes Passwort in `FUNDBUERO_DB_PASSWORT`. [Variablenvorlage](.env.example)
3. Starte den Stack. Kopiere die Ordner [html](html) und [config](config) nach `\\docker.local\docker\PHP-Fundbuero`. Auf Debian liegen sie unter `/srv/docker/PHP-Fundbuero/html` und `/srv/docker/PHP-Fundbuero/config`.
4. Öffne `http://docker.local:8105/`. Für die Datenbankansicht erreichst du phpMyAdmin unter `http://docker.local:8106/`. Verwende dort `fundbuero_app` und dein Übungspasswort.

## Funktionstest

1. Öffne `http://docker.local:8105/basis03.php`. Erfasse als fiktiven Fund den Gegenstand „Adapter“ mit Fundort „Werkstatt“.
2. Öffne `http://docker.local:8105/funde-api.php?fundort=Werkstatt`. Der JSON-Abruf enthält den Eintrag. Bei einem unbekannten Fundort ist die Liste leer.
3. Arbeite im eigenen Stack oder in einer zugewiesenen Kurskopie weiter. [Aufgabe zur PHP-API und Browsersuche](02-nachmittagsaufgabe-php-und-http-api.md)

## Quellen und Hilfsmittel

- [Öffentliche Basisversion des PHP-Fundbüros aus DB2](https://github.com/stoykow/db2/tree/main/PHP-Fundbuero)
- KI-gestützte Erstellung des ergänzenden Endpunkts und der DBP-Übung.
