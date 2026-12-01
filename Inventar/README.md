---
lang: de-DE
title: "Das DBP-Inventar in MariaDB starten"
module: "Datenbanken und Programmieren"
toc: false
---

# Das DBP-Inventar in MariaDB starten

## Stack einrichten und Startdaten importieren

1. Öffne Portainer auf der [Docker-VM](../00-anleitung-debian-docker-portainer.md).
2. Wähle **Stacks → Add stack → Web editor** und vergib den Namen `dbp`. Kopiere [stack.yaml](stack.yaml) in den Webeditor.
3. Lege unter **Environment variables** die Variable `DBP_DB_PASSWORT` mit einem eigenen Übungspasswort an. Bei einem abweichenden HTTP-Port setze `DBP_HTTP_PORT`. Eine [Vorlage für die Variablennamen](.env.example) liegt im Verzeichnis.
4. Starte den Stack. Öffne `http://docker.local:8112/` oder die Adresse mit deinem zugewiesenen Port. Melde dich mit `dbp_kurs` und deinem Passwort an.
5. Wähle links `dbp`. Importiere über den Reiter **Importieren** die Datei [01-inventar.sql](sql/01-inventar.sql) im SQL-Format.

```sql
SELECT DATABASE() AS datenbank;
SELECT COUNT(*) AS standorte FROM standort;
SELECT COUNT(*) AS geraete FROM geraet;
SELECT COUNT(*) AS umzuege FROM umzug;
```

Im frischen Labor sind es `dbp`, vier Standorte, fünf Geräte und null Umzüge. Ein späterer Import der Startdatei erhält vorhandene Zeilen und ergänzt fehlende Startzeilen. Einen unabhängigen Ausgangsstand erhältst du mit einem zusätzlichen Stack und einem neuen Volume.

## Weitere Dateien

- An Tag 04 verwendest du die [fiktive Inventarliste](Dateien/03-inventar-extern.csv) und bei Bedarf die [synthetische Pegel-Übungsantwort](Dateien/03-pegel-uebungsantwort.json). [Import und Export](tag04/02-nachmittagsaufgabe-open-data-import-export.md)
- An Tag 05 importierst du [04-datenbankobjekte.sql](sql/04-datenbankobjekte.sql) in deine DBP-Datenbank. [Trigger und Prozeduren](tag05/02-nachmittagsaufgabe-trigger-und-prozeduren.md)

MariaDB arbeitet im internen Stack-Netz. Nur phpMyAdmin hat einen HTTP-Port auf der VM. Das Volume hält den Datenstand über Containerneustarts hinweg. Die Passwortvariable gilt bei der Einrichtung des Kontos in einem frischen Volume.

## Wiederherstellungstest

1. Erstelle für den Test mit derselben [Stack-Datei](stack.yaml) einen separaten Stack `dbp-restore`. Setze `DBP_HTTP_PORT=8113` oder einen anderen freien Port und hinterlege ein eigenes DBP-Passwort. Der Zielstack beginnt mit einer leeren Datenbank `dbp` und einem eigenen Volume.
2. Exportiere den Quellstand als SQL mit Daten, Views, Routinen und Triggern. Speichere die Sicherung außerhalb der VM und des Repositorys.
3. Prüfe vor dem Import die Zieladresse. Lies nach der Wiederherstellung die gespeicherten Tabellen aus und teste die Datenbankobjekte wie im [Praxisblatt zu Backup und Restore](tag07/02-nachmittagsaufgabe-datenbankbetrieb-und-restore.md).

## Quellen und Hilfsmittel

- [MariaDB-Container und Umgebungsvariablen](https://mariadb.com/docs/server/server-management/automated-mariadb-deployment-and-administration/docker-and-mariadb/mariadb-server-docker-official-image-environment-variables)
- KI-gestützte Erstellung der Anleitung und DBP-Startdateien.
