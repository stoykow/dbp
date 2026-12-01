---
lang: de-DE
title: "Einen Inventarbericht als View bereitstellen"
subtitle: "Praxisauftrag für Tag 2"
module: "Datenbanken und Programmieren"
toc: false
---

# Einen Inventarbericht als View bereitstellen

## Auftrag

Erstelle eine wiederverwendbare Inventarliste und mehrere Filter für das Service-Desk-Team. Du arbeitest mit den Tabellen `geraet` und `standort` in MariaDB.

## Pflichtteil

1. Ermittle Standorte, deren Name mit „Büro“ beginnt. Notiere die IDs aus der inneren Abfrage.
2. Nutze die Standortabfrage in einem Subselect mit `IN`. Gib Inventarnummer und Bezeichnung der Geräte in diesen Büros aus. Führe die innere und die gesamte Abfrage aus.
3. Erstelle `v_inventar` mit `inventarnummer`, `status` und dem Standortnamen als `standort`. Nutze einen LEFT JOIN ab `geraet`.
4. Lies die View aus. Gib die Zeile ohne Standort sowie die Geräte in Büro Nord mit zwei getrennten Abfragen aus. Zeige die gespeicherte Definition mit `SHOW CREATE VIEW v_inventar;`.

## Kontrolle und Abgabe

Der Startbestand enthält zwei Bürogeräte. Die View enthält fünf Geräte und genau eine Zeile mit `NULL` als Standort. Gib die SQL-Datei mit der Definition und den Kontrollabfragen ab. Beschreibe kurz, welche Teile sich ändern, wenn ein Gerät umzieht.

## Vertiefung

Finde Standorte ohne Geräte mit `NOT EXISTS`. Vergleiche den Befund mit deinem LEFT JOIN ab `standort` von Tag 1. Erkläre in beiden Varianten, woran du den fehlenden Treffer erkennst.

## Quellen und Hilfsmittel

- [DBP-Inventar für das Unterrichtslabor](../README.md).
- [MariaDB-Dokumentation zu CREATE VIEW](https://mariadb.com/docs/server/server-usage/views/create-view).
- KI-gestützte Erstellung und didaktische Anpassung für DBP.
