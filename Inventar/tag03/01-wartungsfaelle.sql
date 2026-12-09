-- Fiktive Wartungsfälle zur Nachmittagsaufgabe an Tag 03.
-- In der vorhandenen MariaDB-Datenbank dbp ausführen.
-- Ein erneuter Import erhält bereits vorhandene Zeilen mit derselben ID.

-- Wählt die vorhandene Übungsdatenbank für diese Verbindung.
USE dbp;
-- Liest und schreibt Text in UTF-8, zum Beispiel den Standort München.
SET NAMES utf8mb4;

-- Erstellt die Tabelle beim ersten Import. CREATE TABLE ändert die Struktur.
-- Die Übung mit START TRANSACTION und ROLLBACK folgt im Arbeitsblatt.
CREATE TABLE IF NOT EXISTS Tag03_Wartungsfall (
    -- Neue Fälle erhalten automatisch eine eindeutige ID.
    Fall_ID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Hostname VARCHAR(80) NOT NULL,
    Standort VARCHAR(80) NOT NULL,
    Kategorie VARCHAR(60) NOT NULL,
    -- Die drei Pflichtfelder speichern wahr (1) oder falsch (0).
    Offen BOOLEAN NOT NULL,
    Kritisch BOOLEAN NOT NULL,
    Backup_Alarm BOOLEAN NOT NULL,
    Erfasst_am DATE NOT NULL,
    -- CHECK verhindert andere Zahlen als 0 und 1.
    CONSTRAINT chk_tag03_wartungsfall_offen CHECK (Offen IN (0, 1)),
    CONSTRAINT chk_tag03_wartungsfall_kritisch CHECK (Kritisch IN (0, 1)),
    CONSTRAINT chk_tag03_wartungsfall_backup CHECK (Backup_Alarm IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Fügt je VALUES-Zeile einen fiktiven Wartungsfall ein.
-- Die festen IDs machen die Ergebnisse der Filteraufgaben nachvollziehbar.
INSERT INTO Tag03_Wartungsfall
    (Fall_ID, Hostname, Standort, Kategorie, Offen,
     Kritisch, Backup_Alarm, Erfasst_am)
VALUES
    (1, 'sw-nord-01', 'Berlin', 'Netzwerk', 1, 1, 0, '2026-12-09'),
    (2, 'db-hh-01', 'Hamburg', 'Datenbank', 1, 1, 1, '2026-12-09'),
    (3, 'fs-ber-02', 'Berlin', 'Backup', 0, 0, 1, '2026-12-09'),
    (4, 'hv-hh-02', 'Hamburg', 'Virtualisierung', 1, 0, 0, '2026-12-09'),
    (5, 'srv-muc-01', 'München', 'Linux', 1, 0, 1, '2026-12-09'),
    (6, 'rtr-muc-02', 'München', 'Netzwerk', 0, 1, 0, '2026-12-09')
-- Bei gleicher ID bleibt die vorhandene Zeile erhalten.
ON DUPLICATE KEY UPDATE Fall_ID = Tag03_Wartungsfall.Fall_ID;
