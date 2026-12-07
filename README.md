# Datenbanken und Programmieren

Praxisunterlagen für Fachinformatikerinnen und Fachinformatiker der Fachrichtung Systemintegration. Du arbeitest mit einem fiktiven Geräteinventar, einer kleinen PHP-Webanwendung und MongoDB.

## Labor vorbereiten

Die vollständige Anleitung für `dbp-docker` steht als [Markdown](00-anleitung-debian-docker-portainer.md), [PDF](00-anleitung-debian-docker-portainer.pdf) und [Word-Datei](00-anleitung-debian-docker-portainer.docx) bereit.

1. Lade das Repository über **Code → Download ZIP** herunter und entpacke es.
2. Nutze deine vorhandene Debian-Docker-VM mit Portainer. Falls du die VM neu einrichten musst, beginne mit der [Laboranleitung für die Docker-VM](00-anleitung-debian-docker-portainer.md).
3. Nutze die [zentralen DBP-Zugangsdaten](zugangsdaten.md) und starte das [Inventar in MariaDB](Inventar/README.md). Für PHP und MongoDB stehen eigene Stacks bereit.

Für die relationale SQL-Praxis kannst du auch [MariaDB und HeidiSQL in einer Windows-VM](windows-vm/00-anleitung-windows-vm-mariadb-heidisql.md) installieren. Das Handout enthält einen optionalen SMB-Transferordner für SQL- und CSV-Dateien.

| Übung | Inhalt | Zugang im Labor |
| --- | --- | --- |
| [Inventar](Inventar/README.md) | JOINs, Views, Transaktionen, CSV-Import, Trigger und Wiederherstellung | phpMyAdmin unter `http://dbp-docker.local:8112/` |
| [PHP-Fundbüro](PHP-Fundbuero/README.md) | Formulareingabe, Lese-API und Browsersuche | Webanwendung unter `http://dbp-docker.local:8105/` |
| [MongoDB](MongoDB/README.md) | Gerätezustände als Dokumente anlegen, abfragen und ändern | Container-Konsole in Portainer |

## Übungen nach Tagen

| Tag | Praxisunterlagen |
| --- | --- |
| 01 | [Geführter SQL-Einstieg](Inventar/tag01/03-vormittagspraxis-labor-und-joins.md) und [JOIN-Aufgabe](Inventar/tag01/02-nachmittagsaufgabe-labor-und-joins.md) |
| 02 | [Subselects und Views](Inventar/tag02/02-nachmittagsaufgabe-subselects-und-views.md) |
| 03 | [Geräteumzug mit Transaktionen](Inventar/tag03/02-nachmittagsaufgabe-transaktionen.md) |
| 04 | [Open Data, CSV-Import und Export](Inventar/tag04/02-nachmittagsaufgabe-open-data-import-export.md) |
| 05 | [Trigger und Stored Procedures](Inventar/tag05/02-nachmittagsaufgabe-trigger-und-prozeduren.md) |
| 06 | [PHP und HTTP-API](PHP-Fundbuero/02-nachmittagsaufgabe-php-und-http-api.md) |
| 07 | [Sicherung und Wiederherstellung](Inventar/tag07/02-nachmittagsaufgabe-datenbankbetrieb-und-restore.md) |
| 08 | [MongoDB-Dokumente](MongoDB/02-nachmittagsaufgabe-nosql-mongodb.md) |
| 09 | [Inventar an den Betrieb übergeben](Inventar/tag09/02-nachmittagsaufgabe-inventar-praxisfall.md) |

Die Übungen sind für das eigene oder bereitgestellte Unterrichtslabor gedacht. Bei einem zugewiesenen Port oder Hostnamen gilt die Adresse aus dem Kurs. Verwende für die Übungen fiktive Daten.

## Quellen und Hilfsmittel

- [Praxisbeispiele aus Datenbanken und SQL 2](https://github.com/stoykow/db2), darunter das PHP-Fundbüro.
- KI-gestützte Erstellung und Überarbeitung der DBP-Anleitungen und Übungen.
