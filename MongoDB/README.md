---
lang: de-DE
title: "MongoDB für die Inventarübung starten"
module: "Datenbanken und Programmieren"
toc: false
---

# MongoDB für die Inventarübung starten

1. Lege in der lokalen Portainer-Umgebung einen Stack namens `dbp-nosql` mit [stack.yaml](stack.yaml) an. Setze unter **Environment variables** die Variable `DBP_MONGO_PASSWORT` auf ein eigenes Übungspasswort. [Variablenvorlage](.env.example)
2. Starte den Stack und öffne in Portainer die Konsole des MongoDB-Containers. MongoDB braucht für die Übung keinen veröffentlichten Host-Port.
3. Öffne die MongoDB-Shell. Das Passwort wird abgefragt.

   ```bash
   mongosh dbp -u dbp_admin --authenticationDatabase admin -p
   ```

4. Füge den Inhalt der [Startdatei](Dateien/05-inventar-mongodb.js) in die Shell ein. Prüfe anschließend die Anzahl der Geräte:

   ```javascript
   db.geraete.countDocuments()
   ```

Im frischen Stand gibt es drei Dokumente. Bei erneutem Laden in einer neuen Shell werden die drei Startdokumente auf ihren Ausgangsstand gesetzt. Nutze das Beispiel mit dem eigenen Übungsstack. In einem gemeinsam genutzten Stack führt die Lernbegleitung die Änderungen vor.

Bearbeite anschließend das [Praxisblatt zu MongoDB](02-nachmittagsaufgabe-nosql-mongodb.md).

## Quellen und Hilfsmittel

- [Docker Official Image für MongoDB](https://github.com/docker-library/docs/blob/master/mongo/README.md)
- KI-gestützte Erstellung der Anleitung und der fiktiven Inventardokumente.
