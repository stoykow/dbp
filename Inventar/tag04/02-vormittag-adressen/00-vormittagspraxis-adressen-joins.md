---
lang: de-DE
title: "JOINs und Auswertungen im Adressbestand"
subtitle: "Tag 04, geführte SQL-Praxis für den Service Desk"
module: "Datenbanken und Programmieren"
toc: true
---

# Adressen und Telefonkontakte auswerten

Der Service Desk pflegt eine fiktive Kontaktliste. Eine Person kann mehrere Adressen und Telefonnummern haben. Die Gruppe prüft, welche Kontakte vollständig sind und wo Rückfragen nötig sind.

## Start in phpMyAdmin

1. Öffne für den Stack `dbp-aggregatfunktionen` [phpMyAdmin auf Port 8113](http://dbp-docker.local:8113/). Im Standardstack `dbp` verwendest du [Port 8112](http://dbp-docker.local:8112/) oder die zugewiesene Kursadresse. Melde dich mit deinem Übungskonto an. Der Standardbenutzer heißt `docker`.
2. Lade [01-adressen-startbestand.sql](01-adressen-startbestand.sql) auf GitHub über **Download raw file** herunter. Wähle in phpMyAdmin die Datenbank **dbp** und importiere die Datei im Format SQL mit UTF-8. Bei einem gemeinsamen Stack importiert die Lernbegleitung einmal.
3. Öffne **SQL**. Prüfe, ob `dbp` ausgewählt ist und die sechs Tabellen da sind.

```sql
-- Prüft Datenbank und Tabellen des Adressbestands.
SELECT DATABASE();
SHOW TABLES LIKE 'adr_%';

-- Erwartet im frischen Übungsbestand: 63, 63 und 7.
SELECT
    (SELECT COUNT(*) FROM adr_personen) AS Personen,
    (SELECT COUNT(*) FROM adr_adressen) AS Adressen,
    (SELECT COUNT(*) FROM adr_telefonnummern) AS Telefonnummern;
```

Der vollständige Startbestand enthält 63 Personen, 63 Adressen, sieben Telefonnummern, 14 Städte, fünf Länder und zwei Telefontypen. Der Import ergänzt fehlende IDs. Wenn du bereits mit diesen Tabellen gearbeitet hast, können zusätzliche oder geänderte Daten enthalten sein.

## Gemeinsame Demo: zwei Schlüssel verbinden

```sql
-- Eine Adresse gehört über PersonFK zu genau dem gezeigten Personendatensatz.
SELECT p.PersonPK, p.Name, a.Strasse, a.Nr
FROM adr_personen AS p
INNER JOIN adr_adressen AS a ON a.PersonFK = p.PersonPK
WHERE p.PersonPK = 1
ORDER BY a.AdressePK;
```

Erwartet sind zwei Zeilen für den Kontakt **Person 01** mit der ID 1. Lies `ON` als Zuordnungsregel und `WHERE` als Filter. Entferne danach den Filter und erkläre, weshalb ein `INNER JOIN` 63 Adresszeilen liefern kann, obwohl eine der 63 Personen keine Adresse hat. Vergleiche das mit einem `CROSS JOIN`. Bei drei Personen und zwei Telefontypen hätte seine Ausgabe sechs Kombinationen.

## Mehrere Tabellen verbinden

```sql
-- Der Pfad führt von der Person über Adresse und Stadt bis zum Land.
SELECT p.PersonPK, p.Name, a.Strasse, a.Nr, s.Stadt, l.LandLang
FROM adr_personen AS p
JOIN adr_adressen AS a ON a.PersonFK = p.PersonPK
JOIN adr_staedte AS s ON s.StadtPK = a.StadtFK
JOIN adr_laender AS l ON l.LandPK = s.LandFK
WHERE l.LandKurz = 'BG'
ORDER BY p.PersonPK;
```

1. Markiere für jede Verbindung Primär- und Fremdschlüssel.
2. Erwarte im Startbestand sieben Adressen für Bulgarien. Wechsle den Filter auf `PL` und vergleiche die Liste.
3. Ersetze den Länderfilter durch eine Filterung nach einer Stadt. Verwende die Schreibweise, die du im Datenbestand vorfindest.

## Fehlende Zuordnungen mit LEFT JOIN finden

```sql
-- LEFT JOIN erhält jede Person. Fehlende Adressen ergeben NULL.
SELECT p.PersonPK, p.Name, a.AdressePK
FROM adr_personen AS p
LEFT JOIN adr_adressen AS a ON a.PersonFK = p.PersonPK
WHERE a.AdressePK IS NULL
ORDER BY p.PersonPK;
```

Im Startbestand erscheint der Kontakt **Person 04** mit der ID 4. Suche nach demselben Muster Personen ohne Telefonnummer. Prüfe, warum das Tabellenfeld `TelefonPK` als Test auf einen fehlenden Treffer geeignet ist. Bei einem `RIGHT JOIN` bleibt die rechte Seite erhalten. Für denselben Befund kannst du im Beispiel die Tabellen tauschen und `RIGHT JOIN` setzen.

## Zählen, gruppieren und Gruppen filtern

```sql
-- COUNT(t.TelefonPK) zählt vorhandene Telefonnummern.
-- Die künstliche Ergebniszeile eines LEFT JOIN ohne Treffer zählt nicht mit.
SELECT p.PersonPK, p.Name, COUNT(t.TelefonPK) AS Telefonanzahl
FROM adr_personen AS p
LEFT JOIN adr_telefonnummern AS t ON t.PersonFK = p.PersonPK
GROUP BY p.PersonPK, p.Name
ORDER BY Telefonanzahl DESC, p.PersonPK;
```

1. Prüfe die ersten drei Ergebnisse. Im Startbestand haben sie **3, 2 und 2** Telefonnummern.
2. Ergänze vor `ORDER BY` die Zeile `HAVING COUNT(t.TelefonPK) >= 2`. Erkläre, weshalb hier eine Bedingung für die ganze Gruppe geprüft wird.
3. Vergleiche `COUNT(*)` mit `COUNT(t.TelefonPK)` für Person 4 ohne Telefonnummer. Welche Zählung passt zur Kontaktliste?
4. Verbinde die Telefonnummern mit `adr_telefontypen` und zähle je Typ. Im Startbestand gibt es viermal Festnetz und dreimal Mobil.

## SUM, AVG, MIN und MAX auf eine Kennzahl anwenden

Telefonnummern sind Textwerte. Für die Rechnung verwenden wir die **Anzahl der Nummern je Person** als Zahlenwert.

```sql
-- Innen entsteht eine Zeile je Person, außen eine Gesamtauswertung.
SELECT
    SUM(k.Telefonanzahl) AS Nummern_gesamt,
    ROUND(AVG(k.Telefonanzahl), 2) AS Durchschnitt_je_Person,
    MIN(k.Telefonanzahl) AS Minimum,
    MAX(k.Telefonanzahl) AS Maximum
FROM (
    SELECT p.PersonPK, COUNT(t.TelefonPK) AS Telefonanzahl
    FROM adr_personen AS p
    LEFT JOIN adr_telefonnummern AS t ON t.PersonFK = p.PersonPK
    GROUP BY p.PersonPK
) AS k;
```

Im Startbestand ergibt das **7, 0,11, 0 und 3**. Weil der `LEFT JOIN` Personen ohne Nummer erhält, gehen sie mit 0 in den Durchschnitt ein. Erkläre, wie sich der Durchschnitt ändert, wenn nur die drei Personen mit Telefonnummern berücksichtigt werden.

## Stolperfalle bei zwei 1:n-Verbindungen

Der Kontakt **Person 01** hat zwei Adressen und drei Telefonnummern. Verbinde testweise beide Tabellen gleichzeitig mit `adr_personen` und filtere die Person 1. Das Ergebnis enthält sechs Kombinationen. Soll eine Abfrage Adressen und Nummern zählen, verwende jeweils `COUNT(DISTINCT ...PK)` oder zähle die beiden Tabellen getrennt. Nenne vor der Ausführung die Sollwerte **2 und 3**.

## Quellen und Hilfsmittel

- [Fiktiver Adress-Startbestand](01-adressen-startbestand.sql) für die Übungen zu JOINs und Aggregatfunktionen an Tag 4.
- KI-Hinweis. Aufbereitung des Startskripts, der SQL-Beispiele und des Praxisblatts mit KI-Unterstützung.
