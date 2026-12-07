---
lang: de-DE
title: "DBP-Docker-VM mit Debian und Portainer"
subtitle: "Hyper-V, MariaDB, phpMyAdmin und SMB für das DBP-Labor"
module: "Datenbanken und Programmieren"
toc: true
---

# DBP-Docker-VM einrichten

Wir setzen eine Debian-VM unter Hyper-V auf. Docker betreibt MariaDB und phpMyAdmin als Container. Portainer verwaltet die Container. Du öffnest **Portainer und phpMyAdmin im Browser auf dem Windows-Host**, also auf dem Rechner mit dem Hyper-V-Manager.

| Was du öffnest | Wofür es da ist | Adresse im Beispiel |
|---|---|---|
| Portainer | Stack einfügen, starten und ansehen | `https://dbp-docker.local:9443` |
| phpMyAdmin | Datenbank öffnen, Tabellen ansehen und SQL ausführen | `http://dbp-docker.local:8112` |
| MariaDB | Speichert die Tabellen und verarbeitet SQL | `mariadb:3306` innerhalb des Stacks |
| SMB-Freigabe docker | Projektordner und Dateien im Windows-Explorer bearbeiten | `\\dbp-docker.local\docker` |

Voraussetzungen sind ein Windows-Host mit verfügbarem Hyper-V, Berechtigung zum Anlegen einer VM und Internetzugang in der VM für Debian-Pakete und Container-Images. Für das Grundlabor brauchst du eine Debian-VM am **Default Switch**. Der Windows-Host dient als Client. Verwende die Webdienste innerhalb dieses lokalen Übungsaufbaus und halte den Default Switch als einzigen VM-Adapter bei.

**Einstieg mit vorhandener VM:** Wenn Debian, Docker und Portainer schon laufen, spring zum [DBP-Stack](#dbp-stack-in-portainer-bereitstellen). Ist der Stack bereits eingerichtet, beginne mit dem [Inventarcheck in phpMyAdmin](#phpmyadmin-öffnen-und-inventar-prüfen). Für den Dateiaustausch steht die [SMB-Freigabe](#smb-freigabe-einrichten) bereit.

Die VM heißt in Hyper-V und in Debian `dbp-docker`. Über Avahi ist sie im Beispiel als `dbp-docker.local` erreichbar. `docker` ist weiterhin der Laborbenutzer und der Name der SMB-Freigabe. Verwende bei einer vorhandenen VM ihre aktuelle Adresse und ihr eingerichtetes Konto.

## Debian in Hyper-V einrichten

### ISO besorgen

Lade auf dem Windows-Host das **Debian-13-netinst-ISO für amd64** von der [Debian-Downloadseite](https://www.debian.org/distrib/netinst) herunter. Speichere die ISO vollständig lokal. Der kleine Debian-Installer lädt während der Installation weitere Pakete.

### VM anlegen

1. Öffne im Hyper-V-Manager **Neu → Virtueller Computer**. Vergib den Namen **dbp-docker**.
2. Wähle **Generation 2**, **4096 MB RAM**, **Default Switch** und eine neue virtuelle Festplatte mit **40 GB**. Stelle unter **Prozessor** zwei virtuelle Prozessoren ein.
3. Binde das Debian-ISO als Startmedium ein. Wähle unter **Sicherheit** für Secure Boot die Vorlage **Microsoft UEFI Certificate Authority**.
4. Öffne vor dem ersten Start bei **dbp-docker** die **Einstellungen → Verwaltung → Prüfpunkte**. Entferne den Haken bei **Automatische Prüfpunkte verwenden** und bestätige mit **OK**. Lass die Option **Prüfpunkte aktivieren** eingeschaltet, damit du bei Bedarf einen manuellen Prüfpunkt anlegen kannst.
5. Starte die VM über **Verbinden → Starten**. Drücke bei der Aufforderung zum Start vom ISO rechtzeitig eine Taste.

### Debian installieren

1. Wähle **Graphical install** und stelle Sprache, Standort und Tastatur ein. Lass die Netzwerkkonfiguration am Default Switch automatisch durchführen.
2. Trage als Rechnernamen **dbp-docker** ein und lass das Domain-Feld leer. Hyper-V-Name und Debian-Hostname sind getrennt. Wir verwenden denselben Namen für beide.
3. Lass bei einer Neuinstallation das **Root-Passwort leer** und lege das normale Konto **docker** an. Verwende die [DBP-Laborzugangsdaten](zugangsdaten.md) für deine isolierte Übungs-VM. Debian richtet so die Verwaltung über `sudo` für das erste Konto ein.
4. Wähle die geführte Partitionierung auf der neu angelegten **virtuellen Festplatte** und „Alle Dateien auf eine Partition“. Bestätige das Schreiben der Änderungen.
5. Wähle einen Debian-Spiegelserver. Lass das Proxy-Feld leer, sofern kein Proxy vorgegeben ist.
6. Wähle **SSH server** und **Standard-Systemwerkzeuge** aus. Entferne die Haken bei **Debian desktop environment**, **web server** und den übrigen Optionen. Der Installer richtet den SSH-Server direkt ein.

   ![Debian-Softwareauswahl mit Haken bei SSH server und Standard-Systemwerkzeuge](assets/debian-softwareauswahl-ssh.png)

7. Starte Debian neu und melde dich mit **docker** an. Wenn der Installer wieder erscheint, entferne die ISO aus dem virtuellen DVD-Laufwerk.

Auf der **Debian-Konsole** prüfen:

```bash
whoami
hostname
sudo whoami
```

`whoami` soll `docker` und `hostname` soll `dbp-docker` ausgeben. `sudo whoami` soll `root` ausgeben. Bei der Passwortabfrage gibst du das Passwort deines normalen Debian-Kontos ein.

**Falls du bereits ein Root-Passwort gesetzt hast und sudo fehlt:** Gib `su -` ein und nutze das Debian-Root-Passwort. Führe als Root den folgenden Block aus. Ersetze `docker` durch dein tatsächliches normales Konto, falls es anders heißt.

```bash
apt update
apt install -y sudo
usermod -aG sudo docker
exit
```

Anschließend vollständig abmelden und als normales Konto neu anmelden. Erst weitergehen, wenn `sudo whoami` funktioniert.

### Avahi installieren und per SSH verbinden

Aktualisiere auf der **Debian-Konsole in Hyper-V** zuerst die Paketlisten. Installiere dann als erstes zusätzliches Paket Avahi.

```bash
sudo apt update
sudo apt install -y avahi-daemon
```

Avahi veröffentlicht den Debian-Namen `dbp-docker.local` im lokalen Netz.

Öffne auf dem Windows-Host die **Eingabeaufforderung**. Drücke **Windows-Taste + R**, gib `cmd` ein und bestätige mit **Enter**. Verbinde dich mit der VM:

```cmd
ssh docker@dbp-docker.local
```

Beim ersten Verbindungsaufbau zeigt SSH den Fingerabdruck der VM an. Prüfe ihn an der Debian-Konsole in Hyper-V mit `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`. Wenn die Fingerabdrücke übereinstimmen, tippe **`yes`** vollständig ein und drücke **Enter**.

```text
The authenticity of host 'dbp-docker.local (...)' can't be established.
ED25519 key fingerprint is SHA256:...
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
```

Melde dich mit deinem Debian-Passwort an. Wenn dein Debian-Benutzer anders heißt, ersetze `docker` im Befehl. Prüfe nach der Anmeldung mit `hostname`, ob `dbp-docker` ausgegeben wird.

Falls Windows den Namen `dbp-docker.local` nicht auflösen kann, zeige die IPv4-Adresse an der Debian-Konsole mit `ip -4 -br addr` an. Verwende die IPv4-Adresse des VM-Netzadapters anstelle von `dbp-docker.local`. Falls die Verbindung abgelehnt wird, prüfe an der Debian-Konsole mit `systemctl status ssh`, ob der SSH-Dienst läuft.

## Docker Engine installieren

Führe die folgenden Befehle in deiner geöffneten **SSH-Sitzung** aus. Installiere die Werkzeuge, die du für die Docker-Paketquelle und die weiteren Schritte brauchst.

```bash
sudo apt install -y ca-certificates curl nano
```

Richte anschließend die offizielle Docker-Paketquelle ein.

```bash
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL \
  https://download.docker.com/linux/debian/gpg \
  -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
```

Kopiere den nächsten Block **komplett bis zur letzten Zeile `EOF`**. Die Zeile `Suites` wird auf Debian automatisch mit dem richtigen Versionsnamen ergänzt.

```bash
sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
```

```bash
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io
sudo apt install -y docker-buildx-plugin
sudo apt install -y docker-compose-plugin
```

Führe die Zeilen nacheinander aus. Jede Zeile ist ein eigener Befehl. Gehe erst zur Kontrolle weiter, wenn alle Installationsbefehle erfolgreich waren.

```bash
sudo systemctl enable --now docker
sudo docker run --rm hello-world
sudo docker compose version
```

**Kontrolle:** Du siehst `Hello from Docker!` und anschließend eine Compose-Version.

## Portainer starten

Lege Portainer einmal auf Debian an. Kopiere den gesamten Block. Der Backslash `\` am Zeilenende setzt den Befehl `sudo docker run` in der nächsten Zeile fort.

```bash
sudo docker volume create portainer_data
sudo docker run -d \
  --name portainer \
  --restart=always \
  -p 9443:9443 \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v portainer_data:/data \
  portainer/portainer-ce:lts
sudo docker ps --filter name=portainer
```

Öffne auf dem Windows-Host **`https://dbp-docker.local:9443`**. Portainer verwendet bei der Ersteinrichtung ein selbstsigniertes Zertifikat. Prüfe bei einer Zertifikatsmeldung, ob du wirklich die Adresse deiner eigenen VM geöffnet hast, und halte dich an die Vorgaben der Lehrkraft für den Laborzugriff.

1. Lege das Portainer-Administratorkonto für den Neuaufbau unter dem Namen `docker` an. [DBP-Laborzugangsdaten](zugangsdaten.md) Falls Portainer einen **Setup token** verlangt, führe diesen Befehl auf Debian aus:

   ```bash
   sudo docker logs --tail 80 portainer
   ```

   Suche in der Ausgabe nach der letzten Zeile mit `setup_token=`. Kopiere den Wert hinter dem Gleichheitszeichen in das Feld **Setup token**.

2. Falls **Set up Edge Compute** erscheint, lass **Enable Edge Compute features** ausgeschaltet und klicke auf **Skip**. Portainer verwaltet Docker direkt auf deiner Debian-VM. Edge Compute ist für entfernte Docker-Umgebungen gedacht.
3. Wähle **Get Started** und öffne die lokale Docker-Umgebung **local**.
4. Unter **Containers** siehst du den Container **portainer**.

Das Volume `portainer_data` bewahrt Portainers Einstellungen auf. Über die lokale Datei `/var/run/docker.sock` kann Portainer Container in dieser VM starten und stoppen.

### Wenn die Ersteinrichtung abläuft

Wenn auf der Seite **New Portainer Installation** die Meldung **„timed out for security purposes“** erscheint, ist das Zeitfenster für die Ersteinrichtung abgelaufen. Starte im DBP-Labor die Debian-VM neu. Portainer startet dabei automatisch wieder.

![Portainer meldet, dass das Zeitfenster für die Ersteinrichtung abgelaufen ist](assets/portainer-einrichtung-abgelaufen.png)

1. Starte die Debian-VM in deiner SSH-Sitzung neu:

   ```bash
   sudo reboot
   ```

   Die VM startet neu. Dabei wird deine SSH-Verbindung getrennt.

2. Warte etwa **eine Minute**. Verbinde dich dann in der **Windows-Eingabeaufforderung** erneut per SSH und melde dich mit deinem Debian-Passwort an:

   ```cmd
   ssh docker@dbp-docker.local
   ```

   Verwende deinen Debian-Benutzernamen, falls er anders lautet.

3. Lies in der neuen SSH-Sitzung den aktuellen Setup-Token aus den Portainer-Logs aus:

   ```bash
   sudo docker logs --tail 80 portainer
   ```

   Suche die neueste Zeile mit `setup_token=` und kopiere den Wert hinter dem Gleichheitszeichen.

4. Lade im Browser **`https://dbp-docker.local:9443`** neu. Füge den aktuellen Token im Feld **Setup token** ein und schließe die Einrichtung des Administratorkontos `docker` innerhalb von fünf Minuten nach dem Portainer-Start ab. Falls Portainer bereits die Anmeldeseite zeigt, melde dich mit dem angelegten Administratorkonto an.

[Portainer-Hilfe zur abgelaufenen Ersteinrichtung](https://docs.portainer.io/faqs/installing/your-portainer-instance-has-timed-out-for-security-purposes-error-fix) · [Portainer-Hilfe zum Setup-Token](https://docs.portainer.io/faqs/installing/setup-token)

## DBP-Stack in Portainer bereitstellen

1. Öffne Portainer unter `https://dbp-docker.local:9443/`. Wähle **Stacks → Add stack → Web editor** und gib dem Stack den Namen `dbp`.
2. Lade die [DBP-Stack-Datei](Inventar/stack.yaml) aus dem Repository herunter und kopiere ihren Inhalt in den Webeditor.
3. Trage unter **Environment variables** die zentralen Variablen `DBP_LAB_BENUTZER` und `DBP_LAB_PASSWORT` ein. Der Standardbenutzer ist `docker`. Bei abweichendem oder belegtem Port setze zusätzlich `DBP_HTTP_PORT` auf einen freien Port. [DBP-Laborzugangsdaten](zugangsdaten.md)
4. Wähle **Deploy the stack**. Warte, bis MariaDB bereit ist und der Dienst `phpmyadmin` läuft.

Der Browser erreicht phpMyAdmin am veröffentlichten Port `8112`. Im Stack-Netz verbindet sich phpMyAdmin über `mariadb:3306` mit dem Datenbankdienst. Das Volume `mariadb_daten` bewahrt die Daten über Neustarts hinweg. Bei einem bereits initialisierten Volume gelten die eingerichteten Zugangsdaten.

## phpMyAdmin öffnen und Inventar prüfen

1. Öffne auf dem Windows-Host `http://dbp-docker.local:8112/` oder die für deine VM zugewiesene Adresse. Melde dich mit dem Kurskonto aus dem Stack an.
2. Wähle links `dbp`. Importiere [01-inventar.sql](Inventar/sql/01-inventar.sql) im Reiter **Importieren** im SQL-Format, falls die Starttabellen noch fehlen.
3. Öffne den Reiter **SQL** und führe diese Abfragen aus:

```sql
SELECT DATABASE() AS datenbank;
SELECT COUNT(*) AS geraete FROM geraet;
SELECT COUNT(*) AS standorte FROM standort;
```

Im frischen Labor sind die Ergebnisse `dbp`, fünf Geräte und vier Standorte. Damit ist das Inventar für die [Vormittagspraxis von Tag 01](Inventar/tag01/03-vormittagspraxis-labor-und-joins.md) bereit.

## SMB-Freigabe einrichten

Über die Freigabe **`docker`** bearbeitest du im Windows-Explorer Dateien unter **`/srv/docker`** auf Debian. Richte die Freigabe einmal pro VM ein. Wenn du sie schon nutzt, prüfe den Zugriff im [Windows-Explorer](#projektordner-im-windows-explorer-anlegen).

### Samba installieren und Projektordner anlegen

Führe die Befehle auf **Debian** mit deinem normalen Benutzerkonto aus, zum Beispiel in der SSH-Sitzung aus der Windows-Eingabeaufforderung. Mit `whoami` siehst du deinen Debian-Benutzernamen.

```bash
sudo apt update
sudo apt install -y samba smbclient
LAB_BENUTZER=$(id -un)
if [ ! -d /srv/docker ]; then
  sudo install -d -m 0755 \
    -o "$LAB_BENUTZER" /srv/docker
fi
```

Lege ein Samba-Konto für denselben Benutzernamen an. Gib das zugewiesene SMB-Übungspasswort ein und bestätige es. [DBP-Laborzugangsdaten](zugangsdaten.md) Wenn für deinen Debian-Benutzer bereits ein Samba-Konto mit bekanntem Passwort existiert, verwende dieses Konto weiter.

```bash
sudo smbpasswd -a "$(id -un)"
```

### Schreibfreigabe mit Vollzugriff einrichten

Sichere die vorhandene Samba-Konfiguration und öffne sie im Editor. Wenn die Sicherung schon existiert, behalte sie bei, indem du die Rückfrage nach dem Überschreiben mit `n` beantwortest.

```bash
sudo cp -i /etc/samba/smb.conf \
  /etc/samba/smb.conf.vor-docker
sudo nano /etc/samba/smb.conf
```

Ergänze im vorhandenen Abschnitt **`[global]`** die folgenden Einstellungen oder korrigiere die schon vorhandenen Zeilen. Schreibe `mandatory` vollständig.

```ini
    server min protocol = SMB2_02
    server signing = mandatory
```

Füge am Ende der Datei den Block **`[docker]`** ein. Wenn er bereits vorhanden ist, bearbeite diesen Block. Ersetze in **beiden Benutzerzeilen** `docker` durch deinen Debian-Benutzernamen, falls er anders lautet.

```ini
[docker]
    path = /srv/docker
    browseable = yes
    read only = no
    guest ok = no
    valid users = docker
    admin users = docker
    inherit owner = yes
    create mask = 0644
    force create mode = 0644
    directory mask = 0755
    force directory mode = 0755
    wide links = no
```

`valid users` lässt dein Konto auf die Freigabe. `admin users` gibt diesem Konto **Vollzugriff auf `/srv/docker` und seine Unterordner**. Du kannst damit auch Projektdateien bearbeiten, die auf Debian einem Container-Benutzer gehören. Neu über SMB angelegte Dateien und Ordner übernehmen den Besitzer des übergeordneten Verzeichnisses. Die Freigabe ist für deine eigene Labor-VM gedacht. Der Datenbankserver verwendet sein Docker-Volume weiter. SQL- und CSV-Exporte kannst du im Projektordner ablegen.

Speichere in nano mit **Strg + O**, **Enter** und **Strg + X**. Prüfe die Konfiguration und starte Samba. Die Befehle nach `&&` laufen nur weiter, wenn der vorherige Schritt erfolgreich war.

```bash
sudo testparm -s &&
  sudo systemctl enable --now smbd &&
  sudo systemctl restart smbd
```

```bash
sudo systemctl status smbd --no-pager
```

In der Ausgabe sollte `active (running)` stehen.

### Projektordner im Windows-Explorer anlegen

1. Öffne auf dem **Windows-Host** den Datei-Explorer. Gib in die Adresszeile `\\dbp-docker.local\docker` ein und drücke **Enter**.
2. Wähle bei Bedarf **Anderes Konto verwenden**. Gib als Benutzer zum Beispiel `dbp-docker\docker` und als Passwort dein **SMB-Passwort** an. Verwende bei einem anderen Host- oder Benutzernamen deine eigenen Angaben.
3. Erstelle in der Freigabe den Ordner **webseite** und darin den Unterordner **html**. So entsteht auf Debian **`/srv/docker/webseite/html`**.
4. Lege in `html` eine `smb-test.txt` an. Schreibe eine Zeile hinein und speichere sie.

Prüfe auf Debian, ob der Inhalt aus dem Explorer angekommen ist.

```bash
cat /srv/docker/webseite/html/smb-test.txt
```

Prüfe anschließend im Explorer, ob du die Testdatei umbenennen und löschen kannst.

Für dein nächstes Projekt kannst du dort zum Beispiel eine `index.html` ablegen. Später kann ein Webcontainer den Ordner `/srv/docker/webseite/html` als Projektverzeichnis einbinden. Lege weitere Projekte als eigene Unterordner direkt unter `docker` an.

### Wenn die Freigabe nicht aufgeht

- Wenn Windows den Namen `dbp-docker.local` nicht auflöst, nutze im Explorer `\\IP-DER-VM\docker` mit der aktuellen Debian-IPv4-Adresse am Default Switch.
- Wenn die Anmeldung fehlschlägt, prüfe beide Benutzerzeilen in `[docker]` und das SMB-Passwort. Teste die Anmeldung direkt auf Debian mit dem folgenden Befehl.

```bash
smbclient //127.0.0.1/docker \
  -U "$(id -un)" -c 'ls'
```

## Vorhandene VM für DBP umbenennen (optional)

Wenn du eine bestehende VM ausschließlich als DBP-Labor weiterverwendest, kannst du sie umbenennen. Wenn dieselbe VM weiterhin als DB2-Labor genutzt wird, verwende ihre bisherige Adresse.

1. Benenne die VM im Hyper-V-Manager in `dbp-docker` um. Dieser Anzeigename ändert den Namen innerhalb von Debian nicht.
2. Führe in der Debian-Konsole aus:

   ```bash
   sudo hostnamectl set-hostname dbp-docker
   sudo nano /etc/hosts
   ```

3. Ersetze in der vorhandenen Zeile zu `127.0.1.1` den bisherigen Rechnernamen durch `dbp-docker`. Lasse die anderen Einträge bestehen. Prüfe danach mit `hostname` und `hostname -I` den Rechnernamen und die IPv4-Adresse.
4. Starte Avahi neu, falls es eingerichtet ist. Falls du Samba bereits nutzt, starte auch den Dienst `smbd` neu. Öffne danach Portainer, phpMyAdmin und die Freigabe mit der neuen Adresse. Die Stacks, Konten und Datenvolumes bleiben erhalten. [Debian-Hilfe zu hostnamectl](https://manpages.debian.org/trixie/systemd/hostnamectl.1.en.html)

## Wenn ein Schritt hängt

| Symptom | Das als Nächstes prüfen |
|---|---|
| Die VM bootet das ISO nicht | Ist das ISO eingebunden? Beim Start zügig eine Taste drücken. Bei Secure Boot die Vorlage für Linux prüfen. |
| `dbp-docker.local` funktioniert nicht | `hostname` und den Avahi-Dienst prüfen. Falls nötig, `dbp-docker.local` durch die aktuelle IPv4-Adresse der Debian-VM am Default Switch ersetzen. |
| `docker` oder `docker.service` fehlt | Zur Docker-Paketinstallation zurück und die erste Fehlermeldung beheben. |
| Portainer lädt nicht | Läuft `portainer` laut `sudo docker ps -a`? Probiere im Windows-Browser die aktuelle IPv4-Adresse der VM mit `https://` und Port `9443`. |
| phpMyAdmin bleibt unerreichbar | Im Stack prüfen, ob MariaDB und phpMyAdmin gestartet sind. Bei MariaDB zunächst die Container-Logs öffnen. Die erste Initialisierung dauert etwas. |
| Port 8112 ist bereits belegt | Setze in Portainer `DBP_HTTP_PORT` auf einen freien Port und verwende diesen im Browser. |
| `Access denied` bei phpMyAdmin | Benutzer `docker` und das beim ersten Start gesetzte Datenbankpasswort prüfen. Bei einem bestehenden Datenvolume gilt das ursprünglich gesetzte Passwort. |

## Quellen und Hilfsmittel

- Vorlage ist die [DB2-Gesamtanleitung](https://github.com/stoykow/db2/blob/main/00-anleitung-debian-docker-portainer.md) auf Basis der ITSL-Laboranleitung.
- [Debian-Installationshandbuch zur Softwareauswahl](https://www.debian.org/releases/trixie/amd64/ch06s03.de.html#pkgsel), [Docker Engine auf Debian](https://docs.docker.com/engine/install/debian/) und [Portainer CE auf Docker](https://docs.portainer.io/start/install-ce/server/docker/linux).
- [Debian-Paket für den SSH-Server](https://packages.debian.org/trixie/openssh-server) und [Debian-Dokumentation zu Avahi](https://manpages.debian.org/trixie/avahi-daemon/avahi-daemon.conf.5.en.html).
- [Portainer-Webeditor](https://docs.portainer.io/user/docker/stacks/add) und [Zeitüberschreitung bei der Portainer-Ersteinrichtung](https://docs.portainer.io/faqs/installing/your-portainer-instance-has-timed-out-for-security-purposes-error-fix).
- [MariaDB-Image und seine Variablen](https://mariadb.com/docs/server/server-management/automated-mariadb-deployment-and-administration/docker-and-mariadb/mariadb-server-docker-official-image-environment-variables) und [MariaDB-Healthcheck](https://mariadb.com/docs/server/server-management/automated-mariadb-deployment-and-administration/docker-and-mariadb/using-healthcheck-sh).
- [phpMyAdmin-Installation und Docker](https://docs.phpmyadmin.net/en/latest/setup.html#installing-using-docker).
- [Samba-Freigaben und Zugriffsrechte](https://manpages.debian.org/trixie/samba-common-bin/smb.conf.5.en.html) und [Samba-Konto mit smbpasswd](https://manpages.debian.org/trixie/samba-common-bin/smbpasswd.8.en.html).
- [Debian-Dokumentation zu gültigen Hostnamen](https://manpages.debian.org/trixie/manpages/hostname.7.en.html).
- KI-gestützte Übertragung und Anpassung der Anleitung für das DBP-Labor.
