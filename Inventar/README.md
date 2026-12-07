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

MariaDB arbeitet im internen Stack-Netz. Nur phpMyAdmin hat einen HTTP-Port auf der VM. Das Volume hält den Datenstand über Containerneustarts hinweg. MariaDB legt das Übungskonto beim ersten Start mit einem leeren Volume an. Bei bestehenden Stacks gelten weiterhin die in MariaDB eingerichteten Konten und Passwörter.

## Übungen für Tag 01

- [Stack und SMB für das DBP-Labor prüfen](tag01/02-nachmittagsaufgabe-labor-und-joins.md)
- [SELECT und JOINs im Inventar üben](tag01/03-vormittagspraxis-labor-und-joins.md)

## Quellen und Hilfsmittel

- [MariaDB-Container und Umgebungsvariablen](https://mariadb.com/docs/server/server-management/automated-mariadb-deployment-and-administration/docker-and-mariadb/mariadb-server-docker-official-image-environment-variables)
- KI-gestützte Erstellung der Anleitung und DBP-Startdateien.
