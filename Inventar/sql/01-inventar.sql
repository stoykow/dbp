-- MariaDB 11.8. In phpMyAdmin mit dem Übungskonto in die Datenbank dbp importieren.
-- Ein erneuter Import ergänzt fehlende Beispieldatensätze und behält vorhandene Zeilen.
USE dbp;

CREATE TABLE IF NOT EXISTS standort (
    id INT PRIMARY KEY,
    name VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS geraet (
    id INT PRIMARY KEY,
    inventarnummer VARCHAR(20) NOT NULL UNIQUE,
    bezeichnung VARCHAR(80) NOT NULL,
    status VARCHAR(20) NOT NULL,
    standort_id INT NULL,
    CONSTRAINT fk_geraet_standort FOREIGN KEY (standort_id) REFERENCES standort(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS umzug (
    id INT AUTO_INCREMENT PRIMARY KEY,
    geraet_id INT NOT NULL,
    von_standort_id INT NOT NULL,
    nach_standort_id INT NOT NULL,
    erfasst_am TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_umzug_geraet FOREIGN KEY (geraet_id) REFERENCES geraet(id),
    CONSTRAINT fk_umzug_von FOREIGN KEY (von_standort_id) REFERENCES standort(id),
    CONSTRAINT fk_umzug_nach FOREIGN KEY (nach_standort_id) REFERENCES standort(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO standort (id, name)
VALUES (1, 'Serverraum'), (2, 'Büro Nord'), (3, 'Werkstatt'), (4, 'Büro Süd')
ON DUPLICATE KEY UPDATE id = standort.id;

INSERT INTO geraet (id, inventarnummer, bezeichnung, status, standort_id)
VALUES
    (1, 'INV-101', 'Core-Switch', 'aktiv', 1),
    (2, 'INV-102', 'Access-Switch', 'aktiv', 2),
    (3, 'INV-103', 'Notebook', 'wartung', 2),
    (4, 'INV-104', 'Ersatzgerät', 'reserve', NULL),
    (5, 'INV-105', 'Diagnose-PC', 'aktiv', 3)
ON DUPLICATE KEY UPDATE id = geraet.id;
