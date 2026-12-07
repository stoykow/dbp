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
3. Hinterlege unter **Environment variables** die zentralen [DBP-Laborzugänge](../zugangsdaten.md). `DBP_LAB_BENUTZER` hat den Standardwert `docker`. `DBP_LAB_PASSWORT` ist erforderlich. Bei einem abweichenden HTTP-Port setze `DBP_HTTP_PORT`. Die [Variablenvorlage für DBP](../.env.example) liegt im Repository-Stamm.
4. Starte den Stack. Öffne `http://dbp-docker.local:8112/` oder die Adresse mit deinem zugewiesenen Port. Melde dich mit dem eingerichteten Übungskonto an.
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

MariaDB arbeitet im internen Stack-Netz. Nur phpMyAdmin hat einen HTTP-Port auf der VM. Das Volume hält den Datenstand über Containerneustarts hinweg. MariaDB legt das Übungskonto beim ersten Start mit einem leeren Volume an. Bei bestehenden Stacks gelten weiterhin die in MariaDB eingerichteten Konten und Passwörter.

## Wiederherstellungstest

1. Erstelle für den Test mit derselben [Stack-Datei](stack.yaml) einen separaten Stack `dbp-restore`. Verwende `DBP_HTTP_PORT=8113` oder einen anderen freien Port. Setze das Zielpasswort mit `DBP_LAB_PASSWORT`. Der Zielstack beginnt mit einer leeren Datenbank `dbp` und einem eigenen Volume.
2. Exportiere den Quellstand als SQL mit Daten, Views, Routinen und Triggern. Speichere die Sicherung außerhalb der VM und des Repositorys.
3. Prüfe vor dem Import die Zieladresse und das in den Objektdefinitionen als `DEFINER` angegebene Konto. Es muss mit demselben Namen und Hostanteil im Ziel existieren. Bei einem älteren Quellstack mit einem abweichenden Kontonamen setzt du `DBP_LAB_BENUTZER` für den Zielstack passend. Lies nach der Wiederherstellung die gespeicherten Tabellen aus und teste die Datenbankobjekte wie im [Praxisblatt zu Backup und Restore](tag07/02-nachmittagsaufgabe-datenbankbetrieb-und-restore.md).

## Quellen und Hilfsmittel

- [MariaDB-Container und Umgebungsvariablen](https://mariadb.com/docs/server/server-management/automated-mariadb-deployment-and-administration/docker-and-mariadb/mariadb-server-docker-official-image-environment-variables)
- KI-gestützte Erstellung der Anleitung und DBP-Startdateien.
