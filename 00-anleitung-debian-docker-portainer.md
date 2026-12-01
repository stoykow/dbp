---
lang: de-DE
title: "Die Docker-VM für DBP vorbereiten"
subtitle: "Debian, Docker und Portainer"
module: "Datenbanken und Programmieren"
toc: false
---

# Die Docker-VM für DBP vorbereiten

## Vorhandene VM prüfen

1. Starte deine Debian-VM. Öffne auf dem Host im Browser `https://docker.local:9443/`. Falls der Name im Labornetz nicht aufgelöst wird, nutze die IP-Adresse der VM mit Port `9443`.
2. Öffne in Portainer die lokale Docker-Umgebung. Prüfe, ob die Übersicht für Stacks und Container erreichbar ist.
3. Lege für DBP den Stack aus der [Inventar-Anleitung](Inventar/README.md) an. Er erhält ein eigenes Volume. Port `8112` ist für die DBP-Oberfläche vorgesehen. Für den Wiederherstellungstest kommt ein zweiter Stack auf Port `8113` hinzu.

Die DB2-Warenwirtschaft verwendet Port `8110`. Bei einem schon eingerichteten Stack oder einem anderweitig belegten Port legst du den tatsächlich verwendeten Port über `DBP_HTTP_PORT` fest.

## VM bei Bedarf neu aufsetzen

Für Hyper-V, Debian, Docker und Portainer kannst du die DB2-Gesamtanleitung verwenden. Folge ihr bis zur eingerichteten Portainer-Oberfläche und wechsle dann zur DBP-Inventar-Anleitung. Für das PHP-Fundbüro findest du im selben DB2-Dokument die SMB-Freigabe. [DB2-Gesamtanleitung](https://github.com/stoykow/db2/blob/main/00-anleitung-debian-docker-portainer.md) · [SMB-Freigabe](https://github.com/stoykow/db2/blob/main/00-anleitung-debian-docker-portainer.md#smb-freigabe-einrichten)

Verwende bei einem vollständigen Neuaufbau für Debian und die Portainer-Ersteinrichtung den Benutzer `docker`. In den DB2-Beispielen ersetzt du `kurs` durch deinen tatsächlichen Debian-Benutzer. Richte das Samba-Konto für denselben Benutzer ein und passe `valid users` sowie `admin users` im Freigabeblock an. Verwende für vorhandene Systeme die bereits eingerichteten Konten. [DBP-Zugangsdaten](zugangsdaten.md)

## SMB-Freigabe verwenden

Auf dem Windows-Host öffnest du die Samba-Freigabe der Docker-VM über `\\docker.local\docker`. In einer neuen DBP-VM meldest du dich als `docker\docker` an. Die Freigabe führt zum Verzeichnis `/srv/docker` auf Debian. Von dort können die Stacks die Projektdateien verwenden. [SMB-Freigabe in der DB2-Gesamtanleitung](https://github.com/stoykow/db2/blob/main/00-anleitung-debian-docker-portainer.md#smb-freigabe-einrichten)

## Quellen und Hilfsmittel

- Die öffentlich vorgesehene DB2-Gesamtanleitung für die Basis-VM.
- KI-gestützte Anpassung der Schritte für DBP.
