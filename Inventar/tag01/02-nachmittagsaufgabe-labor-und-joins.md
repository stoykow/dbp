---
lang: de-DE
title: "Geräte und Standorte im Inventar prüfen"
subtitle: "Fachpraktische Aufgabe für Tag 01"
module: "Datenbanken und Programmieren"
toc: false
---

# Geräte und Standorte im Inventar prüfen

## Nachmittag im DBP-Labor

Am Vormittag habt ihr den ersten Stack in Portainer angelegt. Stelle nach der Pause die Einrichtung fertig und prüfe den Dateiaustausch zwischen Windows und Debian.

1. Öffne in Portainer den Stack `dbp`. Prüfe, ob MariaDB und phpMyAdmin laufen. Falls dein Stack noch nicht bereit ist, vervollständige ihn mit der [Anleitung zum DBP-Stack](../../00-anleitung-debian-docker-portainer.md#dbp-stack-in-portainer-bereitstellen).
2. Öffne phpMyAdmin unter `http://dbp-docker.local:8112/` oder an der Adresse deines Stacks. Importiere die Inventardaten, falls die Tabellen fehlen. Prüfe, ob im frischen Übungsbestand fünf Geräte und vier Standorte vorhanden sind. [Inventar prüfen](../../00-anleitung-debian-docker-portainer.md#phpmyadmin-öffnen-und-inventar-prüfen)
3. Richte auf deiner Debian-VM mit der [SMB-Anleitung](../../00-anleitung-debian-docker-portainer.md#smb-freigabe-einrichten) die Freigabe `docker` ein. Öffne sie im Windows-Explorer unter `\\dbp-docker.local\docker`. Prüfe den Schreibzugriff mit der Testdatei aus der Anleitung. Lies die Datei per SSH auf Debian, bevor du sie wieder entfernst.
4. Halte kurz fest, ob phpMyAdmin und der SMB-Dateiaustausch funktionieren. Bei einer Störung notiere den letzten erfolgreichen Schritt und die Fehlermeldung. Nutzt ihr eine gemeinsame VM, richtet die Lernbegleitung die Freigabe ein und weist euch bei Bedarf einen Testordner zu.

Bearbeite anschließend die SQL-Aufgaben der Reihe nach. Beginne mit **A und B**. Wenn der Laboraufbau länger dauert, halte fest, welche weiteren Aufgaben noch offen sind.

## Auftrag aus dem Service Desk

Das Betriebsteam braucht zwei Listen. Der Gerätebericht soll auch Geräte ohne Standort anzeigen. Der Standortbericht soll auch Räume ohne Geräte enthalten. Ein fehlerhafter Bericht ordnet ein Notebook fälschlich der Werkstatt zu. Korrigiere den Befund und skizziere, wie künftig Wartungstickets zu den Geräten gespeichert werden können.

Arbeite in MariaDB in der Datenbank `dbp`. Die Pflichtabfragen lesen den Übungsbestand. Für Hilfe beim Zugang oder für eine Bearbeitung auf Papier stehen die Startdaten in der Vormittagspraxis bereit. [Vormittagspraxis](03-vormittagspraxis-labor-und-joins.md)

## A. Ausgangsstand festhalten

1. Prüfe die Datenbank und zähle die Zeilen in `geraet` und `standort`.
2. Ermittle alle aktiven Geräte. Gib Inventarnummer, Bezeichnung und Status aus und sortiere nach Inventarnummer.
3. Notiere im Befundprotokoll Datenbank und Trefferzahl. Nenne den Dienst, der die Abfragen ausführt.

**Selbstkontrolle:** Im frischen Übungsstand gibt es fünf Geräte, vier Standorte und drei aktive Geräte.

## B. Den Gerätebericht bauen

1. Gib `inventarnummer`, `bezeichnung`, `status` und `s.name AS standort` aus. Verbinde `geraet` und `standort` zuerst mit INNER JOIN. Halte vor der Ausführung fest, welche Gerätedaten erscheinen sollen.
2. Führe dieselbe Abfrage mit LEFT JOIN aus. Begründe den Unterschied anhand der Startdaten. Gib für beide Varianten die Zeilenzahl an.
3. Entscheide, welche Variante du für den vollständigen Gerätebericht abgibst. Speichere beide Varianten in deiner SQL-Datei.

**Hilfe:** `ON s.id = g.standort_id` ist die Zuordnung zwischen den Tabellen. `ORDER BY g.inventarnummer` erleichtert den Vergleich.

## C. Fehlende Zuordnungen getrennt prüfen

1. Ergänze am Gerätebericht den Filter `WHERE s.id IS NULL`. Erstelle so eine Liste der Geräte ohne Standort.
2. Erstelle eine eigene Standortliste. Gehe von `standort` aus und zeige Name und Inventarnummer. Verwende LEFT JOIN.
3. Ergänze an der Standortliste einen geeigneten `IS NULL`-Filter für Räume ohne Geräte. Leite ab, auf welche Tabelle sich der Filter in dieser Richtung bezieht.

**Selbstkontrolle:** Jeweils eine Zeile bleibt übrig. Beschreibe den Unterschied zwischen fehlendem Standort am Gerät und fehlendem Gerät am Standort.

## D. Den fehlerhaften Standortbericht korrigieren

Ein Notebook wird der Werkstatt zugeordnet. Im Bericht steht:

```sql
SELECT g.inventarnummer, s.name AS standort
FROM geraet AS g
LEFT JOIN standort AS s ON s.id = g.id
WHERE g.inventarnummer = 'INV-103';
```

1. Führe die Abfrage aus und notiere den angezeigten Standort.
2. Sieh die Geräte-ID und die Standort-ID von INV-103 nach. Begründe, welche Spalte sich auf `standort.id` bezieht.
3. Korrigiere die ON-Bedingung und prüfe, ob der neue Befund zum Datenstand passt. Halte beide Standortnamen und die korrigierte Bedingung fest.

## E. Eine Erweiterung für Wartungstickets entwerfen

Ein Gerät kann null, ein oder mehrere Wartungstickets haben. Ein Ticket gehört genau zu einem vorhandenen Gerät. Pro Ticket werden eine eindeutige Nummer, ein Betreff, ein Status und das Erfassungsdatum benötigt.

- Skizziere die neue Tabelle `wartungsticket` mit sinnvollen Spaltennamen und Datentypen.
- Markiere Primärschlüssel und Fremdschlüssel. Gib als Ziel des Fremdschlüssels Tabelle und Spalte an.
- Beschreibe auf beiden Seiten, wie viele Zuordnungen möglich sind. Begründe, warum die Geräte-ID im Ticket einen Wert braucht.

Eine kurze Tabelle oder Skizze mit Erläuterung reicht für die Pflichtaufgabe.

## Vertiefung zur Auswahl

- **Filter vergleichen.** Begrenze die Standortseite des Geräteberichts auf „Werkstatt“. Setze dafür `s.name = 'Werkstatt'` zuerst in WHERE, anschließend zusammen mit der Zuordnung in ON. Vergleiche die Zahl der Geräte und die Standortwerte.
- **Standorte zählen.** Gib jeden Standort und die Zahl seiner Geräte aus. Gruppiere nach ID und Name. Vergleiche für Büro Süd `COUNT(g.id)` mit `COUNT(*)`.
- **Ticketmodell umsetzen.** Erstelle die Tabellendefinition in deinem eigenen Übungsstack. Prüfe die Schlüssel über die Strukturansicht. Das gemeinsame Demo-Labor bleibt für die Pflichtaufgabe im bisherigen Stand.

## Gegenprüfung und Abgabe

Eine zweite Person liest deinen Gerätebericht, führt eine Abfrage aus und prüft, ob ihr dieselbe Ergebniserwartung habt. Erklärt euch gegenseitig, warum Büro Süd nur im passenden Standortbericht erscheint.

Gib den Stand deiner SQL-Datei `tag01-inventar.sql` und ein kurzes Befundprotokoll ab. Notiere darin die Ergebnisse aus dem Stack- und SMB-Test sowie deine SQL-Befunde. Wenn du das Ticketmodell bearbeitet hast, füge die Modellskizze hinzu.

Markiere zum Schluss deinen Stand: **selbstständig**, **mit Vorlage** oder **noch üben**. Wähle eine Abfrage aus deiner Abgabe als Beleg und nenne eine konkrete Frage für den Einstieg in Tag 02.

## Quellen und Hilfsmittel

- [DBP-Inventar für das Unterrichtslabor](../README.md).
- [Übungsbestand für das DBP-Labor](../sql/01-inventar.sql).
- KI-gestützte Erstellung und didaktische Anpassung der Praxisaufgabe.
