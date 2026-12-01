---
lang: de-DE
title: "Geräteumzug mit Protokoll"
subtitle: "Praxisauftrag für Tag 3"
module: "Datenbanken und Programmieren"
toc: false
---

# Geräteumzug mit Protokoll

## Auftrag

Der Access-Switch `INV-102` soll von Büro Nord in die Werkstatt umziehen. Standortänderung und Eintrag im Umzugsprotokoll bilden einen Vorgang. Arbeite im eigenen DBP-Labor. In einem gemeinsam genutzten Labor übernimmt die Lernbegleitung die Schreibschritte.

## Ausgangszustand prüfen

```sql
SELECT id, inventarnummer, standort_id FROM geraet WHERE id = 2;
SELECT id, name FROM standort WHERE id IN (2, 3);
SELECT * FROM umzug WHERE geraet_id = 2;
```

Gerät 2 steht im Ausgangszustand an Standort 2. Standort 3 ist die Werkstatt. Liegt das Gerät bereits an Standort 3, prüfe den bestehenden Protokolleintrag und nutze für die Schreibübung einen frischen Übungsstand.

## Pflichtteil

Führe den folgenden Block in phpMyAdmin zusammen aus. Bei einer dauerhaften MariaDB-Clientsitzung kannst du die Zeilen einzeln ausführen.

```sql
START TRANSACTION;
UPDATE geraet SET standort_id = 3 WHERE id = 2 AND standort_id = 2;
INSERT INTO umzug (geraet_id, von_standort_id, nach_standort_id)
SELECT 2, 2, 3 WHERE ROW_COUNT() = 1;
SELECT standort_id FROM geraet WHERE id = 2;
SELECT * FROM umzug WHERE geraet_id = 2 ORDER BY id DESC;
ROLLBACK;
```

1. Halte den Zwischenzustand und den Zustand nach dem Rollback fest. Führe dazu die Ausgangsabfragen erneut aus.
2. Wiederhole den Block bei passendem Ausgangszustand mit `COMMIT` als letzter Zeile. Frage danach Standort und Umzugsprotokoll erneut ab.
3. Erkläre, warum `ROW_COUNT()` direkt auf das Update folgt und wie die Abfrage einen überflüssigen Protokolleintrag beim Wiederholen verhindert.

Bei einem Fehler im Schreibablauf in derselben Sitzung `ROLLBACK` ausführen. In phpMyAdmin zusammengehörende Statements als Block abschicken. Verwende für einen manuellen Fehler- und Abbruchtest eine durchgängige Clientsitzung.

## Kontrolle und Abgabe

Nach dem Rollback steht das Gerät weiterhin an Standort 2. Nach dem Commit steht es an Standort 3 und der Wechsel 2 nach 3 ist einmal protokolliert. Gib die verwendeten Statements, deine Vorher- und Nachher-Abfragen und einen Satz zur Auswirkung von Autocommit ab.

## Vertiefung

Sage voraus, was nach einem erfolgreichen UPDATE und einem danach fehlerhaften INSERT passiert. Führe den Test nur in einer dauerhaften Übungssitzung mit abschließendem Rollback durch. Nutze ein anderes Gerät mit bekanntem Ausgangsstand und im INSERT eine nicht vorhandene Ziel-ID.

## Quellen und Hilfsmittel

- [DBP-Inventar für das Unterrichtslabor](../README.md).
- [MariaDB-Dokumentation zur Transaktionssteuerung](https://mariadb.com/docs/server/reference/sql-statements/transactions/start-transaction).
- KI-gestützte Erstellung und didaktische Anpassung für DBP.
