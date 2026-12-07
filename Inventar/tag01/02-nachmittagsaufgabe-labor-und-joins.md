---
lang: de-DE
title: "DBP-Labor fertig einrichten"
subtitle: "Nachmittagsaufgabe für Tag 01"
module: "Datenbanken und Programmieren"
toc: false
---

# DBP-Labor fertig einrichten

## Nachmittag im DBP-Labor

Am Vormittag habt ihr den ersten Stack in Portainer angelegt. Stelle nach der Pause die Einrichtung fertig und prüfe den Dateiaustausch zwischen Windows und Debian.

### 1. Stack und Inventar prüfen

1. Öffne in Portainer den Stack `dbp`. Prüfe, ob MariaDB und phpMyAdmin laufen. Falls noch etwas fehlt, folge der [Anleitung zum DBP-Stack](../../00-anleitung-debian-docker-portainer.md#dbp-stack-in-portainer-bereitstellen).
2. Öffne phpMyAdmin unter `http://dbp-docker.local:8112/` oder an der zugewiesenen Adresse. Importiere die Inventardaten, falls die Tabellen fehlen. Im frischen Übungsbestand gibt es fünf Geräte und vier Standorte. [Inventar prüfen](../../00-anleitung-debian-docker-portainer.md#phpmyadmin-öffnen-und-inventar-prüfen)

### 2. SMB-Freigabe einrichten und testen

1. Richte auf deiner Debian-VM mit der [SMB-Anleitung](../../00-anleitung-debian-docker-portainer.md#smb-freigabe-einrichten) die Freigabe `docker` ein. In einer gemeinsamen VM richtet die Lernbegleitung die Freigabe ein und weist euch bei Bedarf einen Testordner zu.
2. Öffne die Freigabe im Windows-Explorer unter `\\dbp-docker.local\docker`. Erstelle die Testdatei aus der Anleitung. Lies sie anschließend per SSH auf Debian und entferne sie nach dem Test.

### 3. Mit SQL weiterarbeiten

Bearbeite die [geführte SQL-Praxis für Tag 01](03-vormittagspraxis-labor-und-joins.md). Zeige die aktiven Geräte an und vergleiche die Trefferzahlen von INNER JOIN und LEFT JOIN. Erkläre, warum beim LEFT JOIN ein zusätzliches Gerät erscheint. Speichere deine Abfragen in `tag01-inventar.sql`.

### Abgabe

Halte kurz fest, ob phpMyAdmin und der SMB-Dateiaustausch funktionieren. Bei einer Störung notiere den letzten erfolgreichen Schritt und die Fehlermeldung. Gib deine SQL-Datei mit den bearbeiteten Abfragen ab.

## Quellen und Hilfsmittel

- [DBP-Laboranleitung](../../00-anleitung-debian-docker-portainer.md).
- KI-gestützte Überarbeitung der Praxisaufgabe.
