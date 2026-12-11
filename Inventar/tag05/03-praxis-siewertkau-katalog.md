---
lang: de-DE
title: "Unterabfragen im Artikelkatalog"
subtitle: "Tag 05, Praxis mit dem Siewert-Kau-Artikelstamm"
module: "Datenbanken und Programmieren"
toc: true
---

# Artikel für eine Preisprüfung auswählen

Du prüfst einen Artikelstamm aus der IT-Beschaffung und legst eine Liste für die Preisprüfung an. Der Bestand enthält 7.542 Artikel von 126 Herstellern in 101 Hauptwarengruppen. Die CSV eignet sich für Produkt- und Preisfragen.

## In phpMyAdmin starten

1. Öffne [phpMyAdmin im DBP-Labor](http://dbp-docker.local:8112/) oder die bereits am Vormittag verwendete Kursadresse. Melde dich mit deinem Kurskonto an und wähle **dbp**.
2. Wenn `Tag05_Artikelkatalog` aus dem Vormittag bereits vorhanden ist, gehe zu Schritt 3. Sonst importiere [02-siewertkau-katalog.sql](02-siewertkau-katalog.sql) über **Importieren → SQL** als UTF-8. In einer geteilten Instanz importiert die Lernbegleitung einmal.
3. Prüfe mit `SELECT COUNT(*) FROM Tag05_Artikelkatalog;`, ob **7.542 Artikel** erfasst sind.

| Feld im Übungsimport | Quelle und Bedeutung |
| --- | --- |
| `Artikel_ID`, `Artikelnummer` | `id` und `art_nr` sind im Ausgangsbestand eindeutig. |
| `Bezeichnung`, `Hersteller`, `Warengruppe` | Artikeltitel, Hersteller und erste Ebene der Warengruppe. |
| `EAN` | Textfeld mit möglichen führenden Nullen. 79 Einträge fehlen, weitere Werte kommen mehrfach vor. |
| `Vertriebspreis` | Numerischer Wert aus `vertrieb_preis`. Die Spalte `art_preis` der CSV enthält durchgehend `NULL`. |
| `Lagerkennzeichen` | Die Quelle enthält hier 0 oder 1. Für die Übung verwenden wir den Wert als Filter. |

Der Übungsimport übernimmt die für die Abfragen benötigten Felder. [Original-CSV](assets/stamm_siewertkau.csv)

## Ein Vergleichswert für das ganze Sortiment

```sql
-- Der innere SELECT liefert den Gesamtdurchschnitt als Vergleichswert.
SELECT p.Artikelnummer, p.Bezeichnung, p.Vertriebspreis
FROM Tag05_Artikelkatalog AS p
WHERE p.Vertriebspreis > (
    SELECT AVG(x.Vertriebspreis) FROM Tag05_Artikelkatalog AS x
)
ORDER BY p.Vertriebspreis DESC, p.Artikel_ID
LIMIT 20;
```

Der Mittelwert des Felds `Vertriebspreis` liegt bei etwa **1.736,10**. Insgesamt liegen **1.210 Artikel** darüber. `LIMIT 20` zeigt nur die ersten 20 sortierten Treffer. Schreibe eine gesonderte Zählabfrage mit demselben Filter für die vollständige Trefferzahl.

## Mit der eigenen Warengruppe vergleichen

```sql
-- Der innere SELECT nutzt die Warengruppe des aktuell betrachteten Artikels.
SELECT p.Artikelnummer, p.Warengruppe, p.Vertriebspreis
FROM Tag05_Artikelkatalog AS p
WHERE p.Vertriebspreis > (
    SELECT AVG(x.Vertriebspreis)
    FROM Tag05_Artikelkatalog AS x
    WHERE x.Warengruppe = p.Warengruppe
)
ORDER BY p.Warengruppe, p.Vertriebspreis DESC, p.Artikel_ID
LIMIT 30;
```

Insgesamt ergeben sich **2.240 Treffer**. Nenne in einem Satz den Unterschied zum Gesamtdurchschnitt. Ermittle als weitere Aufgabe mit `EXISTS`, welche der Warengruppen mindestens einen Artikel mit `Lagerkennzeichen = 0` enthalten.

## Auswahl zunächst lesen, dann übernehmen

Die Prüfliste soll Artikel mit `Lagerkennzeichen = 1` aufnehmen, deren Vertriebspreis über dem Durchschnitt **ihrer eigenen Warengruppe** liegt. Führe für die Vorschau den `SELECT` ohne die erste `INSERT`-Zeile aus. Verwende dafür kein `LIMIT`, wenn du die vollständige Trefferzahl prüfen willst.

```sql
-- Übernimmt nur Artikel, die die Kriterien erfüllen und noch fehlen.
INSERT INTO Tag05_Katalogpruefung (Artikel_ID, Auswahlgrund)
SELECT p.Artikel_ID, 'Über Durchschnitt der eigenen Warengruppe'
FROM Tag05_Artikelkatalog AS p
WHERE p.Lagerkennzeichen = 1
  AND p.Vertriebspreis > (
      SELECT AVG(x.Vertriebspreis)
      FROM Tag05_Artikelkatalog AS x
      WHERE x.Warengruppe = p.Warengruppe
  )
  AND NOT EXISTS (
      SELECT 1 FROM Tag05_Katalogpruefung AS k
      WHERE k.Artikel_ID = p.Artikel_ID
  );
```

Im leeren Startstand kommen **2.239 Artikel** hinzu. Prüfe die Zeilenzahl in `Tag05_Katalogpruefung`. Führe den `SELECT` danach erneut aus. Wenn Quelle und Prüfliste gleich geblieben sind, liefert die Vorschau keine neuen IDs.

Verbinde für die Ausgabe `Tag05_Katalogpruefung` mit `Tag05_Artikelkatalog` über `Artikel_ID`. Gib Artikelnummer, Hersteller, Warengruppe, Preis und Auswahlgrund aus. Sortiere nach Warengruppe, Preis absteigend und Artikel-ID. Halte die Bedeutung der beiden Unterabfragen in deiner SQL-Datei mit eigenen Kommentaren fest.

## Quellen und Hilfsmittel

- [Bereitgestellter Siewert-Kau-Artikelstamm](assets/stamm_siewertkau.csv).
- KI-Hinweis. Aufbereitung des Übungsimports, der SQL-Beispiele und des Praxisblatts mit KI-Unterstützung.
