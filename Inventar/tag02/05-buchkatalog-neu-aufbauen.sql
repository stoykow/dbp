-- Öffentliche Übungsfassung zum Unterrichtsstand in MariaDB.
-- Nur in der eigenen Übungsinstanz ausführen. Vorher die Übungstabellen exportieren.
-- Dieses Skript löscht auch eine eventuell vorhandene Übungstabelle Exemplar.

USE `dbp`;
SET NAMES utf8mb4;

-- Zuerst die abhängigen Tabellen, danach die Stammdatentabellen löschen.
DROP TABLE IF EXISTS `Exemplar`;
DROP TABLE IF EXISTS `Buch`;
DROP TABLE IF EXISTS `Person`;
DROP TABLE IF EXISTS `Verlag`;

CREATE TABLE `Person` (
    `Person_ID` INT NOT NULL AUTO_INCREMENT,
    `Name` VARCHAR(255) DEFAULT NULL,
    `Emailadresse` VARCHAR(255) DEFAULT NULL,
    PRIMARY KEY (`Person_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

CREATE TABLE `Verlag` (
    `Verlag_ID` INT NOT NULL AUTO_INCREMENT,
    `Verlagname` VARCHAR(255) DEFAULT NULL,
    `Gruendungsjahr` YEAR DEFAULT NULL,
    PRIMARY KEY (`Verlag_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

CREATE TABLE `Buch` (
    `Buch_ID` INT NOT NULL AUTO_INCREMENT,
    `Titel` VARCHAR(100) DEFAULT NULL,
    `Seitenzahl` INT DEFAULT NULL,
    `Person_ID` INT DEFAULT NULL,
    `Verlag_ID` INT DEFAULT NULL,
    PRIMARY KEY (`Buch_ID`),
    KEY `Person_ID` (`Person_ID`),
    KEY `Verlag_ID` (`Verlag_ID`),
    CONSTRAINT `Buch_ibfk_1` FOREIGN KEY (`Person_ID`) REFERENCES `Person` (`Person_ID`),
    CONSTRAINT `Buch_ibfk_2` FOREIGN KEY (`Verlag_ID`) REFERENCES `Verlag` (`Verlag_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

START TRANSACTION;

INSERT INTO `Person` (`Person_ID`, `Name`, `Emailadresse`) VALUES
    (1, 'Mika Berger', NULL);

INSERT INTO `Verlag` (`Verlag_ID`, `Verlagname`, `Gruendungsjahr`) VALUES
    (1, 'Amazon', NULL);

INSERT INTO `Buch` (`Buch_ID`, `Titel`, `Seitenzahl`, `Person_ID`, `Verlag_ID`) VALUES
    (1, 'MariaDB', NULL, 1, 1),
    (2, 'Python', NULL, 1, 1);

COMMIT;
