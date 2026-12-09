---
lang: de-DE
title: "Service Desk"
subtitle: "Nachmittagsaufgabe für Tag 03"
module: "Datenbanken und Programmieren"
toc: true
---

# Einsatzliste für den Service Desk

Die Frühschicht hat sechs Wartungsfälle erfasst. Du prüfst die Liste, pflegst einen eigenen Fall und legst einen kleinen Bestand an Ersatzteilen an. Am Ende übergibst du SQL und nachvollziehbare Ergebnisse.

| Arbeitsphase | Dauer | Ergebnis |
| --- | ---: | --- |
| Geführte Vormittagspraxis nachholen | 45 Min. | Startbestand prüfen, SQL-Befehle beobachten |
| Datenmodell und Normalformen wiederholen | 35 Min. | Verbessertes Bestellmodell mit Schlüsseln |
| Wartungsfälle filtern | 35 Min. | SQL-Abfragen und Trefferlisten |
| Einen Wartungsfall erfassen und ändern | 35 Min. | Prüfprotokoll für INSERT, UPDATE und DELETE |
| Pause | 15 Min. | |
| Ersatzteile modellieren und erfassen | 60 Min. | Zwei verbundene Tabellen |
| ROLLBACK und COMMIT erproben | 45 Min. | Vorher-, Zwischen- und Endstand |
| Übergabe vorbereiten | 30 Min. | Dokumentation und SQL-Datei |

## Geführter Einstieg aus dem Vormittag

Bearbeite diese Aufgabe zuerst. Sie führt dich durch die Vormittagspraxis vom Import bis zur ersten Transaktion.

1. Öffne [phpMyAdmin](http://dbp-docker.local:8112/) auf der DBP-Docker-VM oder die zugewiesene Kursadresse. Melde dich mit Benutzer `docker` an. [DBP-Zugangsdaten](https://github.com/stoykow/dbp/blob/main/zugangsdaten.md)
2. Wähle links die vorhandene Datenbank **dbp**.
3. Wenn `Tag03_Wartungsfall` fehlt, lade [01-wartungsfaelle.sql](https://github.com/stoykow/dbp/blob/main/Inventar/tag03/01-wartungsfaelle.sql) auf GitHub über das Download-Symbol herunter. Importiere die Datei in phpMyAdmin über **Importieren**.
4. Lege eine Datei `tag03-service-desk.sql` für deine Abfragen an. Formuliere über jedem Block kurz die Frage, die du damit beantwortest.

Die Namen der Übungstabellen beginnen mit `Tag03_`. Die Buchtabellen aus Tag 02 dienen als lesender Vergleich. Wenn ihr eine Instanz teilt, stimmt die Schreibübungen ab und verwendet jeweils eigene Testzeilen.

### Bestand und Filter prüfen

Klicke in **dbp** auf **SQL**. Führe diesen Block aus und notiere, welche IDs zu offenen und zugleich kritischen Fällen gehören. Zeilen mit `-- ` sind Kommentare. Du kannst sie mitkopieren. MariaDB ignoriert sie bei der Ausführung.

```sql
-- Prüft, welche Datenbank für diese Verbindung ausgewählt ist.
SELECT DATABASE() AS Datenbank;

-- Zeigt den Startbestand mit den drei Wahrheitswerten je Fall.
SELECT Fall_ID, Hostname, Standort, Offen, Kritisch, Backup_Alarm
FROM Tag03_Wartungsfall
ORDER BY Fall_ID;

-- AND verlangt beide Merkmale zugleich.
SELECT Fall_ID, Hostname
FROM Tag03_Wartungsfall
WHERE Offen = 1 AND Kritisch = 1
ORDER BY Fall_ID;
```

Der Startbestand umfasst sechs Fälle. Der letzte `SELECT` liefert darin die IDs **1 und 2**. In den Wahrheitswert-Spalten steht `1` für wahr und `0` für falsch.

### Eine Ticketspalte ergänzen

Führe die drei Anweisungen im SQL-Reiter aus. `ALTER TABLE` ändert die **Struktur** der Tabelle. Wir führen es vor der Transaktionsübung aus, weil MariaDB eine offene Transaktion bei diesem DDL-Befehl automatisch bestätigen kann.

```sql
-- Liest die aktuelle Tabellendefinition und ihre Pflichtfelder.
SHOW CREATE TABLE Tag03_Wartungsfall;

-- Ergänzt die optionale Spalte, sofern sie noch fehlt.
ALTER TABLE Tag03_Wartungsfall
    ADD COLUMN IF NOT EXISTS Ticketnummer VARCHAR(30);

-- Kontrolliert Name, Datentyp und NULL-Eigenschaft der neuen Spalte.
SHOW COLUMNS FROM Tag03_Wartungsfall LIKE 'Ticketnummer';
```

### Einen Testfall erfassen, ändern und aufräumen

Sende den **ganzen folgenden SQL-Block in einem Aufruf**. MariaDB vergibt eine ID für den Testfall. `@probe_id` merkt sie sich in dieser Verbindung.

`START TRANSACTION` eröffnet den Versuch. Das `UPDATE` danach ändert den Testfall zunächst nur in der offenen Transaktion. Wir verwenden `ROLLBACK`, weil wir die Änderung an `Kritisch` **auf Probe** machen. Der Testfall wurde vor dem Start angelegt und bleibt nach der Rücknahme erhalten. Das abschließende `DELETE` räumt ihn auf.

```sql
-- Legt den Testfall vor dem Beginn der Transaktion an.
INSERT INTO Tag03_Wartungsfall
    (Hostname, Standort, Kategorie, Offen,
     Kritisch, Backup_Alarm, Erfasst_am, Ticketnummer)
VALUES
    ('demo-einstieg', 'Berlin', 'Support', 1, 0, 0,
     CURRENT_DATE(), 'T03-EINSTIEG');

-- Speichert die automatisch vergebene ID aus dem INSERT.
SET @probe_id = LAST_INSERT_ID();

-- Ausgangswert des Testfalls. Erwartet ist Kritisch = 0.
SELECT Fall_ID, Kritisch FROM Tag03_Wartungsfall WHERE Fall_ID = @probe_id;

-- Ab hier gehören die Änderungen zum Versuch.
START TRANSACTION;
UPDATE Tag03_Wartungsfall SET Kritisch = 1 WHERE Fall_ID = @probe_id;
-- In dieser Verbindung sehen wir den Zwischenstand 1.
SELECT Fall_ID, Kritisch FROM Tag03_Wartungsfall WHERE Fall_ID = @probe_id;
-- Beendet den Versuch und nimmt das UPDATE zurück.
ROLLBACK;
-- Nach der Rücknahme ist Kritisch wieder 0.
SELECT Fall_ID, Kritisch FROM Tag03_Wartungsfall WHERE Fall_ID = @probe_id;

-- Löscht den Testfall nach der Rücknahme. Die letzte Abfrage bleibt leer.
DELETE FROM Tag03_Wartungsfall WHERE Fall_ID = @probe_id;
SELECT Fall_ID FROM Tag03_Wartungsfall WHERE Fall_ID = @probe_id;
```

**Kontrollpunkt.** Bei den ersten drei Abfragen zum Testfall steht für `Kritisch` nacheinander **0, 1, 0**. Die letzte Abfrage liefert keine Zeile. Notiere, welcher Befehl die Änderung zurücknimmt und welcher Befehl den Testfall entfernt.

## Datenmodell und Normalformen wiederholen

Der Service Desk bekommt eine Liste für die Ersatzteilbeschaffung. In der Zeile für Bestellung 1001 stehen zwei verschiedene Artikel in einer Zelle.

| Bestellung | Kostenstelle | Name der Kostenstelle | Artikel und Menge |
| --- | --- | --- | --- |
| 1001 | KS10 | IT-Betrieb | SFP-Modul (2), Patchkabel (5) |
| 1002 | KS20 | Service Desk | Patchkabel (3) |

- Bringe die Liste in die **1NF**. Verwende je Artikel und Menge eine eigene Positionszeile. Vergib Artikeln feste Kürzel.
- Gehe davon aus, dass ein Artikel je Bestellung höchstens einmal als Position vorkommt. Trage den zusammengesetzten Schlüssel ein und markiere, von welchem Teil des Schlüssels die Kostenstelle abhängt.
- Entwirf Tabellen für Bestellung, Bestellposition, Artikel und Kostenstelle. Kennzeichne Primär- und Fremdschlüssel.
- Erkläre, was sich beim Umbenennen der Kostenstelle ändern muss. Vergleiche mit der Tabelle `Verlag` aus Tag 02.
- Wenn der Buchkatalog vorhanden ist, führe `SHOW CREATE TABLE Buch;` aus. Benenne den Primärschlüssel und die beiden Fremdschlüssel.

## Wartungsfälle filtern

Schreibe jeweils eine Abfrage mit `Fall_ID` und `Hostname` in der Ausgabe. Sortiere nach `Fall_ID`.

1. Übernimm die Abfrage für offene, kritische Fälle aus dem geführten Einstieg.
2. Zeige kritische Fälle und Fälle mit Backup-Alarm in derselben Ausgabe. Ein Fall mit beiden Merkmalen gehört ebenfalls hinein.
3. Gib Fälle aus, bei denen genau eines der beiden Merkmale zutrifft. Verwende `XOR`. Vergleiche mit der OR-Ausgabe und begründe die Differenz.
4. Zeige mit `NOT` die geschlossenen Fälle.
5. Zeige offene Fälle in Berlin oder Hamburg. Stelle mit Klammern sicher, dass `Offen = 1` für beide Standorte gilt.
6. Entferne die Klammern bei der fünften Abfrage. Erkläre den zusätzlichen Datensatz und korrigiere die Abfrage.

**Transfer:** Schreibe die XOR-Abfrage ein zweites Mal mit `AND`, `OR` und `NOT`. Vergleiche die Trefferlisten.

## Einen eigenen Wartungsfall bearbeiten

1. Prüfe mit `SHOW CREATE TABLE Tag03_Wartungsfall;`, welche Spalten Pflicht sind. Verwende die Ticketspalte aus dem geführten Einstieg.
2. Erfasse einen neuen Wartungsfall für ein Gerät deiner Wahl. Wähle einen eigenen Hostnamen. Lasse `Fall_ID` beim Schreiben weg und lies die vergebene ID anschließend anhand deines Hostnamens ab.
3. Zeige die Zielzeile per `SELECT`. Ändere nur sie, indem du die Ticketnummer einträgst und bei Bedarf `Kritisch` auf 1 setzt.
4. Prüfe die Änderung. Erfasse danach einen zweiten, eindeutig benannten Testfall und lösche nur diesen wieder. Zeige per `SELECT`, dass er entfernt ist. Belasse deinen ersten Fall für die Transaktionsübung.
5. Ordne `ALTER TABLE`, `INSERT`, `UPDATE`, `DELETE` und `SELECT` in der Abgabe den Kategorien DDL, DML oder DQL zu.

## Zwei Tabellen für die Ersatzteilplanung anlegen

Lege in **dbp** die Tabellen `Tag03_Hersteller` und `Tag03_Ersatzteil` an. Damit lässt sich der Bestand je Hersteller abfragen.

| Tabelle | Spalten |
| --- | --- |
| `Tag03_Hersteller` | `Hersteller_ID` als automatische INT-ID und Primärschlüssel, `Name` als VARCHAR(100) |
| `Tag03_Ersatzteil` | `Ersatzteil_ID` als automatische INT-ID und Primärschlüssel, `Hersteller_ID` als INT, `Bezeichnung` als VARCHAR(120), `Preis` als DECIMAL(7,2) und Pflichtwert, `Bestand` als INT und Pflichtwert |

1. Zeichne zwei Rechtecke und die Beziehung. Lies sie in beide Richtungen. Mehrere Ersatzteile dürfen vom selben Hersteller kommen. Jedes Ersatzteil erhält genau einen Hersteller. Lege `Hersteller_ID` deshalb in beiden Tabellen mit kompatiblen Typen an und setze sie in `Tag03_Ersatzteil` auf `NOT NULL`.
2. Erzeuge erst beide Tabellen. Ergänze danach mit `ALTER TABLE ... ADD CONSTRAINT ... FOREIGN KEY ... REFERENCES ...` den Fremdschlüssel.
3. Füge die drei Hersteller ein und lies ihre IDs ab. Nutze die tatsächlichen IDs bei der Datenerfassung.

| Hersteller | Ersatzteil | Preis in EUR | Bestand |
| --- | --- | ---: | ---: |
| Netzwerkstatt | SFP-Modul 1 Gbit | 39,90 | 4 |
| Netzwerkstatt | Patchkabel Cat 6A, 2 m | 6,50 | 12 |
| Serverwerk | ECC-RAM 16 GB | 69,00 | 2 |
| Speicherdienst | SATA-SSD 1 TB | 74,90 | 1 |

4. Verwende in SQL einen Dezimalpunkt bei Preisangaben. Zeige die Teile mit Herstellername per `JOIN`.
5. Gib alle Teile mit Bestand unter 3 aus. Ändere dann den Bestand eines ausgewählten Teils nach einer angenommenen Lieferung. Prüfe den Bestand vor und nach der Änderung.
6. **Vertiefung:** Zeige den Wert des Vorrats je Hersteller. Berechne je Teil `Preis * Bestand` und summiere je Hersteller. Entscheide, ob Hersteller ohne Teile sichtbar sein sollen.

## Änderung auf Probe und Freigabe

Nutze deinen selbst erfassten Wartungsfall aus dem Schreibauftrag und notiere seinen aktuellen Wert in `Offen`. Mit **`START TRANSACTION`** startest du eine Einheit von Änderungen. **`ROLLBACK`** beendet sie und verwirft die Änderungen seit dem Start. Nutze das im ersten Durchlauf, um die Auswirkung zu prüfen. **`COMMIT`** beendet die Transaktion und bestätigt die Änderungen dauerhaft. Nutze es im zweiten Durchlauf, wenn du den neuen Status behalten willst.

Sende in phpMyAdmin jeden Transaktionsblock vollständig. Die folgende Vorlage verwendet beispielhaft ID 90. Setze vor dem Ausführen die ID deines eigenen Falls ein. Wenn der Ausgangswert bereits 0 ist, wähle für den Versuch 1 als neuen Wert.

```sql
-- Ausgangswert für den eigenen Wartungsfall sichern.
SELECT Fall_ID, Offen FROM Tag03_Wartungsfall WHERE Fall_ID = 90;

-- Startet eine Transaktion in dieser Verbindung.
START TRANSACTION;
UPDATE Tag03_Wartungsfall SET Offen = 0 WHERE Fall_ID = 90;
-- Prüft den neuen Status vor dem Abschluss.
SELECT Fall_ID, Offen FROM Tag03_Wartungsfall WHERE Fall_ID = 90;
-- Erster Durchlauf: Änderung zurücknehmen und den Ausgangswert erhalten.
-- Zweiter Durchlauf: hier COMMIT verwenden und den neuen Status speichern.
ROLLBACK;

-- Prüft, welcher Status nach dem Abschluss gespeichert ist.
SELECT Fall_ID, Offen FROM Tag03_Wartungsfall WHERE Fall_ID = 90;
```

- Vergleiche die drei Werte. Bei einem offenen Ausgangsfall siehst du **1, 0, 1**.
- Wiederhole den Block mit `COMMIT` anstelle von `ROLLBACK`. Der Endstand bleibt nach dem Commit beim neuen Wert.
- Begründe, weshalb `ALTER TABLE` vor Beginn des Versuchs ausgeführt wurde.
- **Vertiefung für schnelle Teams.** Skizziere die Transaktion für einen Geräteumzug, der den Standort im Inventar ändert und eine zweite Zeile im Umzugsprotokoll erzeugt. Nenne Kontrollabfragen, die beide Änderungen nach dem Abschluss belegen.

## Ergebnisse übergeben

- Die erwarteten Werte aus dem geführten Einstieg, mit je einem Satz zu `ROLLBACK` und `DELETE`.
- ER-Skizze und Normalformenzuordnung zur Ersatzteilbestellung.
- `tag03-service-desk.sql` mit Filtern, DDL, Änderungen und Kontrollabfragen.
- Kurzes Übergabeprotokoll mit dem Klammerfehler, dem Bestand eines gewählten Ersatzteils sowie den Werten vor, während und nach Rollback und Commit.
- In einem Satz begründen, welche Abfrage du vor einem UPDATE oder DELETE als Kontrolle ausführst.

## Quellen und Hilfsmittel

- Grundlage sind die Unterrichtsthemen zu Normalformen, boolescher Logik und Datenpflege. Den Laboraufbau findest du in der [DBP-Laboranleitung](https://github.com/stoykow/dbp/blob/main/00-anleitung-debian-docker-portainer.md).
- KI-Hinweis. Das Arbeitsblatt und die fiktiven Praxisbeispiele wurden mit KI-Unterstützung aufbereitet.
