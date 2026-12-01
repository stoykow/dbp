---
lang: de-DE
title: "MariaDB und HeidiSQL in einer Windows-VM"
subtitle: "Installationshandout für das DBP-Labor"
module: "Datenbanken und Programmieren"
toc: true
---

# MariaDB und HeidiSQL in einer Windows-VM

Du richtest eine Windows-11-VM in Hyper-V ein. In der VM installierst du MariaDB als Windows-Dienst und HeidiSQL als Datenbankclient. Am Ende meldest du dich mit einem eigenen Kurskonto an und importierst das DBP-Geräteinventar.

## Aufbau und Voraussetzungen

In diesem Labor laufen Client und Datenbankserver im selben Windows-Gast. HeidiSQL verbindet sich dort über `127.0.0.1:3306` mit MariaDB. Der Hyper-V-Host verwaltet die VM. Die Windows-Anmeldung und die MariaDB-Anmeldung verwenden getrennte Konten.

| Du benötigst | Vorgabe für dieses Handout |
| --- | --- |
| Host | Rechner mit x64-Prozessor, aktivierter Hardwarevirtualisierung und Hyper-V-fähiger Windows-Edition, zum Beispiel Windows 11 Pro oder Enterprise |
| Berechtigungen | Rechte zum Verwalten von Hyper-V auf dem Host und lokale Installationsrechte im Gast |
| Installationsmedium | Windows-11-ISO für x64 aus dem Kurs. Falls du die ISO selbst besorgst, nimm das zur Kursumgebung passende Medium. |
| VM | Generation 2, zwei virtuelle Prozessoren, 8 GB RAM als Richtwert und eine dynamische VHDX mit 80 GB maximaler Größe |
| Netzwerk | Freigegebener virtueller Switch des Labors oder, falls vorhanden, `Default Switch` für den Download in der VM |

Microsoft nennt für eine Windows-11-VM mindestens zwei virtuelle Prozessoren, 4 GB RAM und 64 GB Datenträgergröße. Für Hyper-V müssen Secure Boot und das virtuelle TPM aktiviert sein. Stelle sicher, dass der Host nach der Zuweisung selbst noch genug Arbeitsspeicher und freien Speicherplatz hat. [Windows-11-Anforderungen für virtuelle Maschinen](https://learn.microsoft.com/de-de/windows/whats-new/windows-11-requirements) · [Windows-11-ISO herunterladen](https://www.microsoft.com/de-de/software-download/windows11)

## 1. Hyper-V auf dem Host prüfen

1. Suche im Startmenü des Hosts nach **Hyper-V-Manager**. Wenn sich der Manager öffnen lässt und dein lokaler Host erscheint, gehe zu Schritt 2.
2. Falls Hyper-V in einem freigegebenen Übungshost noch fehlt, öffne **Windows-Features aktivieren oder deaktivieren**. Wähle **Hyper-V** mit Plattform und Verwaltungstools und bestätige. Starte den Host nach der Aufforderung neu.
3. Öffne anschließend den Hyper-V-Manager. Wenn das Feature fehlt oder sich nicht aktivieren lässt, prüfe Windows-Edition und Hardwarevirtualisierung. Bei Windows Home nutze einen bereitgestellten Hyper-V-Host. [Hyper-V unter Windows installieren](https://learn.microsoft.com/de-de/windows-server/virtualization/hyper-v/get-started/install-hyper-v)

## 2. Die Windows-VM erstellen

1. Wähle im Hyper-V-Manager deinen Host. Starte **Aktion → Neu → Virtueller Computer**.
2. Vergib den Namen `DBP-MariaDB` und wähle **Generation 2**. Weise den Arbeitsspeicher zu und verbinde die VM mit dem vorgesehenen virtuellen Switch.
3. Erstelle eine neue virtuelle Festplatte im Format VHDX. Verwende für dieses Handout 80 GB Maximalgröße. Wähle im Assistenten die Windows-11-ISO als Startmedium. Falls die VM danach ohne ISO angelegt ist, hänge sie in den VM-Einstellungen am virtuellen DVD-Laufwerk ein.
4. Öffne vor dem ersten Start die Einstellungen der ausgeschalteten VM. Setze unter **Prozessor** mindestens zwei virtuelle Prozessoren. Aktiviere unter **Sicherheit** den sicheren Start mit der Vorlage **Microsoft Windows** sowie das **Trusted Platform Module**.
5. Öffne **Verbinden**, starte die VM und bestätige bei Bedarf die Aufforderung zum Start von der DVD. Wähle im Windows-Setup Sprache und Tastaturlayout und starte die Installation. Wähle, falls danach gefragt wird, die für den Kurs vorgesehene Windows-Edition und verwende die bereitgestellten Lizenzangaben.
6. Wähle bei der Datenträgerauswahl den nicht zugewiesenen Speicherplatz der in Schritt 3 neu erstellten VHDX. Führe die Installation und die Ersteinrichtung mit dem vorgesehenen Windows-Konto zu Ende. Lasse beim ersten Neustart die Aufforderung zum DVD-Start verstreichen.
7. Melde dich im Gast an. Entferne nach abgeschlossener Installation bei Bedarf die ISO aus dem virtuellen DVD-Laufwerk. Prüfe, ob der nächste Start von der virtuellen Festplatte funktioniert.

**Kontrolle:** Windows startet bis zum Desktop der VM. Die VM kann bei Bedarf die Downloadseiten für MariaDB und HeidiSQL aufrufen. [Virtuellen Computer im Hyper-V-Manager erstellen](https://learn.microsoft.com/de-de/windows-server/virtualization/hyper-v/get-started/create-a-virtual-machine-in-hyper-v)

## 3. MariaDB in der VM installieren

1. Öffne im Windows-Gast die MariaDB-Downloadseite. Wähle **Community Server**, den 11.8-Zweig passend zum DBP-Labor, **MS Windows x64** und das MSI-Paket. Wenn der Kurs ein geprüftes MSI vorgibt, verwende dieses Paket. [MariaDB Community Server herunterladen](https://mariadb.com/downloads/)
2. Starte das MSI innerhalb der VM. Lass unter **Custom Setup** den Server, die Clientprogramme und **Database instance** aktiviert. Wenn die Komponente HeidiSQL angeboten wird, kannst du sie gleich mit installieren.
3. Setze im Assistenten ein separates Administrationspasswort für das Datenbankkonto `root`. Lass den Fernzugriff für `root` und die Option für anonyme Benutzer deaktiviert.
4. Aktiviere **Install as service** mit dem Dienstnamen `MariaDB`. Aktiviere **Enable networking** für TCP/IP und trage `3306` ein. Die vorgeschlagenen InnoDB-Einstellungen reichen für die Übung.
5. Beende die Installation. Öffne PowerShell **in der VM** und prüfe den Dienst.

```powershell
Get-Service -Name MariaDB
```

Erwartet wird der Zustand `Running`. Wenn du im Assistenten einen anderen Dienstnamen vergeben hast, verwende ihn in den folgenden Befehlen. [MariaDB-MSI und Installationsoptionen](https://mariadb.com/docs/server/server-management/install-and-upgrade-mariadb/installing-mariadb/binary-packages/installing-mariadb-msi-packages-on-windows)

## 4. MariaDB auf die VM-interne Loopback-Adresse begrenzen

HeidiSQL greift in diesem Aufbau über die IPv4-Loopback-Adresse `127.0.0.1` auf MariaDB zu. Damit der Dienst nur dort Verbindungen entgegennimmt, prüfst du die Abhöradresse.

```powershell
Get-NetTCPConnection -LocalPort 3306 -State Listen |
    Select-Object LocalAddress, LocalPort, OwningProcess
```

Falls MariaDB bereits auf `127.0.0.1:3306` und nur auf Loopback lauscht, kannst du zum nächsten Abschnitt weitergehen. Wenn der Dienst beispielsweise auf `0.0.0.0` lauscht, passe die Bind-Adresse an.

1. Ermittle in der VM die aktive Konfiguration über die Dienstdefinition. In der Ausgabe steht der Pfad zur EXE und beim MSI-Dienst üblicherweise der Parameter `--defaults-file` mit dem Pfad zur `my.ini`. Wenn kein Pfad angegeben ist, prüfe die vom MSI verwendete `my.ini` im Datenverzeichnis.

   ```powershell
   Get-CimInstance Win32_Service -Filter "Name='MariaDB'" |
       Select-Object Name, StartMode, PathName
   ```

2. Lege eine Sicherungskopie der ermittelten `my.ini` an. Öffne die Datei mit einem als Administrator gestarteten Texteditor. Ergänze im vorhandenen Serverabschnitt `[mysqld]` die folgende Zeile oder ersetze den bisherigen Wert von `bind-address`.

   ```ini
   bind-address=127.0.0.1
   ```

3. Speichere die Datei. Starte den Dienst in einer als Administrator geöffneten PowerShell **in der VM** neu und prüfe Verbindung und Abhöradresse.

   ```powershell
   Restart-Service -Name MariaDB
   Test-NetConnection -ComputerName 127.0.0.1 -Port 3306
   Get-NetTCPConnection -LocalPort 3306 -State Listen |
       Select-Object LocalAddress, LocalPort
   ```

**Kontrolle:** `TcpTestSucceeded` ist `True`, die MariaDB-Abhöradresse ist `127.0.0.1`. Für diesen Aufbau brauchst du keine eingehende Freigabe am Windows-Host oder am Gast. [MariaDB-TCP-Einstellungen im Windows-Installer](https://mariadb.com/docs/server/server-management/install-and-upgrade-mariadb/installing-mariadb/binary-packages/installing-mariadb-msi-packages-on-windows)

## 5. HeidiSQL starten und die Einrichtungssitzung anlegen

Wenn HeidiSQL bereits über das MariaDB-MSI installiert wurde, starte es im Gast über das Startmenü. Andernfalls lade den **Windows x64 Installer** von HeidiSQL herunter und installiere ihn in derselben VM. [Offizieller HeidiSQL-Download](https://www.heidisql.com/download.php)

Öffne die Sitzungsverwaltung, wähle **Neu** und lege die Sitzung `DBP-Einrichtung` an:

| Feld in HeidiSQL | Eingabe |
| --- | --- |
| Netzwerktyp | MariaDB/MySQL über TCP/IP, häufig **MariaDB or MySQL (TCP/IP)** |
| Hostname/IP | `127.0.0.1` |
| Port | `3306` |
| Benutzer | `root` |
| Passwort | Das im MariaDB-MSI gesetzte Datenbankpasswort |
| Datenbank | Bei der Einrichtung leer lassen |

Klicke auf **Öffnen**. Füge den folgenden Block in den Reiter **Abfrage** ein und führe ihn mit **F9** aus. Nutze diesen Reiter auch für die weiteren SQL-Blöcke im Handout.

```sql
SELECT VERSION() AS serverversion, @@port AS tcp_port;
SHOW GLOBAL VARIABLES LIKE 'bind_address';
```

Erwartet werden eine MariaDB-Version aus dem gewählten Zweig, der Port `3306` und als Bind-Adresse `127.0.0.1`. [HeidiSQL-Hilfe zu Sitzungen und Abfragen](https://www.heidisql.com/help.php)

## 6. Datenbank und Kurskonto anlegen

Führe den folgenden Block einmal in der Einrichtungssitzung aus. Ersetze den Platzhalter durch das zugewiesene DBP-Übungspasswort. [Zentrale DBP-Zugangsdaten](https://github.com/stoykow/dbp/blob/main/zugangsdaten.md) Wenn das Konto in einer bestehenden VM schon existiert, nutze das dazugehörige Passwort oder kläre den Bestand mit der Lernbegleitung.

```sql
CREATE DATABASE IF NOT EXISTS dbp
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

CREATE USER IF NOT EXISTS 'docker'@'127.0.0.1'
    IDENTIFIED BY 'DBP_UEBUNGSPASSWORT_EINSETZEN';

GRANT ALL PRIVILEGES ON dbp.* TO 'docker'@'127.0.0.1';

SHOW GRANTS FOR 'docker'@'127.0.0.1';
```

Die Vergabe gilt für die Übungsdatenbank `dbp`. Damit kann das Kurskonto dort unter anderem Tabellen, Views und Routinen für die Übungen anlegen. Schließe die Einrichtungssitzung und lege eine zweite Sitzung `DBP-Uebung` an. Verwende denselben Host und Port, den Benutzer `docker` und dessen Übungspasswort.

Wähle in HeidiSQL `dbp` und prüfe die Anmeldung:

```sql
SELECT CURRENT_USER() AS kurskonto, DATABASE() AS datenbank;
```

**Kontrolle:** `kurskonto` ist `docker@127.0.0.1` und `datenbank` ist `dbp`. Verwende diese Sitzung für die SQL-Übungen. Nimm in Befundprotokolle nur Kontoname und Serverdaten auf.

## 7. Dateien per SMB übertragen (optional)

Wenn du Dateien zwischen dem Windows-Host und der Windows-VM austauschen möchtest, lege in der VM einen Transferordner für SQL-Dateien, CSV-Dateien und Übungsexporte an. Port `445` dient der Dateifreigabe. MariaDB bleibt an `127.0.0.1:3306` in der VM. Die Debian-Docker-VM nutzt für denselben Zweck Samba. [SMB in der DB2-Docker-Anleitung](https://github.com/stoykow/db2/blob/main/00-anleitung-debian-docker-portainer.md#smb-freigabe-einrichten)

### Freigabe und Konto in der VM einrichten

1. Verwende einen freigegebenen virtuellen Switch, über den der Host die VM im eigenen Labornetz erreicht. Ermittle mit `ipconfig` die IPv4-Adresse der VM und am Host die IPv4-Adresse des zugehörigen Hostadapters. Beim `Default Switch` ist der Hostadapter häufig `vEthernet (Default Switch)`.
2. Öffne in der VM die 64-Bit-Windows-PowerShell als Administrator. Prüfe `Get-Service -Name LanmanServer`. Ist der Windows-Dienst **Server** beendet und die Freigabe für dein Labor vorgesehen, starte ihn mit `Start-Service -Name LanmanServer`.
3. Lege in der frischen VM ein lokales Standardkonto `docker` für SMB an. Gib bei der Abfrage das zugewiesene SMB-Übungspasswort ein. Falls das Konto bereits als Standardkonto vorhanden ist, verwende es und überspringe `New-LocalUser`. [Zentrale DBP-Zugangsdaten](https://github.com/stoykow/dbp/blob/main/zugangsdaten.md)

```powershell
$passwort = Read-Host 'SMB-Passwort für docker' -AsSecureString
New-LocalUser -Name 'docker' -Password $passwort
```

4. Erstelle den Ordner und gewähre diesem Konto Änderungsrechte im Dateisystem und in der Freigabe. Führe diesen Block für einen neuen Übungsordner aus.

```powershell
$ordner = 'C:\DBP-Transfer'
$konto = "$env:COMPUTERNAME\docker"
New-Item -ItemType Directory -Path $ordner
icacls.exe $ordner /grant "${konto}:(OI)(CI)M"
New-SmbShare -Name 'DBP-Transfer' -Path $ordner -ChangeAccess $konto
Get-SmbShareAccess -Name 'DBP-Transfer'
```

**Kontrolle:** Die Freigabe zeigt das Konto der VM mit Änderungsrecht. Der freigegebene Ordner enthält Übungsdateien. Das MariaDB-Datenverzeichnis bleibt außerhalb der Freigabe. [Microsoft Learn zur SMB-Freigabe](https://learn.microsoft.com/powershell/module/smbshare/new-smbshare) · [Microsoft Learn zu NTFS-Rechten mit icacls](https://learn.microsoft.com/windows-server/administration/windows-commands/icacls)

### Zugriff vom Hyper-V-Host prüfen

1. Führe am Windows-Host den Test aus und gib die ermittelte IPv4-Adresse der VM ein.

```powershell
$gastIp = Read-Host 'IPv4-Adresse der Windows-VM'
Test-NetConnection -ComputerName $gastIp -Port 445
```

2. Wenn der Port trotz erreichbarer VM und laufendem Serverdienst blockiert ist, richte bei Freigabe durch die Lernbegleitung im Windows-Gast eine Regel nur für das ermittelte Adresspaar ein. Gib die konkreten IPv4-Adressen im Labornetz ein.

```powershell
$gastIp = Read-Host 'IPv4-Adresse der Windows-VM'
$hostIp = Read-Host 'IPv4-Adresse des Hyper-V-Hosts im Labornetz'
$regel = @{
    Name          = 'DBP-SMB-Host'
    DisplayName   = 'DBP-SMB vom Hyper-V-Host'
    Direction     = 'Inbound'
    Protocol      = 'TCP'
    LocalPort     = '445'
    LocalAddress  = $gastIp
    RemoteAddress = $hostIp
    Action        = 'Allow'
}
New-NetFirewallRule @regel
```

   Wiederhole den Porttest auf dem Host. Wenn sich die Adressen nach einem Neustart ändern, prüfe die Zuordnung erneut und passe die für das Labor angelegte Regel an. [Microsoft Learn zur Firewallregel](https://learn.microsoft.com/powershell/module/netsecurity/new-netfirewallrule) · [Microsoft Learn zu SMB über TCP](https://learn.microsoft.com/troubleshoot/windows-server/networking/direct-hosting-of-smb-over-tcpip)

3. Öffne am Windows-Host im Explorer `\\<IPv4-der-VM>\DBP-Transfer`. Ersetze den Platzhalter durch die konkrete Adresse. Bei der Anmeldung verwende `<Windows-Computername>\docker` und das SMB-Passwort. Den Computernamen des Gasts siehst du dort mit `hostname`.
4. Kopiere `01-inventar.sql` oder eine Testdatei in die Freigabe. Prüfe im Gast, ob die Datei unter `C:\DBP-Transfer` erscheint. Du kannst sie von dort in HeidiSQL öffnen.

## 8. Startdaten importieren und den Betrieb prüfen

1. Lade `01-inventar.sql` herunter. Wähle auf GitHub bei der Datei **Download raw file** und speichere sie als SQL-Datei in der VM. Alternativ nutze die bereitgestellte Datei aus den Kursunterlagen oder kopiere sie über den optionalen SMB-Transferordner. [DBP-Startdatei herunterladen](https://github.com/stoykow/dbp/blob/main/Inventar/sql/01-inventar.sql)
2. Öffne in HeidiSQL die Sitzung `DBP-Uebung` und aktiviere links `dbp`. Wähle **Datei → SQL-Datei ausführen**. Öffne die Startdatei mit dem Zeichensatz **UTF-8** und aktualisiere danach den Datenbankbaum. [SQL-Dateien mit HeidiSQL importieren](https://www.heidisql.com/help.php)
3. Prüfe den frischen Bestand. Wenn der Kurs bereits ein bearbeitetes Inventar bereitstellt, vergleiche mit dem dokumentierten Ausgangsstand.

```sql
USE dbp;

SELECT COUNT(*) AS standorte FROM standort;
SELECT COUNT(*) AS geraete FROM geraet;
SELECT COUNT(*) AS umzuege FROM umzug;

SELECT id, name
FROM standort
ORDER BY id;
```

**Sollwert:** Vier Standorte, fünf Geräte und null Umzugseinträge. Die Standortnamen `Büro Nord` und `Büro Süd` müssen lesbar sein.

Wenn die Einrichtung abgeschlossen ist, starte die VM kontrolliert neu. Prüfe anschließend erneut den Dienststart und öffne `DBP-Uebung`. Wiederhole die drei Zählabfragen. Damit weist du nach, dass MariaDB als Dienst startet und der Datenbestand erhalten bleibt.

## Typische Fehler eingrenzen

| Befund | Nächste Prüfung |
| --- | --- |
| Die VM bootet von der falschen Quelle. | DVD-Laufwerk, ISO und Boot-Reihenfolge in den VM-Einstellungen kontrollieren. |
| Das Windows-Setup meldet unzureichende Anforderungen. | Generation 2, vTPM, Secure Boot, Prozessoren und Datenträgergröße in Hyper-V prüfen. |
| MariaDB startet nach der Änderung der `my.ini` nicht. | Den Pfad aus der Dienstdefinition, die Serversektion und die zuletzt geänderte Zeile prüfen. Bei Bedarf die gesicherte Fassung zurückkopieren und den Dienst erneut starten. |
| Der Host erreicht die SMB-Freigabe nicht. | VM-Adresse, Hostadapter, Dienst `LanmanServer` und Port `445` prüfen. Bei erfolgreichem Porttest Konto, Freigabe- und NTFS-Rechte kontrollieren. |
| HeidiSQL meldet einen Verbindungsfehler. | MariaDB-Dienst und `Test-NetConnection` in der VM prüfen. Hostname, Port und TCP/IP-Typ in der Sitzung kontrollieren. |
| HeidiSQL meldet `Access denied`. | Server ist erreichbar. Kontoname, Passwort und den Hostanteil `127.0.0.1` im angelegten MariaDB-Konto prüfen. |
| `dbp` oder die Tabellen fehlen. | Mit `SELECT DATABASE();` die Auswahl prüfen. Bei fehlenden Tabellen Importmeldung beachten und den Datenbankbaum aktualisieren. |
| Umlaute in den Startdaten sind falsch. | Ursprüngliche SQL-Datei und beim Import gewählten Zeichensatz prüfen. Bei einem Wiederholungstest in einem frischen Übungsstand importieren. |

## Abschlussnachweis

Halte VM-Name, MariaDB-Version, Dienstname mit Status, TCP-Adresse, angemeldetes Kurskonto und die drei Zeilenzahlen fest. Ergänze eine kurze Beobachtung nach dem VM-Neustart. Die Datenbank `dbp` steht jetzt für die relationale SQL-Praxis zur Verfügung. In den DBP-Arbeitsblättern führst du die SQL-Blöcke in HeidiSQL im Reiter **Abfrage** aus.

## Quellen und Hilfsmittel

- Microsoft Learn für [Hyper-V](https://learn.microsoft.com/de-de/windows-server/virtualization/hyper-v/get-started/install-hyper-v), [virtuelle Maschinen](https://learn.microsoft.com/de-de/windows-server/virtualization/hyper-v/get-started/create-a-virtual-machine-in-hyper-v) und [Windows-11-Anforderungen](https://learn.microsoft.com/de-de/windows/whats-new/windows-11-requirements).
- MariaDB-Dokumentation zu [MSI-Installation, Datenbankdienst und Netzwerkoptionen](https://mariadb.com/docs/server/server-management/install-and-upgrade-mariadb/installing-mariadb/binary-packages/installing-mariadb-msi-packages-on-windows).
- HeidiSQL für [Download](https://www.heidisql.com/download.php), [Sitzungsverwaltung und SQL-Dateiimport](https://www.heidisql.com/help.php).
- [DBP-Geräteinventar als SQL-Startdatei](https://github.com/stoykow/dbp/blob/main/Inventar/sql/01-inventar.sql).
- [Microsoft Learn zu lokalen Windows-Benutzern](https://learn.microsoft.com/powershell/module/microsoft.powershell.localaccounts/new-localuser) und [SMB-Zugriffsrechten](https://learn.microsoft.com/powershell/module/smbshare/get-smbshareaccess).
- KI-gestützte Erstellung und Strukturierung des Installationshandouts.
