# Datenbanken und Programmieren

Praxisunterlagen für Fachinformatikerinnen und Fachinformatiker der Fachrichtung Systemintegration. Zum Einstieg arbeitest du mit einem fiktiven Geräteinventar in MariaDB.

## Labor vorbereiten

Die vollständige Anleitung für `dbp-docker` steht als [Markdown](00-anleitung-debian-docker-portainer.md), [PDF](00-anleitung-debian-docker-portainer.pdf) und [Word-Datei](00-anleitung-debian-docker-portainer.docx) bereit.

1. Lade das Repository über **Code → Download ZIP** herunter und entpacke es.
2. Nutze deine vorhandene Debian-Docker-VM mit Portainer. Falls du die VM neu einrichten musst, beginne mit der [Laboranleitung für die Docker-VM](00-anleitung-debian-docker-portainer.md).
3. Nutze die [zentralen DBP-Zugangsdaten](zugangsdaten.md) und starte das [Inventar in MariaDB](Inventar/README.md).

Für die relationale SQL-Praxis kannst du auch [MariaDB und HeidiSQL in einer Windows-VM](windows-vm/00-anleitung-windows-vm-mariadb-heidisql.md) installieren. Das Handout enthält einen optionalen SMB-Transferordner für SQL- und CSV-Dateien.

## Tag 01 · Laboreinstieg und JOINs

- [Nachmittagsauftrag zum Stack- und SMB-Test](Inventar/tag01/02-nachmittagsaufgabe-labor-und-joins.md)
- [Geführter SQL-Einstieg mit SELECT und JOINs](Inventar/tag01/03-vormittagspraxis-labor-und-joins.md)

## Tag 02 · Buchkatalog und Inventur

- [Nachmittagsaufgabe zum FISI-Buchkatalog](Inventar/tag02/04-nachmittagsaufgabe-buchkatalog-fisi.md)
- [SQL zum Neuaufbau des Buchkatalogs in `dbp`](Inventar/tag02/05-buchkatalog-neu-aufbauen.sql)

## Tag 03 · Nachmittagsaufgabe zum Service Desk

- Einsatzliste für den Service Desk als [Markdown](Inventar/tag03/02-nachmittagsaufgabe-service-desk.md), [Word](Inventar/tag03/02-nachmittagsaufgabe-service-desk.docx) und [PDF](Inventar/tag03/02-nachmittagsaufgabe-service-desk.pdf)
- [SQL-Startbestand mit sechs Wartungsfällen](Inventar/tag03/01-wartungsfaelle.sql)

## Tag 04 · JOINs und Aggregatfunktionen

- Anleitung für den Aggregatfunktionen-Stack als [Markdown](Inventar/tag04/02-anleitung-stack-aggregatfunktionen.md), [Word](Inventar/tag04/02-anleitung-stack-aggregatfunktionen.docx) und [PDF](Inventar/tag04/02-anleitung-stack-aggregatfunktionen.pdf)
- [Docker-Stack für Portainer](Inventar/tag04/stack-dbp-aggregatfunktionen.yaml) und [SQL-Startbestand für die Bestellbeispiele](Inventar/tag04/01-aggregatfunktionen-startbestand.sql)

- Vormittagspraxis zum Adressbestand als [Markdown](Inventar/tag04/02-vormittag-adressen/00-vormittagspraxis-adressen-joins.md), [Word](Inventar/tag04/02-vormittag-adressen/00-vormittagspraxis-adressen-joins.docx) und [PDF](Inventar/tag04/02-vormittag-adressen/00-vormittagspraxis-adressen-joins.pdf)
- [SQL-Startbestand für die Adressübungen](Inventar/tag04/02-vormittag-adressen/01-adressen-startbestand.sql)

## Tag 05 · Unterabfragen mit Siewert-Kau

- [Übersicht mit Praxisblättern und Dateien](Inventar/tag05/README.md)
- [CSV-Import und Datenaufbereitung in phpMyAdmin](Inventar/tag05/02-siewertkau-rohdaten-normalisieren.md)
- [Komprimierte CSV für den Import](Inventar/tag05/assets/stamm_siewertkau-ohne-kopfzeile.csv.gz)

Weitere Aufgaben erscheinen zum jeweiligen Unterrichtstag.

Die Übungen sind für das eigene oder bereitgestellte Unterrichtslabor gedacht. Bei einem zugewiesenen Port oder Hostnamen gilt die Adresse aus dem Kurs. Verwende für eigene Eingaben fiktive Daten.

## Quellen und Hilfsmittel

- [Praxisbeispiele aus Datenbanken und SQL 2](https://github.com/stoykow/db2).
- KI-gestützte Erstellung und Überarbeitung der DBP-Anleitungen und Übungen.
