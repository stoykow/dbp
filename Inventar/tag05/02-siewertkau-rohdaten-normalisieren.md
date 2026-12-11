---
lang: de-DE
title: "Vom Siewert-Kau-Export zum Artikelstamm"
subtitle: "Tag 05, CSV-Import, Datenmodell und INSERT INTO … SELECT in phpMyAdmin"
module: "Datenbanken und Programmieren"
toc: true
---

# Vom Siewert-Kau-Export zum Artikelstamm

Die IT-Beschaffung erhält 7.542 Artikel als CSV. Du importierst die Datei, leitest aus den wiederholten Warengruppennamen eine Kategorienliste ab und verknüpfst jeden Artikel mit seiner Kategorie. Zum Schluss prüfst du, wie sich das Modell für Artikel mit mehreren Kategorien erweitern lässt.

## 1. In phpMyAdmin vorbereiten und die CSV importieren

1. Öffne [phpMyAdmin](http://dbp-docker.local:8112/) oder die für deinen Kurs vereinbarte Adresse. Melde dich mit dem Kurskonto an und wähle links `dbp`.
2. Öffne den Reiter **SQL**. Kopiere zunächst nur Abschnitt **A** aus der [SQL-Anleitung](03-siewertkau-rohdaten-normalisieren.sql) in das Abfragefeld und führe ihn aus. Aktualisiere bei Bedarf den Datenbankbaum. `Tag05_SK_Rohartikel` ist jetzt als Zieltabelle verfügbar.
3. Öffne `Tag05_SK_Rohartikel` und wähle oben **Importieren**. Wähle die [komprimierte CSV ohne Kopfzeile](assets/stamm_siewertkau-ohne-kopfzeile.csv.gz). Die Datei enthält dieselben 7.542 Datensätze wie die [Original-CSV mit Kopfzeile](assets/stamm_siewertkau.csv). Die komprimierte Fassung passt unter das übliche Upload-Limit des Kursstacks. Beim Einlesen in die vorhandene Tabelle ordnet phpMyAdmin die Werte nach Spaltenreihenfolge zu.

| Einstellung | Wert |
| --- | --- |
| Format | **CSV** |
| Zeichensatz der Datei | `utf-8` |
| Zieltabelle | `dbp` → `Tag05_SK_Rohartikel` |
| Feldtrenner | `,` |
| Feldeinfassung | `"` |
| Escape-Zeichen | `"` |
| Zeilentrenner | `\n` |
| Spaltennamen und Begrenzung der Zeilenzahl | Leer lassen. Die Datei enthält alle 22 Felder in der Reihenfolge der Tabelle. |
| Weitere Optionen | Vorhandene Zeilen ersetzen und INSERT-Fehler ignorieren bleiben aus. |

4. Starte den Import. Führe im Reiter **SQL** Abschnitt **B** aus und prüfe **7.542 Rohartikel** und **101 verschiedene Hauptwarengruppen**. Die Artikelnummer `15105066` muss die Warengruppe `HDD 2,5` behalten. Bei `15102796` muss die EAN `0190198893376` mit der führenden Null erscheinen. Prüfe für die Textcodierung auch „Möbel“ beim ersten Artikel `15100003`.
5. Ist der Rohbestand bereits vollständig vorhanden, geh direkt zum nächsten Schritt. Falls phpMyAdmin die Datei nicht einliest, nutze für die Modellübung den unten beschriebenen SQL-Ausweichweg.

Wenn ihr dieselbe Kursinstanz nutzt, führt die Lernbegleitung den Import und die Schreibblöcke einmal vor. Die Prüfungen und `SELECT`-Abfragen könnt ihr parallel ausführen.

Die Rohimporttabelle hat 22 Textspalten. Im aufbereiteten Modell behandelst du Artikelnummer und EAN weiterhin als Text, damit führende Nullen erhalten bleiben. `NULLIF` vereinheitlicht fehlende EAN als SQL-`NULL`. Den `vertrieb_preis` wandelst du in `DECIMAL` um, damit du damit rechnen kannst. `art_preis` und die zweite und dritte Warengruppenebene sind im Export durchgehend leer.

## 2. Kategorien anlegen und Artikel zuordnen

Im Schema `dbp` liegen Rohimport, Kategorien und Artikel als eigene Tabellen. Ein Artikel gehört in diesem Modell zu einer Hauptwarengruppe. Der Kategoriename steht einmal in der Kategorientabelle. Die Artikeltabelle speichert dazu den Fremdschlüssel `Kategorie_ID`.

```mermaid
erDiagram
    KATEGORIE ||--o{ ARTIKEL : enthaelt
```

Lege die beiden Zieltabellen aus Abschnitt **C** an. Zeige dann die Warengruppen und ihre Artikelzahlen an. `TRIM()` entfernt Leerzeichen am Anfang und Ende eines Namens. `GROUP BY` fasst gleiche Namen zusammen. Mit `COUNT(*)` siehst du die Artikelzahl je Gruppe.

```sql
SELECT TRIM(art_gruppe1) AS Bezeichnung, COUNT(*) AS Anzahl
FROM Tag05_SK_Rohartikel
GROUP BY TRIM(art_gruppe1)
ORDER BY Anzahl DESC;
```

In die leere Kategorientabelle übernimmst du anschließend nur die Namen:

```sql
INSERT INTO Tag05_SK_Kategorie (Bezeichnung)
SELECT TRIM(art_gruppe1)
FROM Tag05_SK_Rohartikel
GROUP BY TRIM(art_gruppe1);
```

Die Artikelzahl kannst du jederzeit mit der Vorschau neu berechnen. Stehen in den Rohdaten noch die Gruppennamen, kannst du für die komplette Übernahme den Schreibblock in Abschnitt **C** von `START TRANSACTION` bis `COMMIT` in einem SQL-Aufruf ausführen. Dort überspringt `INSERT IGNORE` bereits vorhandene Kategorien. Der `JOIN` ordnet den Artikeln die passende `Kategorie_ID` zu. `NOT EXISTS` überspringt bereits vorhandene Artikel.

Die Kontrollabfragen ergeben **101 Kategorien** und **7.542 Artikel**. Bei einer Wiederholung des Schreibblocks kommen **0 Zeilen** hinzu.

**Frage für die Gruppe:** Was muss sich ändern, wenn die Kategorie „HDD 2,5“ umbenannt wird? Weil die Artikel auf die Kategorie-ID verweisen, genügt eine Änderung am Kategorienamen.

### Optional: UPDATE mit einem korrelierten Subselect

Nach der Artikelübernahme kannst du die Kategorie-ID im Rohimport probeweise per Subselect einsetzen. Das ist bei vollständiger Zuordnung eine Alternative zu `UPDATE … JOIN`. Für den Test müssen in `art_gruppe1` noch die Gruppennamen stehen. Sende den folgenden Block in phpMyAdmin als einen SQL-Aufruf:

```sql
START TRANSACTION;

UPDATE Tag05_SK_Rohartikel AS r
SET art_gruppe1 = (
    SELECT k.Kategorie_ID
    FROM Tag05_SK_Kategorie AS k
    WHERE k.Bezeichnung = TRIM(r.art_gruppe1)
);

SELECT art_nr, art_gruppe1 AS Kategorie_ID
FROM Tag05_SK_Rohartikel
WHERE art_nr IN ('15100003', '15105066');

ROLLBACK;
```

Der Subselect greift auf `r.art_gruppe1` der aktuellen Zeile zu. Bei einer fehlenden Kategorie würde er `NULL` liefern. `ROLLBACK` stellt die ursprünglichen Gruppennamen für weitere Übungen wieder her.

### Artikel aus Rohdaten mit Kategorie-IDs übernehmen

Wenn ihr die Kategorie-IDs bereits per `UPDATE` in `art_gruppe1` gespeichert habt und `Tag05_SK_Artikel` leer ist, verwendet diesen kurzen Import. Die Tabelle legt ihr mit `CREATE TABLE` aus Abschnitt **C** an.

```sql
INSERT INTO Tag05_SK_Artikel (
    Artikel_ID, Artikelnummer, Bezeichnung, Hersteller, EAN,
    Vertriebspreis, Lagerkennzeichen, Kategorie_ID
)
SELECT
    id, art_nr, art_titel, art_hersteller, NULLIF(art_ean, ''),
    vertrieb_preis, CAST(vertrieb_lager AS DECIMAL(3,2)), art_gruppe1
FROM Tag05_SK_Rohartikel;
```

Zur Kontrolle liefert `SELECT COUNT(*) FROM Tag05_SK_Artikel;` **7.542 Artikel**.

## 3. Preisvergleich und Datenmodell

Führe in Abschnitt **D** den Preisvergleich am aufbereiteten Modell aus. Die Unterabfrage ermittelt über `Kategorie_ID` den Durchschnitt der Kategorie des gerade betrachteten Artikels. Der `JOIN` zeigt im Ergebnis den lesbaren Kategorienamen. Für die Kontrollzahl ersetze die Ausgabespalten durch `COUNT(*)` und lass `ORDER BY` und `LIMIT` weg. Es sind **2.240 Artikel**.

- **Artikel in mehreren Kategorien:** Lege eine Verknüpfungstabelle `Artikel_Kategorie` mit `Artikel_ID` und `Kategorie_ID` an. Beide zusammen bilden den Primärschlüssel. Eine Zeile steht für eine Zuordnung. Wenn alle Zuordnungen über diese Tabelle laufen, entfällt `Kategorie_ID` in `Artikel`.

## 4. Hersteller auslagern und verknüpfen

Führe diese Schritte nach dem Artikelimport aus. Am Ende steht in der Artikeltabelle die Hersteller-ID. Den Namen liest du aus `Tag05_SK_Hersteller`.

1. **Herstellertabelle anlegen.** Setze dieselbe Kollation wie in `Tag05_SK_Artikel`. Beim Vergleich der Herstellernamen im `JOIN` müssen die Sortier- und Vergleichsregeln zusammenpassen.

   ```sql
   CREATE TABLE Tag05_SK_Hersteller (
       Hersteller_ID INT AUTO_INCREMENT PRIMARY KEY,
       Bezeichnung VARCHAR(255) NOT NULL UNIQUE
   ) DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
   ```

   Ist die Tabelle bereits angelegt und das `UPDATE` meldet Fehler `#1267`, gleiche mit diesem Befehl die Kollation an. Führe danach das `UPDATE` aus Schritt 3 erneut aus.

   ```sql
   ALTER TABLE Tag05_SK_Hersteller
   CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```

2. **Jeden Herstellernamen einmal aus den Artikeln übernehmen.**

   ```sql
   INSERT INTO Tag05_SK_Hersteller (Bezeichnung)
   SELECT TRIM(Hersteller)
   FROM Tag05_SK_Artikel
   GROUP BY TRIM(Hersteller);
   ```

3. **Die Namen in der Artikeltabelle durch die passenden IDs ersetzen.**

   ```sql
   UPDATE Tag05_SK_Artikel AS a
   JOIN Tag05_SK_Hersteller AS h
       ON h.Bezeichnung = TRIM(a.Hersteller)
   SET a.Hersteller = h.Hersteller_ID;
   ```

4. **Spalte umbenennen, in `INT` umwandeln und den Fremdschlüssel setzen.** Beide Seiten der Beziehung verwenden `INT`.

   ```sql
   ALTER TABLE Tag05_SK_Artikel
       CHANGE COLUMN Hersteller Hersteller_ID INT NOT NULL,
       ADD CONSTRAINT fk_tag05_sk_artikel_hersteller
           FOREIGN KEY (Hersteller_ID)
           REFERENCES Tag05_SK_Hersteller (Hersteller_ID);
   ```

## Ausweichweg bei gesperrtem CSV-Import

Führe Abschnitt **A** aus und prüfe, ob `Tag05_SK_Rohartikel` leer ist. Falls `Tag05_Artikelkatalog` noch fehlt, wähle links `dbp` und importiere den [vorbereiteten Katalog](02-siewertkau-katalog.sql) über **Importieren** mit dem Format **SQL** und dem Zeichensatz `utf-8`. Übernimm aus dieser Fassung im Reiter **SQL** die acht Spalten für das Datenmodell. Die 14 übrigen CSV-Felder bleiben bei diesem Ausweichweg leer.

```sql
INSERT INTO Tag05_SK_Rohartikel (
    id, art_nr, art_titel, art_ean, art_gruppe1,
    art_hersteller, vertrieb_preis, vertrieb_lager
)
SELECT k.Artikel_ID, k.Artikelnummer, k.Bezeichnung, k.EAN, k.Warengruppe,
       k.Hersteller, k.Vertriebspreis, CONCAT(k.Lagerkennzeichen, '.00')
FROM Tag05_Artikelkatalog AS k
WHERE NOT EXISTS (
    SELECT 1
    FROM Tag05_SK_Rohartikel AS r
    WHERE r.id = CAST(k.Artikel_ID AS CHAR)
);
```

Führe danach die Prüfungen und die Aufbereitung ab Abschnitt **B** aus. Die Preisprüfung aus den Folien arbeitet weiterhin mit dem vorbereiteten Katalog in `Tag05_Artikelkatalog`.

## Zusatz: Original-CSV in HeidiSQL importieren

[Windows-VM mit MariaDB und HeidiSQL einrichten](../../windows-vm/00-anleitung-windows-vm-mariadb-heidisql.md)

1. Öffne in der Windows-VM die Sitzung `DBP-Uebung` und wähle `dbp`. Falls die Rohdatentabelle fehlt, führe im Reiter **Abfrage** zuerst Abschnitt **A** aus. [SQL-Skript](03-siewertkau-rohdaten-normalisieren.sql)
2. Lade die [Original-CSV mit Kopfzeile](https://raw.githubusercontent.com/stoykow/dbp/main/Inventar/tag05/assets/stamm_siewertkau.csv) in den Downloadordner der VM. Prüfe, ob die Zieltabelle leer ist.
3. Kopiere den folgenden Block in **Abfrage** und drücke **F9**. Passe den Dateipfad an, wenn du die CSV an einem anderen Ort gespeichert hast.

```sql
LOAD DATA LOCAL INFILE 'C:/Users/Administrator/Downloads/stamm_siewertkau.csv'
INTO TABLE dbp.tag05_sk_rohartikel
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

SHOW WARNINGS LIMIT 10;

SELECT COUNT(*) AS Artikel
FROM dbp.tag05_sk_rohartikel;
```

Der Befehl liest UTF-8 mit Komma als Feldtrenner und überspringt die Kopfzeile. Erwartet sind **7.542 Artikel**. Meldet der Importdialog „Keine Zeilen importiert“, kannst du diesen SQL-Block direkt ausführen und die Meldungen unter `SHOW WARNINGS` prüfen. [MariaDB-Dokumentation zum Dateiimport](https://mariadb.com/docs/server/reference/sql-statements/data-manipulation/inserting-loading-data/load-data-into-tables-or-index/load-data-infile)

## Quellen und Hilfsmittel

- [Original-CSV des Siewert-Kau-Artikelstamms](assets/stamm_siewertkau.csv) und [kommentierte SQL-Anleitung](03-siewertkau-rohdaten-normalisieren.sql).
- [phpMyAdmin-Dokumentation zum Import](https://docs.phpmyadmin.net/en/latest/import_export.html), [CSV-Parser von phpMyAdmin 5.2.3](https://github.com/phpmyadmin/phpmyadmin/blob/RELEASE_5_2_3/libraries/classes/Plugins/Import/ImportCsv.php) und [Upload-Einstellungen des phpMyAdmin-Containers](https://github.com/phpmyadmin/docker#usage).
- Der Unterrichtsablauf, das Datenmodell und die SQL-Beispiele wurden mit KI-Unterstützung aufbereitet.
