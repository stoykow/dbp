-- In MariaDB mit dem Übungskonto nach 01-inventar.sql ausführen.
USE dbp;

CREATE TABLE IF NOT EXISTS geraet_audit (
    id INT AUTO_INCREMENT PRIMARY KEY,
    geraet_id INT NOT NULL,
    status_alt VARCHAR(20) NOT NULL,
    status_neu VARCHAR(20) NOT NULL,
    geaendert_am TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE OR REPLACE TRIGGER trg_geraet_status
AFTER UPDATE ON geraet
FOR EACH ROW
INSERT INTO geraet_audit (geraet_id, status_alt, status_neu)
SELECT NEW.id, OLD.status, NEW.status
WHERE OLD.status <> NEW.status;

CREATE OR REPLACE PROCEDURE geraete_am_standort(IN p_standort_id INT)
READS SQL DATA
SQL SECURITY INVOKER
SELECT inventarnummer, bezeichnung, status
FROM geraet
WHERE standort_id = p_standort_id
ORDER BY inventarnummer;
