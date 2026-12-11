---
lang: de-DE
title: "Unterabfragen mit Siewert-Kau in phpMyAdmin"
subtitle: "Tag 05, geführte Vormittagspraxis"
module: "Datenbanken und Programmieren"
toc: true
---

# Unterabfragen mit Siewert-Kau in phpMyAdmin

Für eine IT-Beschaffung soll das Team Auffälligkeiten im Artikelkatalog prüfen. Ihr nehmt Artikel in die Prüfliste auf, wenn ihr Vertriebspreis über dem Durchschnitt ihrer eigenen Warengruppe liegt und das Lagerkennzeichen `1` ist. Im Unterricht entwickelt ihr die Abfrage gemeinsam. Die Prüfliste ist eine Arbeitsgrundlage für die Beschaffung. Ob ein Artikel tatsächlich zu teuer ist, muss das Team fachlich bewerten.

Den direkten Import der Original-CSV und die Übernahme in Kategorien, Artikel und Maße findet ihr im [Praxisblatt zum Rohimport](02-siewertkau-rohdaten-normalisieren.md). Für die folgenden Preisabfragen verwendet ihr den vorbereiteten Katalog `Tag05_Artikelkatalog`.

## 1. phpMyAdmin öffnen und den vorbereiteten Katalog laden

1. Öffne [phpMyAdmin im DBP-Labor](http://dbp-docker.local:8112/) oder die zugewiesene Kursadresse. Melde dich mit deinem Kurskonto an.
2. Wähle links `dbp` und öffne **SQL**. Prüfe mit `SELECT DATABASE(), VERSION();`, ob du auf der vorgesehenen Datenbank arbeitest.
3. Falls `Tag05_Artikelkatalog` noch fehlt, wähle auf Ebene der Datenbank `dbp` **Importieren**. Lade [02-siewertkau-katalog.sql](02-siewertkau-katalog.sql) mit dem Format **SQL** und UTF-8 hoch. In einer gemeinsamen Instanz importiert die Lernbegleitung zentral.
4. Wechsle zurück zu **SQL** und führe die Kontrollabfragen aus. Kopiere bei den weiteren Übungen jeweils den benötigten SQL-Block in das Eingabefeld.

```sql
-- Prüft den Katalogimport und die Anzahl der Warengruppen.
SELECT COUNT(*) AS Artikel,
       COUNT(DISTINCT Hersteller) AS Hersteller,
       COUNT(DISTINCT Warengruppe) AS Warengruppen
FROM Tag05_Artikelkatalog;

-- Prüft den Ausgangspunkt des Schreibtests. Eine frische Prüfliste ist leer.
SELECT COUNT(*) AS Bereits_geprueft
FROM Tag05_Katalogpruefung;
```

Erwartet sind **7.542 Artikel**, **126 Hersteller** und **101 Warengruppen**. Die Artikel-ID identifiziert eine Zeile. `Vertriebspreis` stammt aus `vertrieb_preis` der CSV. `Lagerkennzeichen` ist für die Übung ein Filter mit den Werten `0` und `1`.

Ein erneuter Import erhält bestehende Prüfzeilen. Falls die Liste bereits gefüllt ist, miss die zusätzlichen Treffer und lass die vorhandenen Einträge stehen. Auf einer gemeinsamen Instanz führt die Lernbegleitung den Schreibtest vor. Alle Teilnehmenden können die Treffervorschau selbst ausführen.

## 2. Einen Vergleichswert berechnen und verwenden

Welche Artikel kosten mehr als der Durchschnitt des gesamten Sortiments? Führe den ersten `SELECT` separat aus. Setze ihn anschließend in die äußere Abfrage ein.

```sql
-- Die innere Abfrage liefert einen Vergleichswert für das ganze Sortiment.
SELECT AVG(Vertriebspreis) AS Gesamtdurchschnitt
FROM Tag05_Artikelkatalog;

-- Die äußere Abfrage vergleicht jeden Artikel mit diesem Wert.
SELECT p.Artikelnummer, p.Bezeichnung, p.Vertriebspreis
FROM Tag05_Artikelkatalog AS p
WHERE p.Vertriebspreis > (
    SELECT AVG(x.Vertriebspreis) FROM Tag05_Artikelkatalog AS x
)
ORDER BY p.Vertriebspreis DESC, p.Artikel_ID
LIMIT 20;
```

Der Durchschnitt beträgt gerundet **1.736,10**. Der Filter findet **1.210 Artikel**. Für eine vollständige Zählung verwende `COUNT(*)` mit demselben `WHERE` und ohne `ORDER BY` oder `LIMIT`. Ändere danach `>` in `=` und `AVG` in `MAX`. Überlege, wie viele Zeilen die äußere Abfrage bei einem Gleichstand ausgeben würde.

## 3. Eine Liste von Warengruppen verwenden

In welchen Warengruppen kommt mindestens ein Artikel mit Kennzeichen `0` vor? Zeige alle Artikel dieser Warengruppen und prüfe, ob in der Ausgabe auch Artikel mit Kennzeichen `1` stehen können.

```sql
-- Innen entsteht eine Liste von Warengruppen.
SELECT DISTINCT Warengruppe
FROM Tag05_Artikelkatalog
WHERE Lagerkennzeichen = 0;

-- Außen prüft IN die Warengruppe des Artikels.
SELECT p.Artikelnummer, p.Warengruppe, p.Lagerkennzeichen
FROM Tag05_Artikelkatalog AS p
WHERE p.Warengruppe IN (
    SELECT x.Warengruppe
    FROM Tag05_Artikelkatalog AS x
    WHERE x.Lagerkennzeichen = 0
)
ORDER BY p.Warengruppe, p.Lagerkennzeichen, p.Artikel_ID
LIMIT 20;
```

Formuliere denselben Test mit `EXISTS`. Verknüpfe innen `x.Warengruppe` mit `p.Warengruppe`. Mit `NOT EXISTS` erhältst du Artikel aus Warengruppen, in denen das Kennzeichen `0` fehlt.

## 4. Den Durchschnitt der eigenen Warengruppe verwenden

Ein Router und ein Kabel haben unterschiedliche Preisniveaus. Der folgende Vergleich verwendet für jeden Artikel den Durchschnitt seiner eigenen Warengruppe.

```sql
-- Der Bezug auf p.Warengruppe macht die Unterabfrage korreliert.
SELECT p.Artikelnummer, p.Warengruppe, p.Vertriebspreis
FROM Tag05_Artikelkatalog AS p
WHERE p.Vertriebspreis > (
    SELECT AVG(x.Vertriebspreis)
    FROM Tag05_Artikelkatalog AS x
    WHERE x.Warengruppe = p.Warengruppe
)
ORDER BY p.Warengruppe, p.Vertriebspreis DESC, p.Artikel_ID
LIMIT 20;
```

Insgesamt liefern diese Kriterien **2.240 Artikel**. Erkläre, wofür `x.Warengruppe = p.Warengruppe` gebraucht wird. Ersetze den Ausdruck zum Test mit einem konkreten Warengruppennamen aus der Ausgabe und führe nur den inneren `SELECT` aus.

## 5. Die Treffer prüfen und in die Prüfliste übernehmen

Führe zunächst nur den Abschnitt `SELECT` bis zum Ende des `WHERE` aus. Damit siehst du die IDs, die das `INSERT` übernehmen würde. Die vollständige Vorschau in einer frischen Prüfliste enthält **2.239 Artikel**. Der Lagerfilter schließt einen weiteren überdurchschnittlich teuren Artikel aus.

Sende für die Vorführung den gesamten SQL-Block von `START TRANSACTION` bis `ROLLBACK` über **SQL** in einem Aufruf. So laufen alle Befehle in derselben Serververbindung. `ROLLBACK` stellt den Ausgangsstand der Prüfliste wieder her.

```sql
-- Startet den Schreibtest in derselben Verbindung wie die späteren Prüfungen.
START TRANSACTION;

-- SELECT liefert die Artikel-ID und den Text für die beiden Zielspalten.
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
      -- Die Artikel-ID fehlt noch in der Prüfliste.
      SELECT 1 FROM Tag05_Katalogpruefung AS k
      WHERE k.Artikel_ID = p.Artikel_ID
  );

-- Direkt nach dem INSERT zählt ROW_COUNT() die neuen Zeilen.
SELECT ROW_COUNT() AS Neu_aufgenommen;

-- Verknüpft die gespeicherten IDs mit den lesbaren Katalogdaten.
SELECT p.Artikelnummer, p.Hersteller, p.Warengruppe,
       p.Vertriebspreis, k.Auswahlgrund
FROM Tag05_Katalogpruefung AS k
JOIN Tag05_Artikelkatalog AS p ON p.Artikel_ID = k.Artikel_ID
ORDER BY p.Warengruppe, p.Vertriebspreis DESC, p.Artikel_ID
LIMIT 10;

-- Nimmt die neu eingefügten Übungszeilen zurück.
ROLLBACK;
```

Für den Wiederholungstest kopiere den `INSERT` und die zugehörige `ROW_COUNT()`-Abfrage ein zweites Mal vor `ROLLBACK` in den Block. Sende den ergänzten Block wieder in **einem** Aufruf. Die zweite `ROW_COUNT()`-Abfrage meldet **0 neue Zeilen**. Kontrolliere danach mit `SELECT COUNT(*) FROM Tag05_Katalogpruefung;`, ob die Anzahl wieder dem Ausgangswert entspricht.

## Quellen und Hilfsmittel

- [Bereitgestellter Siewert-Kau-Artikelstamm](assets/stamm_siewertkau.csv).
- KI-Hinweis. Das Praxisblatt und die SQL-Beispiele wurden mit KI-Unterstützung aufbereitet.
