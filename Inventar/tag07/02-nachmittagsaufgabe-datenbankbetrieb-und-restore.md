---
lang: de-DE
title: "Ein Inventar sichern und in einem zweiten Stack prüfen"
subtitle: "Praxisauftrag für Tag 7"
module: "Datenbanken und Programmieren"
toc: false
---

# Ein Inventar sichern und in einem zweiten Stack prüfen

## Auftrag

Erstelle aus der DBP-Datenbank eine SQL-Sicherung und überprüfe sie in einem eigenen Restore-Stack. Arbeite mit den Übungsdaten aus Tag 1 bis 5. Bei einem gemeinsam genutzten Labor stellt die Lernbegleitung den zweiten Stack bereit. [Docker-Labor](../README.md#wiederherstellungstest)

## 1. Referenz aufnehmen

1. Notiere Quell-URL, Stackname und Exportzeit. Kontrolliere, dass du im Kursstack und in `dbp` arbeitest.
2. Halte die Zeilenzahlen von `standort`, `geraet`, `umzug` und `geraet_audit` fest. Lies `v_inventar` und rufe `CALL geraete_am_standort(2);` auf. Notiere die Ergebnisse.
3. Ermittle in Portainer den Zustand der beiden Dienste sowie den Namen des MariaDB-Volumes. Schlage je eine Prüfung für eine unerreichbare Webseite und für eine abgelehnte Anmeldung vor.

## 2. Sicherung erstellen und wiederherstellen

1. Wähle die Datenbank `dbp` und öffne in phpMyAdmin **Exportieren**. Nutze die angepassten Optionen für SQL. Exportiere alle Tabellen und die View mit Struktur und Daten. Aktiviere die Optionen für Routinen und Trigger. Speichere die Datei auf dem Host außerhalb der VM.
2. Öffne die Datei als Text und suche die Definitionen für `v_inventar`, `geraete_am_standort` und `trg_geraet_status`. Falls ein Objekt fehlt, prüfe Auswahl und Exportoptionen erneut.
3. Öffne phpMyAdmin des Restore-Stacks in einem neuen Tab. Prüfe Ziel-Port, Datenbank `dbp` und leeren Zielstand. Wähle dort **Importieren**, wähle die SQL-Datei und starte den Import.
4. Wiederhole die Kontrollabfragen im Ziel. Prüfe zusätzlich mit `SHOW TRIGGERS;`, ob der Trigger vorhanden ist. Führe den Test von Tag 5 im Ziel mit Rollback aus. Prüfe danach, ob der Status und die Zahl der Auditzeilen zum Ausgangsstand passen.

## Kontrolle und Abgabe

Gib ein kurzes Wiederherstellungsprotokoll mit Quell- und Zieladresse, Sicherungszeitpunkt, Objektliste und Soll-Ist-Vergleich ab. Ein erfolgreicher Importdialog allein belegt noch keinen erfolgreichen Wiederanlauf.

## Vertiefung

Erkläre am DBP-Stack, welche Daten einen normalen Containerneustart überstehen. Leite daraus ab, wofür du zusätzlich eine Kopie außerhalb der VM brauchst.

## Quellen und Hilfsmittel

- [DBP-Inventar für das Unterrichtslabor](../README.md).
- [phpMyAdmin-Dokumentation zu Import und Export](https://docs.phpmyadmin.net/en/release_5_2_0/import_export.html).
- KI-gestützte Erstellung und didaktische Anpassung für DBP.
