-- Fiktive Wartungsfälle zur Nachmittagsaufgabe an Tag 03.
-- In der vorhandenen MariaDB-Datenbank dbp ausführen.
-- Ein erneuter Import erhält bereits vorhandene Zeilen mit derselben ID.

USE dbp;
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS Tag03_Wartungsfall (
    Fall_ID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Hostname VARCHAR(80) NOT NULL,
    Standort VARCHAR(80) NOT NULL,
    Kategorie VARCHAR(60) NOT NULL,
    Offen BOOLEAN NOT NULL,
    Kritisch BOOLEAN NOT NULL,
    Backup_Alarm BOOLEAN NOT NULL,
    Erfasst_am DATE NOT NULL,
    CONSTRAINT chk_tag03_wartungsfall_offen CHECK (Offen IN (0, 1)),
    CONSTRAINT chk_tag03_wartungsfall_kritisch CHECK (Kritisch IN (0, 1)),
    CONSTRAINT chk_tag03_wartungsfall_backup CHECK (Backup_Alarm IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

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
ON DUPLICATE KEY UPDATE Fall_ID = Tag03_Wartungsfall.Fall_ID;
