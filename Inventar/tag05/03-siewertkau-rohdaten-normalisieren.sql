-- DBP Tag 05: Siewert-Kau-Rohdaten in phpMyAdmin importieren und aufbereiten.
-- Führe die Abschnitte nacheinander aus. Zwischen A und B importierst du
-- stamm_siewertkau-ohne-kopfzeile.csv.gz in Tag05_SK_Rohartikel.

-- A. Rohdatentabelle für den CSV-Import anlegen.

USE dbp;
SET NAMES utf8mb4;

-- Reihenfolge wie in der CSV. Werte kommen zunächst als Text an.
-- Die CSV-ID identifiziert jede Quellzeile eindeutig.
CREATE TABLE IF NOT EXISTS Tag05_SK_Rohartikel (
    id VARCHAR(32) PRIMARY KEY,
    art_nr VARCHAR(32),
    art_titel TEXT,
    art_beschreibung TEXT,
    art_ean VARCHAR(32),
    art_gewicht VARCHAR(32),
    art_pdf TEXT,
    art_bild TEXT,
    art_gruppe1 VARCHAR(255),
    art_gruppe2 VARCHAR(255),
    art_gruppe3 VARCHAR(255),
    art_preis VARCHAR(32),
    art_mwst VARCHAR(32),
    art_hersteller VARCHAR(255),
    art_hersteller_art_nr VARCHAR(80),
    vertrieb VARCHAR(255),
    vertrieb_rechnung VARCHAR(80),
    vertrieb_art_nr VARCHAR(80),
    vertrieb_preis VARCHAR(32),
    vertrieb_release VARCHAR(80),
    vertrieb_create VARCHAR(80),
    vertrieb_lager VARCHAR(32)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Öffne die Rohdatentabelle in phpMyAdmin und importiere die komprimierte
-- Datei im Format CSV. Verwende UTF-8, Komma als Feldtrenner, ein doppeltes
-- Anführungszeichen für Feldeinfassung und Escape-Zeichen sowie \n als Zeilenende.
-- Wenn der vollständige Bestand bereits vorliegt, den Import überspringen.

-- B. Rohdaten prüfen, bevor du Werte in die Zieltabelle übernimmst.

-- Soll: 7.542 Rohartikel, 7.542 Artikelnummern und 101 Hauptwarengruppen.
-- Die zweite und dritte Warengruppenebene liefern jeweils 0 Werte.
SELECT COUNT(*) AS Rohartikel,
       COUNT(DISTINCT art_nr) AS Artikelnummern,
       COUNT(DISTINCT TRIM(art_gruppe1)) AS Hauptwarengruppen,
       COUNT(NULLIF(NULLIF(TRIM(art_gruppe2), ''), 'NULL')) AS Ebene_2,
       COUNT(NULLIF(NULLIF(TRIM(art_gruppe3), ''), 'NULL')) AS Ebene_3
FROM Tag05_SK_Rohartikel;

-- Stichprobe: Umlaute in den Warengruppen und die führende Null in der EAN
-- zum Artikel 15102796 sollen nach dem Import erhalten sein.
SELECT art_nr, art_gruppe1, art_ean
FROM Tag05_SK_Rohartikel
WHERE art_nr IN ('15105066', '15102796', '15100003')
ORDER BY art_nr;

-- Diese Abfrage muss 0 ergeben. Bei Abweichungen prüfe die CSV-Zuordnung.
-- IDs dienen als Verknüpfung. Preis und Lagerkennzeichen kommen aus dem Vertrieb.
SELECT COUNT(*) AS Zeilen_mit_fehlerhaften_Pflichtwerten
FROM Tag05_SK_Rohartikel AS r
WHERE r.id NOT REGEXP '^[1-9][0-9]{0,8}$'
   OR NULLIF(NULLIF(TRIM(r.art_nr), ''), 'NULL') IS NULL
   OR NULLIF(NULLIF(TRIM(r.art_titel), ''), 'NULL') IS NULL
   OR NULLIF(NULLIF(TRIM(r.art_hersteller), ''), 'NULL') IS NULL
   OR NULLIF(NULLIF(TRIM(r.art_gruppe1), ''), 'NULL') IS NULL
   OR COALESCE(TRIM(r.vertrieb_preis), '') NOT REGEXP '^[0-9]{1,10}[.][0-9]{2}$'
   OR COALESCE(TRIM(r.vertrieb_lager), '') NOT IN ('0.00', '1.00');

-- C. Zieltabelle für Kategorien und verknüpfte Artikel aufbauen.

CREATE TABLE IF NOT EXISTS Tag05_SK_Kategorie (
    Kategorie_ID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Bezeichnung VARCHAR(255) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS Tag05_SK_Artikel (
    Artikel_ID INT UNSIGNED PRIMARY KEY,
    Artikelnummer VARCHAR(32) NOT NULL UNIQUE,
    Bezeichnung VARCHAR(255) NOT NULL,
    Hersteller VARCHAR(80) NOT NULL,
    EAN VARCHAR(13),
    Vertriebspreis DECIMAL(12,2) NOT NULL,
    Lagerkennzeichen TINYINT UNSIGNED NOT NULL,
    Kategorie_ID INT UNSIGNED NOT NULL,
    KEY idx_tag05_sk_artikel_kategorie_preis (Kategorie_ID, Vertriebspreis),
    CONSTRAINT fk_tag05_sk_artikel_kategorie FOREIGN KEY (Kategorie_ID)
        REFERENCES Tag05_SK_Kategorie (Kategorie_ID),
    CHECK (Lagerkennzeichen IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Erst lesen: DISTINCT reduziert wiederholte Kategorien auf je eine Zeile.
SELECT DISTINCT TRIM(art_gruppe1) AS Bezeichnung
FROM Tag05_SK_Rohartikel
WHERE NULLIF(NULLIF(TRIM(art_gruppe1), ''), 'NULL') IS NOT NULL
ORDER BY Bezeichnung;

-- Sende in phpMyAdmin alles von START TRANSACTION bis COMMIT gemeinsam ab.
-- Die Transaktion bündelt die beiden Schreibschritte in derselben Sitzung.
START TRANSACTION;

-- NOT EXISTS prüft für jede Quellkategorie, ob sie in der Zieltabelle fehlt.
INSERT INTO Tag05_SK_Kategorie (Bezeichnung)
SELECT q.Bezeichnung
FROM (
    SELECT DISTINCT TRIM(art_gruppe1) AS Bezeichnung
    FROM Tag05_SK_Rohartikel
    WHERE NULLIF(NULLIF(TRIM(art_gruppe1), ''), 'NULL') IS NOT NULL
) AS q
WHERE NOT EXISTS (
    SELECT 1 FROM Tag05_SK_Kategorie AS k
    WHERE k.Bezeichnung = q.Bezeichnung
);

-- Erste Übernahme: 101 neue Kategorien. Wiederholung: 0.
SELECT ROW_COUNT() AS Neue_Kategorien;

-- Erst lesen: JOIN liefert zur Bezeichnung die Kategorie-ID als Fremdschlüssel.
SELECT r.id, r.art_titel, k.Kategorie_ID, k.Bezeichnung AS Kategorie
FROM Tag05_SK_Rohartikel AS r
JOIN Tag05_SK_Kategorie AS k ON k.Bezeichnung = TRIM(r.art_gruppe1)
ORDER BY r.id
LIMIT 10;

-- Jetzt schreiben: Der Artikel erhält die Kategorie-ID. EAN bleibt Text,
-- damit führende Nullen erhalten bleiben. Eine fehlende EAN wird SQL-NULL.
INSERT INTO Tag05_SK_Artikel (
    Artikel_ID, Artikelnummer, Bezeichnung, Hersteller, EAN,
    Vertriebspreis, Lagerkennzeichen, Kategorie_ID
)
SELECT CAST(r.id AS UNSIGNED), TRIM(r.art_nr), TRIM(r.art_titel),
       TRIM(r.art_hersteller), NULLIF(NULLIF(TRIM(r.art_ean), ''), 'NULL'),
       CAST(TRIM(r.vertrieb_preis) AS DECIMAL(12,2)),
       CAST(TRIM(r.vertrieb_lager) AS DECIMAL(3,2)), k.Kategorie_ID
FROM Tag05_SK_Rohartikel AS r
JOIN Tag05_SK_Kategorie AS k ON k.Bezeichnung = TRIM(r.art_gruppe1)
WHERE NOT EXISTS (
    SELECT 1 FROM Tag05_SK_Artikel AS a
    WHERE a.Artikel_ID = CAST(r.id AS UNSIGNED)
);

-- Erste Übernahme: 7.542 neue Artikel. Wiederholung: 0.
SELECT ROW_COUNT() AS Neue_Artikel;
COMMIT;

-- Soll: 101 Kategorien, 7.542 Artikel, 79 fehlende EAN.
SELECT COUNT(*) AS Kategorien FROM Tag05_SK_Kategorie;
SELECT COUNT(*) AS Artikel, COUNT(*) - COUNT(EAN) AS Fehlende_EAN
FROM Tag05_SK_Artikel;

-- Soll: 0. Die Rohartikel bleiben für diese Vollständigkeitsprüfung erhalten.
SELECT COUNT(*) AS Rohartikel_ohne_Uebernahme
FROM Tag05_SK_Rohartikel AS r
WHERE NOT EXISTS (
    SELECT 1 FROM Tag05_SK_Artikel AS a
    WHERE a.Artikel_ID = CAST(r.id AS UNSIGNED)
);

-- D. Optionale Maße je Artikel ergänzen und mit LEFT JOIN anzeigen.

-- Artikel_ID ist Primärschlüssel und Fremdschlüssel. Je Artikel ist damit
-- höchstens eine Zeile mit Maßen möglich. Ein unbekanntes Maß bleibt NULL.
CREATE TABLE IF NOT EXISTS Tag05_SK_Artikelmasse (
    Artikel_ID INT UNSIGNED PRIMARY KEY,
    Hoehe_mm DECIMAL(8,2),
    Breite_mm DECIMAL(8,2),
    Tiefe_mm DECIMAL(8,2),
    Datenquelle VARCHAR(80) NOT NULL,
    CONSTRAINT fk_tag05_sk_masse_artikel FOREIGN KEY (Artikel_ID)
        REFERENCES Tag05_SK_Artikel (Artikel_ID),
    CHECK (Hoehe_mm IS NULL OR Hoehe_mm > 0),
    CHECK (Breite_mm IS NULL OR Breite_mm > 0),
    CHECK (Tiefe_mm IS NULL OR Tiefe_mm > 0),
    CHECK (Hoehe_mm IS NOT NULL OR Breite_mm IS NOT NULL OR Tiefe_mm IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Die CSV hat für Maße keine eigenen Spalten. Nur bei diesen drei Artikeln
-- lesen wir die ausdrücklich als Produktmaße bezeichneten Werte aus dem
-- Beschreibungstext ab. Verpackungsmaße sind eine andere Information.
SELECT art_nr, art_beschreibung
FROM Tag05_SK_Rohartikel
WHERE art_nr IN ('15136749', '15139438', '15162831')
ORDER BY art_nr;

-- Die Werte sind manuell übertragen. Aus dem Dezimalkomma im Beschreibungstext
-- wird beim Eintragen ein Dezimalpunkt. Der JOIN findet die passende Artikel-ID.
INSERT INTO Tag05_SK_Artikelmasse (Artikel_ID, Hoehe_mm, Breite_mm, Tiefe_mm, Datenquelle)
SELECT a.Artikel_ID, m.Hoehe_mm, m.Breite_mm, m.Tiefe_mm,
       'CSV-Artikelbeschreibung, manuell übertragen'
FROM (
    SELECT '15136749' AS Artikelnummer, 132.00 AS Hoehe_mm,
           102.00 AS Breite_mm, 38.00 AS Tiefe_mm
    UNION ALL
    SELECT '15139438', 86.30, 55.60, 14.30
    UNION ALL
    SELECT '15162831', 34.00, 216.00, 115.00
) AS m
JOIN Tag05_SK_Artikel AS a ON a.Artikelnummer = m.Artikelnummer
WHERE NOT EXISTS (
    SELECT 1 FROM Tag05_SK_Artikelmasse AS bisher
    WHERE bisher.Artikel_ID = a.Artikel_ID
);

-- Erste Übernahme: 3 neue Maßzeilen. Wiederholung: 0.
SELECT ROW_COUNT() AS Neue_Masszeilen;

-- LEFT JOIN erhält auch Artikel, zu denen noch keine Maße erfasst sind.
SELECT a.Artikel_ID, a.Artikelnummer, a.Bezeichnung, k.Bezeichnung AS Kategorie,
       m.Hoehe_mm, m.Breite_mm, m.Tiefe_mm, m.Datenquelle
FROM Tag05_SK_Artikel AS a
JOIN Tag05_SK_Kategorie AS k ON k.Kategorie_ID = a.Kategorie_ID
LEFT JOIN Tag05_SK_Artikelmasse AS m ON m.Artikel_ID = a.Artikel_ID
WHERE a.Artikelnummer IN ('15136749', '15139438', '15162831', '15102137')
ORDER BY m.Artikel_ID IS NULL, a.Artikelnummer;

-- Soll: 3 Artikel mit erfassten Maßen und 7.539 Artikel ohne erfasste Maße.
SELECT COUNT(m.Artikel_ID) AS Mit_Massen,
       COUNT(*) - COUNT(m.Artikel_ID) AS Ohne_Masse
FROM Tag05_SK_Artikel AS a
LEFT JOIN Tag05_SK_Artikelmasse AS m ON m.Artikel_ID = a.Artikel_ID;

-- E. Unterabfrage auf dem aufbereiteten Modell anwenden.

-- Für jeden Artikel den Durchschnitt seiner eigenen Kategorie bestimmen.
-- Die Beziehung läuft über Kategorie_ID. LIMIT kürzt nur die Anzeige.
SELECT a.Artikelnummer, a.Bezeichnung, a.Vertriebspreis, k.Bezeichnung AS Kategorie
FROM Tag05_SK_Artikel AS a
JOIN Tag05_SK_Kategorie AS k ON k.Kategorie_ID = a.Kategorie_ID
WHERE a.Vertriebspreis > (
    SELECT AVG(v.Vertriebspreis) FROM Tag05_SK_Artikel AS v
    WHERE v.Kategorie_ID = a.Kategorie_ID
)
ORDER BY k.Bezeichnung, a.Vertriebspreis DESC, a.Artikel_ID
LIMIT 20;

-- Quellen: Kursdatei stamm_siewertkau.csv und KI-gestützte SQL-Aufbereitung.
