---
lang: de-DE
title: "Nachmittagsaufgabe: Ein Buchkatalog für den IT-Betrieb"
subtitle: "Tag 02 · Vom ER-Diagramm zur Abfrage in MariaDB"
module: "Datenbanken und Programmieren"
toc: true
---

# Ein Buchkatalog für den IT-Betrieb

Euer IT-Team pflegt eine kleine Fachbibliothek für den Betrieb. In der Datenbank stehen schon die Bücher **MariaDB** und **Python**. Heute ergänzt du den Katalog um Themen wie Netzwerke, Linux, Backup und Virtualisierung. Danach erfasst du, welche einzelnen Exemplare das Team besitzt und wo sie zu finden sind.

## Arbeitsplan für fünf Stunden

| Arbeitsschritt | Zeit | Ergebnis |
| --- | ---: | --- |
| Vormittag wiederholen | 25 Min. | ER-Diagramm aus dem Kopf und geprüfter Startbestand |
| Sicherung und Neuaufbau | 40 Min. | SQL-Sicherung und nachvollziehbare Reihenfolge beim Löschen und Anlegen |
| FISI-Buchdaten erfassen | 55 Min. | Acht neue Bücher mit gültigen Zuordnungen |
| Pause | 15 Min. | |
| Den Katalog abfragen | 45 Min. | Vier Abfragen für die Fachbibliothek |
| Exemplare inventarisieren | 55 Min. | Neue Tabelle und vier Exemplare |
| Geschäftsregeln prüfen | 35 Min. | Fehlende Angaben finden und Fremdschlüssel erklären |
| Ergebnisse dokumentieren | 30 Min. | SQL-Datei, ER-Diagramm und kurze Übergabe |

## Vormittag wiederholen und in phpMyAdmin starten

1. Öffne [phpMyAdmin auf der DBP-Docker-VM](http://dbp-docker.local:8112/). Verwende die zugewiesene Adresse, falls du auf einer anderen Labor-VM arbeitest.
2. Melde dich mit dem Laborbenutzer `docker` an. Das Passwort steht bei den [DBP-Zugangsdaten](../../zugangsdaten.md).
3. Klicke links auf die vorhandene Datenbank **`dbp`**. Wähle anschließend oben **SQL**.
4. Kopiere den folgenden Block in das Eingabefeld und klicke auf **OK**.

```sql
SELECT DATABASE() AS Datenbank;
SHOW TABLES;
SELECT * FROM `Person`;
SELECT * FROM `Verlag`;
SELECT * FROM `Buch`;
```

Der erste Befehl muss `dbp` anzeigen. Im Vormittagsexport stehen eine fiktive Person namens Mika Berger (`Person_ID = 1`), ein Verlag (`Verlag_ID = 1`, Amazon) und die Titel **MariaDB** und **Python**. Beide Bücher verweisen auf diese Person und diesen Verlag. Bei beiden fehlt noch die Seitenzahl. In deiner Instanz können inzwischen weitere Datensätze stehen.

**Zeichne den Stand vom Vormittag aus dem Kopf.** Verwende drei Rechtecke, zwei Beziehungsrauten und Ovale für die Attribute. Unterstreiche `Buch_ID`, `Person_ID` und `Verlag_ID` in den zugehörigen Entitätstypen. Trage an die beiden Beziehungen die Kardinalität 1:n ein und lies sie jeweils in beiden Richtungen. Öffne dann die Tabelle **Buch** und wechsle zur Ansicht **Struktur**. Alternativ zeigt dir `SHOW CREATE TABLE Buch;` im SQL-Reiter die gespeicherte Tabellendefinition.

| Was wir am Vormittag angelegt haben | Woran du es erkennst |
| --- | --- |
| Eindeutige Nummer je Datensatz | `PRIMARY KEY` bei der ID jeder Tabelle |
| Automatische neue Nummer beim Einfügen | `AUTO_INCREMENT` |
| Verbindung eines Buchs mit der schreibenden Person | `Buch.Person_ID` verweist auf `Person.Person_ID` |
| Verbindung eines Buchs mit seinem Verlag | `Buch.Verlag_ID` verweist auf `Verlag.Verlag_ID` |

**Halte schriftlich fest:** Was steht in `Buch.Person_ID`, wenn zwei Bücher von derselben Person stammen? Was müsstest du ändern, wenn ein Buch von mehreren Personen gemeinsam geschrieben wurde? Die zweite Frage beantwortest du als Modellskizze.

## Vormittagsstand sichern und bei Bedarf neu aufbauen

### Die Übungstabellen exportieren

1. Markiere links **`dbp`** und öffne oben **Exportieren**.
2. Wähle die angepasste Exportmethode und das Format **SQL**.
3. Wähle in der Tabellenliste **Buch**, **Person** und **Verlag** aus. Falls deine Büchertabelle bereits mit **Exemplar** verbunden ist, wähle auch diese Tabelle für die Sicherung aus.
4. Exportiere **Struktur und Daten**. Speichere die Datei als `buchkatalog-vor-nachmittag.sql`.
5. Öffne die Sicherung im Editor. Suche nach `CREATE TABLE`, `INSERT INTO` und den beiden `FOREIGN KEY`-Zeilen für **Buch**. Prüfe, ob deine erwarteten Titel in der Datei stehen.

### Löschreihenfolge verstehen

**Der folgende Neuaufbau ist für deine eigene Übungsinstanz gedacht.** Beim Löschen gehen die Daten der betroffenen Tabellen verloren. Auf einer gemeinsamen VM schaut ihr beim Neuaufbau durch die Lernbegleitung zu. Wer den eigenen Stand behalten möchte, fährt nach der Sicherung mit **Acht neue FISI-Bücher erfassen** fort.

```sql
USE `dbp`;
DROP TABLE IF EXISTS `Exemplar`;
DROP TABLE IF EXISTS `Buch`;
DROP TABLE IF EXISTS `Person`;
DROP TABLE IF EXISTS `Verlag`;
```

Lies die Reihenfolge von oben nach unten. **Exemplar** verweist auf **Buch**, und **Buch** verweist auf **Person** und **Verlag**. Daher werden die abhängigen Tabellen zuerst gelöscht. Beim Anlegen gilt die umgekehrte Reihenfolge der Abhängigkeiten. **Person** und **Verlag** kommen vor **Buch**.

### Vormittagsstand wiederherstellen

1. Bleibe in **`dbp`** und wähle oben **Importieren**.
2. Wähle die Datei [05-buchkatalog-neu-aufbauen.sql](05-buchkatalog-neu-aufbauen.sql), Format **SQL**, Zeichensatz **UTF-8**, und starte den Import.
3. Das Skript führt die Löschbefehle aus, legt `Person`, `Verlag` und `Buch` neu an und stellt die Beispieldaten aus dem Vormittag wieder her. Aktualisiere die Navigation und führe die fünf Abfragen aus dem Vormittagsrückblick erneut aus.
4. Prüfe, ob du wieder genau die zwei Vormittagstitel siehst und beide auf die IDs `1` und `1` zeigen.

**Wenn du es einzeln nachvollziehen willst:** Öffne die SQL-Datei im Editor. Kopiere in phpMyAdmin zuerst den Block mit den Löschbefehlen und danach je einen `CREATE TABLE`-Block in den Reiter **SQL**. Führe erst `Person`, dann `Verlag`, dann `Buch` aus. Führe den restlichen Block von `START TRANSACTION` bis `COMMIT` zusammen aus. Verwende entweder den Dateiimport oder diesen schrittweisen Weg.

**Deine eigene Sicherung wiederherstellen:** Sichere zuerst den aktuellen Zustand, wenn du ihn behalten möchtest. Führe in deiner Übungsinstanz den SQL-Block unter **Löschreihenfolge verstehen** aus. Importiere dann deine Datei `buchkatalog-vor-nachmittag.sql` über **Importieren**. Kontrolliere die erwarteten Titel.

**Kurz erklären:** Welche Datei liefert die beiden ursprünglichen Beispielbücher? Aus welcher Datei bekommst du deine selbst eingetragenen Bücher zurück?

## Acht neue FISI-Bücher erfassen

Wähle einen der beiden Wege. Plane mindestens **vier schreibende Personen**, **drei Verlage** und **acht neue Titel**. Verwende mindestens eine Person und einen Verlag für mehrere Bücher. So werden die 1:n-Beziehungen in den Daten sichtbar. Wenn ihr auf derselben VM arbeitet, stimmt euch bei der Eingabe ab und verwendet unterschiedliche Inventarnummern für eure eigenen Exemplare.

### Weg A: Eigene Titel und Verlage

Stelle einen Katalog zusammen, der bei einer Einarbeitung im IT-Betrieb helfen würde. Decke mindestens vier Themen ab, etwa Netzwerke, Linux, Windows-Administration, Backup, Virtualisierung, Monitoring oder IT-Sicherheit. Du kannst Bücher erfinden oder echte Fachbücher und Verlage nachschlagen. Schreibe bei echten Büchern die Quelle in deine Notizen. Fehlende Angaben kannst du wie im Vormittagsstand als `NULL` erfassen. Verwende für E-Mail-Adressen fiktive Adressen unter `example.com` oder lasse das Feld leer.

### Weg B: Vorbereiteter Datensatz

Die folgenden Personen, Verlage und Titel sind Übungsdaten.

| Kürzel für deine Planung | Name der Person | E-Mail-Adresse |
| --- | --- | --- |
| P1 | Jana Vogt | jana.vogt@example.com |
| P2 | Deniz Aydin | deniz.aydin@example.com |
| P3 | Leonie Krüger | leonie.krueger@example.com |
| P4 | Tarek Neumann | tarek.neumann@example.com |

| Kürzel für deine Planung | Verlagname | Gründungsjahr |
| --- | --- | ---: |
| V1 | Praxisnetz Verlag | 2008 |
| V2 | Systemwerk Fachverlag | 2013 |
| V3 | Betriebshandbuch Medien | 2018 |

| Titel | Seitenzahl | Person | Verlag |
| --- | ---: | --- | --- |
| IPv4, IPv6 und Subnetze im Betrieb | 224 | P1 | V1 |
| VLANs und Switches im Unternehmensnetz | 192 | P1 | V1 |
| Debian-Server verwalten | 280 | P2 | V2 |
| Container mit Docker betreiben | 240 | P2 | V2 |
| Backup und Wiederherstellung im IT-Betrieb | 208 | P3 | V3 |
| Monitoring für Server und Netzwerk | 176 | P3 | V3 |
| Windows-Clients zentral verwalten | 256 | P4 | V1 |
| Dokumentation und Übergabe im Service Desk | 144 | P4 | V3 |

### Personen und Verlage eintragen

1. Klicke links auf **Person**, dann oben auf **Einfügen**.
2. Lasse `Person_ID` frei, damit MariaDB die Nummer vergibt. Trage Name und E-Mail-Adresse ein. Speichere mit **OK** und wiederhole das für die weiteren Personen.
3. Klicke links auf **Verlag**, dann auf **Einfügen**. Trage Verlagname und Gründungsjahr ein. Die `Verlag_ID` vergibt MariaDB.
4. Wechsle jeweils zu **Anzeigen** und notiere die tatsächlichen IDs der neuen Zeilen. **P1** und **V1** sind nur Kürzel aus der Aufgabenplanung.

Du kannst die Einträge alternativ im SQL-Reiter schreiben. Für Weg B sieht der erste Eintrag so aus. Verwende für jede Person und jeden Verlag jeweils einen Erfassungsweg.

```sql
INSERT INTO `Person` (`Name`, `Emailadresse`)
VALUES ('Jana Vogt', 'jana.vogt@example.com');

INSERT INTO `Verlag` (`Verlagname`, `Gruendungsjahr`)
VALUES ('Praxisnetz Verlag', 2008);

SELECT `Person_ID`, `Name` FROM `Person` ORDER BY `Person_ID`;
SELECT `Verlag_ID`, `Verlagname` FROM `Verlag` ORDER BY `Verlag_ID`;
```

### Bücher eintragen

1. Klicke links auf **Buch** und dann auf **Einfügen**.
2. Lasse `Buch_ID` frei. Gib Titel und Seitenzahl ein. Bei fehlender Seitenzahl markierst du für diese Spalte **NULL**.
3. Ordne Buch und Verlag über `Person_ID` und `Verlag_ID` zu. Wähle in einem angebotenen Auswahlfeld den passenden Eintrag. Falls phpMyAdmin Zahlenfelder zeigt, gib deine notierten IDs ein.
4. Speichere und kontrolliere das Buch in **Anzeigen**. Erfasse mindestens ein Buch per SQL.

Das folgende SQL-Beispiel gilt, wenn die zuvor eingetragene Jana Vogt und ihr Verlag in deiner VM jeweils die ID `2` bekommen haben. Ersetze beide Werte durch deine tatsächlichen IDs.

```sql
INSERT INTO `Buch` (`Titel`, `Seitenzahl`, `Person_ID`, `Verlag_ID`)
VALUES ('IPv4, IPv6 und Subnetze im Betrieb', 224, 2, 2);
```

**Kontrollpunkt:** Nach einem frischen Vormittagsstand und Weg B enthält `Person` fünf Zeilen, `Verlag` vier Zeilen und `Buch` zehn Zeilen. Wenn du auf einem schon erweiterten Stand arbeitest, prüfe den Zuwachs anhand deiner eigenen Einträge.

## Vier Auskünfte für dein IT-Team erstellen

Speichere deine Abfragen in einer Datei namens `nachmittag-buchkatalog.sql`. Schreibe über jede Abfrage einen kurzen SQL-Kommentar, der die Frage des Teams nennt.

1. **Leseliste.** Zeige Titel und Seitenzahl aller Bücher in alphabetischer Reihenfolge.
2. **Längere Fachbücher.** Zeige Bücher ab 200 Seiten und sortiere nach Seitenzahl absteigend. Erkläre, warum die Titel aus dem Vormittag mit `Seitenzahl = NULL` in diesem Ergebnis fehlen.
3. **Vollständiger Katalog.** Zeige Titel, Seitenzahl, Person und Verlag. Pro Buch soll genau eine Zeile erscheinen, sofern es eine Person und einen Verlag hat. Nutze das Beispiel und ergänze Sortierung oder Filter deiner Wahl.
4. **Verlage im Überblick.** Ermittle, wie viele Titel du je Verlag erfasst hast. Beginne bei `Verlag`, verbinde `Buch` und gruppiere nach ID und Verlagname. Zähle mit `COUNT(b.Buch_ID)`. Mit `LEFT JOIN` kannst du auch Verlage mit null Titeln ausgeben.

```sql
SELECT b.`Titel`, b.`Seitenzahl`,
       p.`Name` AS Autor,
       v.`Verlagname` AS Verlag
FROM `Buch` AS b
JOIN `Person` AS p ON p.`Person_ID` = b.`Person_ID`
JOIN `Verlag` AS v ON v.`Verlag_ID` = b.`Verlag_ID`
ORDER BY b.`Titel`;
```

**Befund für Weg B:** Welche Person steht hinter den zwei Netzwerktiteln? Welche drei Titel gehören zum Praxisnetz Verlag? Prüfe die Ergebnisse gegen die vorbereitete Liste.

## Eine neue Tabelle für die Inventur anlegen

Ein **Buch** beschreibt den Titel im Katalog. Ein **Exemplar** ist die einzelne Kopie mit einer Inventarnummer, einem Standort und einem Zustand. Zwei Kopien desselben Titels können an unterschiedlichen Orten stehen.

1. Ergänze deine Chen-Skizze um **Exemplar** und um eine Raute für die Beziehung zwischen **Buch** und **Exemplar**.
2. Formuliere beide Richtungen. Ein erfasster Titel kann noch ohne Exemplar sein oder mehrere Exemplare haben. Jedes Exemplar gehört genau zu einem Buch.
3. Wähle in phpMyAdmin **`dbp`**, dann **SQL**. Lege die Tabelle an.

```sql
CREATE TABLE IF NOT EXISTS `Exemplar` (
    `Exemplar_ID` INT NOT NULL AUTO_INCREMENT,
    `Buch_ID` INT NOT NULL,
    `Inventarnummer` VARCHAR(24) NOT NULL,
    `Standort` VARCHAR(80) NOT NULL,
    `Zustand` VARCHAR(40) NOT NULL,
    PRIMARY KEY (`Exemplar_ID`),
    UNIQUE KEY `uq_exemplar_inventarnummer` (`Inventarnummer`),
    CONSTRAINT `Exemplar_ibfk_1`
        FOREIGN KEY (`Buch_ID`) REFERENCES `Buch` (`Buch_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

4. Wähle mindestens zwei Titel aus und finde ihre `Buch_ID` mit `SELECT Buch_ID, Titel FROM Buch ORDER BY Titel;`. Prüfe, dass du in **Buch** schaust.
5. Erfasse mindestens vier Exemplare, davon zwei zum selben Titel an verschiedenen Standorten. Du kannst dich an dieser Tabelle orientieren.

| Inventarnummer | Titel für die Zuordnung | Standort | Zustand |
| --- | --- | --- | --- |
| IT-BIB-001 | MariaDB | Werkstatt, Regal A | verfügbar |
| IT-BIB-002 | MariaDB | Service Desk, Schrank 1 | ausgeliehen |
| IT-BIB-003 | Python | Werkstatt, Regal B | verfügbar |
| IT-BIB-004 | Ein neuer FISI-Titel | Service Desk, Schrank 1 | in Prüfung |

```sql
-- Das Beispiel verwendet Buch_ID 1 für den Vormittagstitel MariaDB.
INSERT INTO `Exemplar` (`Buch_ID`, `Inventarnummer`, `Standort`, `Zustand`)
VALUES (1, 'IT-BIB-001', 'Werkstatt, Regal A', 'verfügbar');
```

6. Schreibe eine Inventarliste mit Inventarnummer, Titel, Standort und Zustand. Starte bei `Exemplar AS e` und verbinde `Buch AS b` über `b.Buch_ID = e.Buch_ID`. Sortiere nach Standort und Inventarnummer.
7. Ergänze die Inventarliste um einen Filter, der nur verfügbare Exemplare anzeigt. Dokumentiere, welches Buch mindestens zwei Exemplare hat und wo sie stehen.

## Geschäftsregeln prüfen

### Optionale Angaben im Vormittagsstand erkennen

```sql
SELECT `Buch_ID`, `Titel`, `Person_ID`, `Verlag_ID`
FROM `Buch`
WHERE `Person_ID` IS NULL OR `Verlag_ID` IS NULL;
```

Ein leeres Ergebnis zeigt, dass im aktuellen Datenbestand jedes Buch beide Zuordnungen hat. Prüfe die Struktur mit `SHOW CREATE TABLE Buch;`. Im Vormittagsexport erlauben die beiden Fremdschlüsselspalten `NULL`. **Fremdschlüssel** prüfen, ob eine eingetragene ID existiert. **`NOT NULL`** macht die Eingabe verpflichtend. Für die Regel „genau eine Person und genau ein Verlag pro Buch“ werden beide Prüfungen gebraucht.

**Schreibe auf:** Welche zwei Spalten würdest du mit `NOT NULL` absichern? Was müsstest du vorher mit den gefundenen Zeilen tun? Vergleiche mit `Exemplar.Buch_ID` in deiner neuen Tabelle.

### Fremdschlüssel und Inventarnummer ausprobieren

1. Prüfe mit `SELECT Buch_ID FROM Buch WHERE Buch_ID = 999999;`, dass die ID in deiner Instanz frei ist. Wenn sie doch existiert, wähle eine andere fehlende Buch-ID.
2. Führe den Versuch in der eigenen Übungsinstanz einzeln im SQL-Reiter aus.

```sql
INSERT INTO `Exemplar` (`Buch_ID`, `Inventarnummer`, `Standort`, `Zustand`)
VALUES (999999, 'IT-BIB-TEST', 'Werkstatt', 'verfügbar');
```

3. Erwartet wird ein Fremdschlüsselfehler, weil das referenzierte Buch fehlt. Prüfe danach, dass kein Exemplar mit `Inventarnummer = 'IT-BIB-TEST'` gespeichert wurde.
4. Wiederhole die Prüfung mit einer **gültigen** Buch-ID und einer **bereits vorhandenen** Inventarnummer. Erwartet wird ein Fehler wegen eines doppelten Werts. Erkläre, warum zwei physische Kopien desselben Buchs trotzdem erlaubt sind.
5. **Transferfrage:** Wo würdest du die Person und das Rückgabedatum speichern, wenn Exemplare wiederholt ausgeliehen werden? Skizziere eine mögliche Tabelle **Ausleihe** mit passenden Schlüsseln.

## Ergebnisse für die Übergabe sichern

Gib Folgendes ab:

- Deine ER-Skizze mit **Person**, **Verlag**, **Buch** und **Exemplar**, den Beziehungen und den Kardinalitäten.
- Die Datei `nachmittag-buchkatalog.sql` mit den vier Katalogabfragen und der Inventarliste. SQL kann aus phpMyAdmin in den Editor kopiert werden.
- Einen frischen SQL-Export der vier Übungstabellen mit Struktur und Daten. Nutze dafür dieselbe Exportmethode wie bei der Sicherung vom Beginn.
- Eine kurze Übergabenotiz mit der Zahl deiner Bücher und Exemplare, einem Standort mit verfügbarem Exemplar und dem Ergebnis deiner Fremdschlüsselprüfung. Erkläre in einem Satz, weshalb der Titel und die Inventarnummer in verschiedenen Tabellen stehen.

## Quellen und Hilfsmittel

- Grundlage ist das im Unterricht erstellte ER-Modell zu Buch, Person und Verlag. Die öffentliche Übungsfassung verwendet fiktive Personendaten.
- KI-Hinweis. Das Arbeitsblatt, die fiktiven FISI-Buchdaten und die SQL-Beispiele wurden mit KI-Unterstützung aufbereitet.
