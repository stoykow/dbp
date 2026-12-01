---
lang: de-DE
title: "Einen Statuswechsel und seine Protokollierung prüfen"
subtitle: "Praxisauftrag für Tag 5"
module: "Datenbanken und Programmieren"
toc: false
---

# Einen Statuswechsel und seine Protokollierung prüfen

## Trigger und Stored Procedure im DBP-Labor

Voraussetzung ist der Import von [04-datenbankobjekte.sql](../sql/04-datenbankobjekte.sql) in `dbp`. Führe die Schreibschritte in deinem Übungsstack aus.

1. Finde das Gerät `INV-103` und prüfe den Status. Im Ausgangszustand ist er `wartung`.
2. Führe den Block in einer Sitzung aus. Prüfe, welche Zeile der Trigger erzeugt, während die Transaktion offen ist.

```sql
START TRANSACTION;
UPDATE geraet SET status = 'aktiv' WHERE id = 3 AND status = 'wartung';
SELECT * FROM geraet_audit WHERE geraet_id = 3 ORDER BY id DESC;
ROLLBACK;
```

3. Prüfe nach dem Rollback den aktuellen Status und die Audit-Tabelle. Nenne das auslösende Ereignis, den Zeitpunkt und den alten sowie den neuen Wert.
4. Rufe `CALL geraete_am_standort(2);` auf. Schreibe eine SELECT-Abfrage, die denselben Standort abfragt. Halte fest, welchen Aufruf du bewusst ausgelöst hast und welcher Ablauf automatisch gestartet ist.

## Prüfungen ergänzen

1. Führe im Übungsstack ein UPDATE für Gerät 3 aus, das seinen Status bei `wartung` belässt. Vergleiche Anzahl und Inhalt der Auditzeilen vor und nach dem Befehl. Formuliere die erwartete Reaktion des Triggers.
2. Leite aus `geraete_am_standort` eine zweite lesende Prozedur `geraete_mit_status` ab. Übergib `p_status` als Typ `VARCHAR(20)`. Gib Inventarnummer, Bezeichnung und Status zurück. Prüfe die Prozedur mit `CALL geraete_mit_status('wartung');` und einer direkten SELECT-Abfrage.

## Kontrolle und Abgabe

Gib die Audit-Beobachtungen vor und nach dem Rollback, den Prozeduraufruf und deine Definition für `geraete_mit_status` ab. Erläutere, welche Aktion du ausdrücklich gestartet hast und welche der Datenbankserver beim UPDATE ausgeführt hat.

## Quellen und Hilfsmittel

- [DBP-Inventar für das Unterrichtslabor](../README.md).
- [MariaDB-Dokumentation zu CREATE PROCEDURE](https://mariadb.com/docs/server/server-usage/stored-routines/stored-procedures/create-procedure).
- KI-gestützte Erstellung und didaktische Anpassung für DBP.
