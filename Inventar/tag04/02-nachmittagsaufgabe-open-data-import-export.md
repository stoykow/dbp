---
lang: de-DE
title: "Eine externe Inventarliste prüfen und exportieren"
subtitle: "Praxisauftrag für Tag 4"
module: "Datenbanken und Programmieren"
toc: false
---

# Eine externe Inventarliste prüfen und exportieren

## Auftrag

Eine Zweigstelle liefert eine [CSV-Datei](../Dateien/03-inventar-extern.csv). Du sollst die Daten prüfen und einen freigegebenen Auswahlbericht erstellen. Alle CSV-Daten sind fiktiv.

## 1. Öffentliche Datenquelle dokumentieren

Rufe den aktuellen Pegelwert für Bonn ab. Halte Anbieter, Abrufzeit, Messzeit, Einheit und Nutzungsbedingungen fest. Die Maßeinheit gehört zur Zeitreihe `W` und steht in deren Metadaten. [Pegelwert für Bonn](https://pegelonline.wsv.de/webservices/rest-api/v2/stations/593647aa-9fea-43ec-a7d6-6476a76ae868/W/currentmeasurement.json) · [Metadaten der Zeitreihe](https://pegelonline.wsv.de/webservices/rest-api/v2/stations/593647aa-9fea-43ec-a7d6-6476a76ae868/W.json) · [Information zur Lizenz](https://pegelonline.wsv.de/webservice/ueberblick)

Bei fehlendem Netzzugang arbeite mit der lokalen Antwort und kennzeichne sie als Übungsdaten. Der Wert steht im Beispiel für Zentimeter. [Synthetische Übungsantwort](../Dateien/03-pegel-uebungsantwort.json)

## 2. CSV in die Importtabelle laden

Lege in `dbp` die Importtabelle an. Die Spalten für die gelieferten Inhalte erlauben leere Werte.

```sql
CREATE TABLE IF NOT EXISTS import_geraet (
    zeile INT PRIMARY KEY,
    inventarnummer VARCHAR(20),
    bezeichnung VARCHAR(100),
    standort VARCHAR(80)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

1. Öffne die **Tabelle** `import_geraet` in phpMyAdmin und wähle **Importieren**. Prüfe zuerst mit `SELECT COUNT(*) FROM import_geraet;`, ob diese Tabelle leer ist. Für eine Wiederholung nutze einen frischen Übungsstand oder leere mit der Lernbegleitung ausschließlich die eigene Importtabelle.
2. Wähle die CSV-Datei, Format **CSV**, Zeichensatz UTF-8, Spaltentrenner `;` und Kopfzeile mit Spaltennamen. Das standardmäßige Anführungszeichen `"` kannst du beibehalten.
3. Zähle nach dem Import die Zeilen. Öffne die Inhalte und prüfe, ob die Umlaute in „Büro Nord“ und „Außenlager“ erscheinen.

## 3. Zeilen prüfen, freigeben und exportieren

1. Finde leere Inventarnummern mit `NULLIF(TRIM(inventarnummer), '') IS NULL`. Prüfe Dubletten mit `GROUP BY inventarnummer HAVING COUNT(*) > 1`.
2. Nutze einen `LEFT JOIN` auf `standort.name`. Finde gelieferte Standortnamen, die im Inventar fehlen, über `WHERE s.id IS NULL`.
3. Wähle die fachlich gültigen Zeilen aus. Bei gleicher Inventarnummer und denselben übrigen Werten bleibt in dieser Datei die erste Zeile. Halte für jede ausgeschlossene Zeile den Grund fest.
4. Führe die freigegebene Auswahl als SELECT aus und nutze **Exportieren** unter dem Abfrageergebnis. Wähle CSV und öffne die exportierte Datei zur Kontrolle. Die Stammtabelle `geraet` bleibt für diesen Auftrag im bisherigen Datenstand.

Schreibhilfe für die Auswahl. Die Menge der doppelten Zeilennummern ermittelst du aus Schritt 1.

```sql
SELECT i.inventarnummer, i.bezeichnung, s.id AS standort_id
FROM import_geraet AS i
JOIN standort AS s ON s.name = i.standort
WHERE NULLIF(TRIM(i.inventarnummer), '') IS NOT NULL
-- Ergänze hier den Ausschluss der doppelten Zeile.
ORDER BY i.zeile;
```

## Kontrolle und Abgabe

Erwartet werden sechs Rohzeilen und drei freigegebene Zeilen. Gib die Ergebnis-CSV, die SQL-Auswahl und ein kurzes Importprotokoll ab. Das Protokoll enthält Quelle, Zeichensatz, Trennzeichen, Zeilenzahlen und Gründe für die drei zurückgestellten Zeilen.

## Vertiefung

Erkläre, welche Informationen ein CSV-Export gegenüber einem SQL-Export mit Struktur verliert. Nenne eine konkrete Kontrollabfrage für einen Wiederherstellungstest.

## Quellen und Hilfsmittel

- [DBP-Inventar für das Unterrichtslabor](../README.md).
- [PEGELONLINE REST-API](https://pegelonline.wsv.de/webservice/dokuRestapi) und [phpMyAdmin-Dokumentation zum Import und Export](https://docs.phpmyadmin.net/en/release_5_2_0/import_export.html).
- KI-gestützte Erstellung und didaktische Anpassung für DBP.
