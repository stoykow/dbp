---
lang: de-DE
title: "Ein Geräteinventar an den Betrieb übergeben"
subtitle: "Praxisauftrag für Tag 9"
module: "Datenbanken und Programmieren"
toc: false
---

# Ein Geräteinventar an den Betrieb übergeben

## Ausgangslage

Ein anderes Team übernimmt das Geräteinventar. Es benötigt den Standortbericht und ein Protokoll, aus dem hervorgeht, welche Ergebnisse im Labor geprüft wurden. Arbeitet zu zweit im DBP-Übungsstack. Zum Schluss prüft ein anderes Team eure Abgabe.

## Pflichtteil

1. Erstelle die View `v_standortbericht`. Gib Standort-ID, Standortname und Gerätezahl als `anzahl_geraete` aus. Die View enthält alle Standorte, einschließlich Büro Süd. Gruppiere nach ID und Name. Zähle die verknüpften Geräte über `COUNT(g.id)`.
2. Ermittle die Geräte ohne Standort aus `v_inventar`. Prüfe, ob die Summe der Geräte an Standorten und die Zahl der unzugeordneten Geräte zusammen dem Gesamtbestand entsprechen.
3. Zeige, ob der Umzug von INV-102 nach Werkstatt protokolliert wurde. Halte den beobachteten Datenstand fest und prüfe den Standort über eine zweite Abfrage. Halte im Übergabebericht fest, falls in eurem System nur die Rücknahme geübt wurde.
4. Füge einen Befund aus dem Importauftrag von Tag 4 und einen Nachweis aus dem Restore-Test von Tag 7 hinzu. Begründe kurz, wofür im Fall eine relationale Datenbank geeignet ist und welche zusätzliche Fragestellung ein Dokumentmodell abdecken könnte.

## Gegenprüfung

Tausche die Abgabe mit einem anderen Team. Prüfe die SQL-Datei im eigenen DBP-Stack. Markiere Unterschiede im Datenstand und stelle eine Rückfrage zu einer Entscheidung. Überarbeite deine Abgabe danach.

## Kontrolle und Abgabe

Liefere View-Definition, Kontrollabfragen und ein Übergabeprotokoll mit Datenstand, Ergebnis und offenem Punkt. Im frischen Startstand ergeben sich vier zugeordnete Geräte und eins ohne Standort. Nach einem vollständig ausgeführten Umzug kann die Standortverteilung vom Startstand abweichen.

## Quellen und Hilfsmittel

- [DBP-Inventar für das Unterrichtslabor](../README.md).
- KI-gestützte Erstellung und didaktische Anpassung für DBP.
