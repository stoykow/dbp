# Zugangsdaten für das DBP-Labor

Für neu eingerichtete, abgeschottete DBP-Übungs-VMs ist das Kurskonto **`docker`** vorgesehen. Das gemeinsame Übungspasswort steht als `DBP_LAB_PASSWORT` in der zentralen Variablenvorlage. Verwende diese öffentlich dokumentierten Beispielwerte im eigenen isolierten Labor mit fiktiven Daten. Für gemeinsam genutzte oder von außen erreichbare Systeme vergibt die Lernbegleitung individuelle Zugangsdaten. [Zentrale Variablenvorlage](.env.example)

| Zugang | Benutzerkonto im frischen DBP-Labor | Wo du dich anmeldest |
| --- | --- | --- |
| Debian und SSH | `docker` | Debian-Gast oder `ssh docker@dbp-docker.local` |
| Portainer | `docker` | Im Assistenten als erstes Konto anlegen. [Portainer-Ersteinrichtung](https://docs.portainer.io/start/install-ce/server/setup) |
| DBP-Inventar und Fundbüro | `docker` | phpMyAdmin an der Adresse des jeweiligen DBP-Stacks |
| MongoDB | `docker` | In `mongosh` mit der Authentifizierungsdatenbank `admin` |
| MariaDB in der Windows-VM | `docker` | In HeidiSQL zur Adresse `127.0.0.1:3306` |
| Samba auf Debian | `docker` | `\\dbp-docker.local\docker`, sofern Debian mit diesem Konto eingerichtet wurde |
| SMB auf der Windows-VM | `docker` | `\\<IPv4-der-VM>\DBP-Transfer`, Anmeldung als `<Windows-Computername>\docker` |

## Werte in Portainer übernehmen

Übernimm `DBP_LAB_BENUTZER` und `DBP_LAB_PASSWORT` aus der Vorlage bei jedem neuen DBP-Stack unter **Environment variables**. Portainer hält die Variablen je Stack. Die Vorlage liefert für alle Stacks dieselben Werte. Bei Bedarf setzt du beim Inventar zusätzlich `DBP_HTTP_PORT` auf den zugewiesenen Port.

Für Docker Compose auf der Kommandozeile kannst du eine lokale Kopie als `.env` anlegen und sie mit `--env-file` beim Stackstart ausdrücklich wählen.

## Bestehende Labore

Verwende bei bereits eingerichteten VMs, Portainer-Instanzen oder Datenbank-Volumes die zugehörigen Konten. Die Werte im YAML gelten bei der Ersteinrichtung eines leeren Datenvolumes. Das lokale MariaDB-Konto `root` in der Windows-VM dient der Einrichtung und erhält ein eigenes Administrationspasswort. Für die Installation auf Windows verwendest du das zugewiesene Windows-Administratorkonto.

## Quellen und Hilfsmittel

- [Portainer-Ersteinrichtung](https://docs.portainer.io/start/install-ce/server/setup).
- KI-gestützte Strukturierung der DBP-Laboranmeldung.
