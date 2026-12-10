# Docker-Stack für Aggregatfunktionen

Mit dem Stack `dbp-aggregatfunktionen` kannst du die Bestellbeispiele aus dem Unterricht zu JOINs und Aggregatfunktionen in phpMyAdmin ausführen. Die Tabellen heißen wie auf den Folien `Kunde` und `Bestellung`.

## Stack in Portainer starten

1. Öffne Portainer auf der DBP-Docker-VM. Wähle **Stacks → Add stack → Web editor** und vergib den Namen `dbp-aggregatfunktionen`.
2. Kopiere den Inhalt von [stack-dbp-aggregatfunktionen.yaml](stack-dbp-aggregatfunktionen.yaml) in den Editor. MariaDB speichert ihre Daten auf der VM unter `/srv/docker/dbp-aggregatfunktionen/mariadb`. Docker legt den Ordner beim Start an, wenn er noch fehlt. Verwende für die erste Einrichtung einen leeren Datenordner, damit MariaDB die Benutzer mit den angegebenen Passwörtern anlegt.
3. Hinterlege unter **Environment variables** die folgenden Werte.

   | Variable | Wert |
   | --- | --- |
   | `DBP_ROOT_PASSWORT` | Neues Passwort für das Administratorkonto `root` |
   | `DBP_LAB_PASSWORT` | Passwort für das Übungskonto |
   | `DBP_LAB_BENUTZER` | Optionaler Benutzername, Standard ist `docker` |

4. Wähle **Deploy the stack**. Prüfe, ob der MariaDB-Container den Status `healthy` erreicht. Port `8113` muss auf der VM frei sein.
5. Öffne `http://dbp-docker.local:8113/` oder verwende die IP-Adresse der VM mit Port `8113`. Melde dich für die Übungen mit dem Übungskonto und `DBP_LAB_PASSWORT` an. Für administrative Aufgaben kannst du dich auch mit `root` und `DBP_ROOT_PASSWORT` anmelden.

phpMyAdmin erreicht MariaDB intern unter `mariadb:3306` im gemeinsamen Stack-Netzwerk. `MARIADB_ROOT_HOST: "%"` erlaubt die Anmeldung als `root` aus dem phpMyAdmin-Container. Docker veröffentlicht für diesen Stack den HTTP-Port `8113`. [Docker-Netzwerke](https://docs.docker.com/compose/how-tos/networking/) · [MariaDB-Variablen](https://mariadb.com/docs/server/server-management/automated-mariadb-deployment-and-administration/docker-and-mariadb/mariadb-server-docker-official-image-environment-variables)

## Startbestand importieren und prüfen

1. Wähle in phpMyAdmin links die Datenbank `dbp` und öffne den Reiter **Importieren**.
2. Wähle [01-aggregatfunktionen-startbestand.sql](01-aggregatfunktionen-startbestand.sql) und importiere die Datei einmal. Danach sind drei Kunden und drei Bestellungen vorhanden. Kunde 1 hat Bestellungen über 80 und 180 Euro, Kunde 2 eine Bestellung über 50 Euro und Kunde 3 keine.
3. Öffne den Reiter **SQL** und führe die Abfrage aus der Folie „Eine Kennzahlenzeile für alle Bestellungen“ aus.

   ```sql
   SELECT COUNT(Betrag) AS Anzahl,
          SUM(Betrag)   AS Summe,
          AVG(Betrag)   AS Durchschnitt,
          MIN(Betrag)   AS Kleinster_Betrag,
          MAX(Betrag)   AS Groesster_Betrag
   FROM Bestellung;
   ```

   Erwartet wird eine Zeile mit Anzahl **3**, Summe **310**, Durchschnitt **rund 103,33**, Minimum **50** und Maximum **180**.
4. Führe die Abfragen mit `LEFT JOIN` und `GROUP BY` von den folgenden Folien aus. Kunde 3 erscheint beim Gruppieren mit der Anzahl `0`. `HAVING MAX(b.Betrag) > 150` liefert nur Kunde 1 mit **180**. Mit `IFNULL` zeigt der Bericht für Kunde 3 als höchsten Bestellwert `0` an.

## Quellen und Hilfsmittel

- Unterrichtspräsentation zu JOINs und Aggregatfunktionen als Grundlage für Schema, Übungsdaten und erwartete Ergebnisse.
- [DBP-Laboranleitung für die Docker-VM](../../00-anleitung-debian-docker-portainer.md) und [Portainer-Dokumentation](https://docs.portainer.io/user/docker/stacks/add) als Grundlage für die Einrichtung.
- KI-Unterstützung bei der Erstellung der Anleitung, der Compose-Datei und des SQL-Startbestands.
