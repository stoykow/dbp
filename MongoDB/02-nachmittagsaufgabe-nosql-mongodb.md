---
lang: de-DE
title: "Gerätezustände als MongoDB-Dokumente bearbeiten"
subtitle: "Praxisauftrag für Tag 8"
module: "Datenbanken und Programmieren"
toc: false
---

# Gerätezustände als MongoDB-Dokumente bearbeiten

## MongoDB-Praxis

Starte mit den [drei vorbereiteten Inventardokumenten](Dateien/05-inventar-mongodb.js) in `mongosh`. Die [Laboranleitung](README.md) beschreibt den Zugang. Bei gemeinsamem Stack führt die Lernbegleitung die Änderungen aus.

1. Finde Geräte in Büro Nord und Geräte mit mindestens 24 Ports. Formuliere zuerst die erwarteten Treffer. Nutze verschachtelte Felder wie `standort.name` und `details.ports`.
2. Lies das Dokument `INV-103` und ändere seinen Status auf `aktiv`. Prüfe den Datensatz anschließend erneut. Halte `matchedCount` und `modifiedCount` beim ersten und einem zweiten identischen Aufruf fest.
3. Ergänze ein Testdokument `INV-106` für eine USV. Wähle ein passendes Feld in `details` mit einer nachvollziehbaren technischen Angabe. Finde das Dokument über seine Inventarnummer. Bei Wiederholung nutze eine andere vereinbarte Test-ID oder arbeite mit deinem vorhandenen Dokument weiter.
4. Erkläre, wie eine Umbenennung des Standorts in der relationalen Tabelle und bei eingebettetem Standortnamen in den MongoDB-Dokumenten ablaufen würde.

## Kontrolle und Abgabe

Gib deine Befehle, die erwarteten und tatsächlichen Treffer sowie den Befund nach den beiden Statusänderungen ab. Erkläre kurz, welche Standardfelder du für alle Gerätetypen vorschreiben würdest. Vergleiche für den Standort ein eingebettetes Objekt mit einer Referenz.

## Vertiefung

Ein Betriebsteam sucht Abhängigkeiten zwischen vernetzten Geräten. Ein anderes Team benötigt per Inventarnummer schnell den letzten Status eines Geräts. Begründe für beide Fälle ein mögliches Datenmodell und nenne jeweils eine konkrete Abfrage.

## Quellen und Hilfsmittel

- [MongoDB-Übungsstack und Startdaten](README.md).
- [MongoDB-Dokumentation zu Updates in mongosh](https://www.mongodb.com/docs/mongodb-shell/crud/update/).
- KI-gestützte Erstellung und didaktische Anpassung für DBP.
