# Tag 05 · Unterabfragen mit Siewert-Kau

Die Übungen laufen im vorhandenen DBP-Docker-Stack mit phpMyAdmin in der Datenbank `dbp`.

1. [CSV importieren und den Artikelstamm aufbereiten](02-siewertkau-rohdaten-normalisieren.md). Du leitest Kategorien aus den Rohdaten ab und ordnest ihnen die Artikel zu.
2. [Unterabfragen am Artikelkatalog üben](01-vormittagspraxis-siewertkau.md). Du vergleichst Artikelpreise mit dem Durchschnitt des Sortiments und der jeweiligen Warengruppe.
3. [Preisprüfung vertiefen](03-praxis-siewertkau-katalog.md). Du übernimmst passende Artikel mit `INSERT INTO … SELECT` in eine Prüfliste.

## Dateien für den Import

- [Komprimierte CSV für phpMyAdmin](assets/stamm_siewertkau-ohne-kopfzeile.csv.gz). Lade die Datei herunter und wähle sie beim Import direkt als `.csv.gz` aus.
- [Original-CSV mit Kopfzeile](assets/stamm_siewertkau.csv) zur Sichtung und für den [zusätzlichen HeidiSQL-Import](02-siewertkau-rohdaten-normalisieren.md#zusatz-original-csv-in-heidisql-importieren).
- [Kommentiertes SQL zur Aufbereitung](03-siewertkau-rohdaten-normalisieren.sql) für Kategorien und Artikel.
- [SQL-Startbestand für die Preisabfragen](02-siewertkau-katalog.sql).
