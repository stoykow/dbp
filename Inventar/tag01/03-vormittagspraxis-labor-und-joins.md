---
lang: de-DE
title: "Laboreinstieg und geführte JOIN-Praxis"
subtitle: "Vormittagshandout für Tag 01"
module: "Datenbanken und Programmieren"
toc: false
---

# Laboreinstieg und geführte JOIN-Praxis

## 1. Labor öffnen und den Datenstand prüfen

Öffne die zugewiesene phpMyAdmin-Adresse, zum Beispiel `http://dbp-docker.local:8112/`. Melde dich mit dem Zugang aus dem Unterricht an. Wähle links die Datenbank `dbp` und öffne oben den Reiter **SQL**. Füge den Block ein und führe ihn aus.

```sql
SELECT DATABASE() AS datenbank;
SELECT COUNT(*) AS geraete FROM geraet;
SELECT COUNT(*) AS standorte FROM standort;
```

Im frischen Startstand lauten die drei Ergebnisse `dbp`, `5` und `4`. Die Adresse mit HTTP-Port gehört zur Browseroberfläche. Die Abfragen führt MariaDB aus. In Portainer kann die Lernbegleitung zeigen, wie die Dienste im Stack zusammenhängen.

Wenn die Seite unerreichbar ist, prüfe mit der Lernbegleitung VM-Adresse und HTTP-Port. Wenn die Seite lädt und der Login scheitert, prüfe den verwendeten Laborzugang. Wenn eine Tabelle fehlt, kontrolliere zuerst die ausgewählte Datenbank. Für die gemeinsame Besprechung kannst du mit den Startdaten unten weiterarbeiten.

## 2. Startdaten lesen

### Tabelle `standort`

| id | name |
| ---: | --- |
| 1 | Serverraum |
| 2 | Büro Nord |
| 3 | Werkstatt |
| 4 | Büro Süd |

### Tabelle `geraet`

| id | inventarnummer | bezeichnung | status | standort_id |
| ---: | --- | --- | --- | ---: |
| 1 | INV-101 | Core-Switch | aktiv | 1 |
| 2 | INV-102 | Access-Switch | aktiv | 2 |
| 3 | INV-103 | Notebook | wartung | 2 |
| 4 | INV-104 | Ersatzgerät | reserve | NULL |
| 5 | INV-105 | Diagnose-PC | aktiv | 3 |

Ordne INV-102 und INV-103 einem Standortnamen zu. Markiere den Primärschlüssel in `standort` und das Feld in `geraet`, das auf ihn verweist. Welcher Wert ist für INV-104 gespeichert? Das Wort `NULL` kennzeichnet hier einen fehlenden Wert.

## 3. Aktive Geräte anzeigen

Sage zuerst voraus, welche Inventarnummern im Ergebnis stehen. Führe dann diese Abfrage aus.

```sql
SELECT inventarnummer, bezeichnung
FROM geraet
WHERE status = 'aktiv'
ORDER BY inventarnummer;
```

Kontrolle: Die Abfrage liefert drei Zeilen. Ändere den Filter testweise auf `'wartung'` und vergleiche die Ausgaben.

## 4. INNER JOIN und LEFT JOIN vergleichen

Erkläre vor dem Ausführen, welche Gerätezeilen eine passende Standortzeile haben. Prüfe anschließend das Ergebnis im SQL-Reiter.

```sql
SELECT g.inventarnummer, s.name AS standort
FROM geraet AS g
INNER JOIN standort AS s ON s.id = g.standort_id
ORDER BY g.inventarnummer;
```

1. Notiere die Zeilenzahl und eine Inventarnummer, die im Startbestand vorhanden ist und im Ergebnis fehlt.
2. Ersetze `INNER JOIN` durch `LEFT JOIN`. Notiere die neue Zeilenzahl und den Standortwert der zusätzlichen Zeile.
3. Ergänze vor `ORDER BY` die Zeile `WHERE s.id IS NULL`. Vergleiche mit deiner Vorhersage aus Schritt 1.

Die beiden Abfragen liefern im frischen Stand vier beziehungsweise fünf Geräte. Nach dem Filter bleibt genau eine Zeile. Lass eine Person aus dem Team erklären, welche linke Tabelle der LEFT JOIN erhält.

## 5. Vom Standort ausgehen

Der Standortbericht soll alle Räume zeigen. Beginne mit `standort`, verbinde `geraet` per LEFT JOIN und gib `s.name` sowie `g.inventarnummer` aus. Verwende bei Bedarf diesen Einstieg:

```sql
SELECT s.name, g.inventarnummer
FROM standort AS s
LEFT JOIN geraet AS g ON g.standort_id = s.id
ORDER BY s.id, g.inventarnummer;
```

Kontrolle: Büro Süd ist sichtbar. Erkläre, warum Büro Nord zwei Zeilen hat. Bewahre deine Abfragen für den Nachmittag auf.

## Quellen und Hilfsmittel

- [DBP-Inventar für das Unterrichtslabor](../README.md).
- [DBP-Inventar: Schema und Startdaten](../sql/01-inventar.sql).
- [DBP-Labor](../README.md).
- KI-gestützte Erstellung der geführten Übungen.
