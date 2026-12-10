-- Fiktiver Adressbestand zur JOIN-Praxis an DBP-Tag 04.
-- Die sechs Tabellen werden in der vorhandenen Datenbank dbp erg?nzt.
-- Personennamen, Straßennamen und Telefonnummern sind Platzhalter für die Übung.
-- Ein erneuter Import erg?nzt fehlende IDs und l?sst vorhandene Zeilen stehen.

USE dbp;
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS adr_laender (
    LandPK INT AUTO_INCREMENT PRIMARY KEY,
    LandKurz varchar(2) DEFAULT NULL,
    LandLang varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS adr_staedte (
    StadtPK INT AUTO_INCREMENT PRIMARY KEY,
    Stadt varchar(50) DEFAULT NULL,
    LandFK INT DEFAULT NULL,
    FOREIGN KEY (LandFK) REFERENCES adr_laender (LandPK)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS adr_telefontypen (
    TypPK INT AUTO_INCREMENT PRIMARY KEY,
    Bezeichnung varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS adr_personen (
    PersonPK INT AUTO_INCREMENT PRIMARY KEY,
    Name varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS adr_adressen (
    AdressePK INT AUTO_INCREMENT PRIMARY KEY,
    PersonFK INT DEFAULT NULL,
    Strasse varchar(50) DEFAULT NULL,
    Nr varchar(10) DEFAULT NULL,
    StadtFK INT DEFAULT NULL,
    FOREIGN KEY (PersonFK) REFERENCES adr_personen (PersonPK),
    FOREIGN KEY (StadtFK) REFERENCES adr_staedte (StadtPK)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS adr_telefonnummern (
    TelefonPK INT AUTO_INCREMENT PRIMARY KEY,
    PersonFK INT DEFAULT NULL,
    Telefonnummer varchar(20) DEFAULT NULL,
    TypFK INT DEFAULT NULL,
    FOREIGN KEY (PersonFK) REFERENCES adr_personen (PersonPK),
    FOREIGN KEY (TypFK) REFERENCES adr_telefontypen (TypPK)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Zuerst Stammdaten, danach die Zeilen mit Fremdschl?sseln einf?gen.
-- START TRANSACTION fasst die Datens?tze zu einem Import zusammen.
START TRANSACTION;

INSERT INTO adr_laender (LandPK, LandKurz, LandLang) VALUES
    (1, 'DE', 'Deutschland'),
    (2, 'PL', 'Polen'),
    (3, 'BG', 'Bulgarien'),
    (4, 'AT', 'Österreich'),
    (5, 'CH', 'Schweiz')
ON DUPLICATE KEY UPDATE LandPK = adr_laender.LandPK;

INSERT INTO adr_staedte (StadtPK, Stadt, LandFK) VALUES
    (1, 'Muenchen', 1),
    (2, 'Berlin', 1),
    (3, 'Hamburg', 1),
    (4, 'Sofia', 3),
    (5, 'Görlitz', 1),
    (6, 'Frankfurt', 1),
    (7, 'Dresden', 1),
    (8, 'Bautzen', 1),
    (9, 'Wien', 4),
    (10, 'Graz', 4),
    (11, 'Zürich', 5),
    (12, 'Genf', 5),
    (13, 'Zgorzelec', 2),
    (14, 'Burgas', 3)
ON DUPLICATE KEY UPDATE StadtPK = adr_staedte.StadtPK;

INSERT INTO adr_telefontypen (TypPK, Bezeichnung) VALUES
    (1, 'Festnetz'),
    (2, 'Mobil')
ON DUPLICATE KEY UPDATE TypPK = adr_telefontypen.TypPK;

INSERT INTO adr_personen (PersonPK, Name) VALUES
    (1, 'Person 01'),
    (2, 'Person 02'),
    (3, 'Person 03'),
    (4, 'Person 04'),
    (5, 'Person 05'),
    (6, 'Person 06'),
    (7, 'Person 07'),
    (8, 'Person 08'),
    (9, 'Person 09'),
    (10, 'Person 10'),
    (11, 'Person 11'),
    (12, 'Person 12'),
    (13, 'Person 13'),
    (14, 'Person 14'),
    (15, 'Person 15'),
    (16, 'Person 16'),
    (17, 'Person 17'),
    (18, 'Person 18'),
    (19, 'Person 19'),
    (20, 'Person 20'),
    (21, 'Person 21'),
    (22, 'Person 22'),
    (23, 'Person 23'),
    (24, 'Person 24'),
    (25, 'Person 25'),
    (26, 'Person 26'),
    (27, 'Person 27'),
    (28, 'Person 28'),
    (29, 'Person 29'),
    (30, 'Person 30'),
    (31, 'Person 31'),
    (32, 'Person 32'),
    (33, 'Person 33'),
    (34, 'Person 34'),
    (35, 'Person 35'),
    (36, 'Person 36'),
    (37, 'Person 37'),
    (38, 'Person 38'),
    (39, 'Person 39'),
    (40, 'Person 40'),
    (41, 'Person 41'),
    (42, 'Person 42'),
    (43, 'Person 43'),
    (44, 'Person 44'),
    (45, 'Person 45'),
    (46, 'Person 46'),
    (47, 'Person 47'),
    (48, 'Person 48'),
    (49, 'Person 49'),
    (50, 'Person 50'),
    (51, 'Person 51'),
    (52, 'Person 52'),
    (53, 'Person 53'),
    (54, 'Person 54'),
    (55, 'Person 55'),
    (56, 'Person 56'),
    (57, 'Person 57'),
    (58, 'Person 58'),
    (59, 'Person 59'),
    (60, 'Person 60'),
    (61, 'Person 61'),
    (62, 'Person 62'),
    (63, 'Person 63')
ON DUPLICATE KEY UPDATE PersonPK = adr_personen.PersonPK;

INSERT INTO adr_adressen (AdressePK, PersonFK, Strasse, Nr, StadtFK) VALUES
    (1, 1, 'Übungsweg 01', '10', 1),
    (2, 1, 'Übungsweg 02', '15', 2),
    (3, 2, 'Übungsweg 03', '20', 3),
    (4, 3, 'Übungsweg 04', '30', 1),
    (5, 5,'Übungsweg 05','23',1),
    (6, 6,'Übungsweg 06','56',1),
    (7, 7,'Übungsweg 07','3',2),
    (8, 8,'Übungsweg 08','19',2),
    (9, 9,'Übungsweg 09','11',3),
    (10, 10,'Übungsweg 10','30',3),
    (11, 11,'Übungsweg 11','27',3),
    (12, 12,'Übungsweg 12','5',3),
    (13, 13,'Übungsweg 13','48',3),
    (14, 14,'Übungsweg 14','12',3),
    (15, 15,'Übungsweg 15','29',3),
    (16, 16,'Übungsweg 16','33',3),
    (17, 17,'Übungsweg 17','21',4),
    (18, 18,'Übungsweg 18','4',4),
    (19, 19,'Übungsweg 19','16',5),
    (20, 20,'Übungsweg 20','55',5),
    (21, 21,'Übungsweg 21','8',5),
    (22, 22,'Übungsweg 22','26',5),
    (23, 23,'Übungsweg 23','13',6),
    (24, 24,'Übungsweg 24','60',6),
    (25, 25,'Übungsweg 25','2',6),
    (26, 26,'Übungsweg 26','17',6),
    (27, 27,'Übungsweg 27','10',6),
    (28, 28,'Übungsweg 28','44',7),
    (29, 29,'Übungsweg 29','36',7),
    (30, 30,'Übungsweg 30','9',7),
    (31, 31,'Übungsweg 31','22',7),
    (32, 32,'Übungsweg 32','37',7),
    (33, 33,'Übungsweg 33','15',7),
    (34, 34,'Übungsweg 34','48',8),
    (35, 35,'Übungsweg 35','2',8),
    (36, 36,'Übungsweg 36','19',8),
    (37, 37,'Übungsweg 37','41',8),
    (38, 38,'Übungsweg 38','26',8),
    (39, 39,'Übungsweg 39','8',8),
    (40, 40,'Übungsweg 40','55',9),
    (41, 41,'Übungsweg 41','31',9),
    (42, 42,'Übungsweg 42','29',9),
    (43, 43,'Übungsweg 43','4',9),
    (44, 44,'Übungsweg 44','16',10),
    (45, 45,'Übungsweg 45','62',10),
    (46, 46,'Übungsweg 46','23',10),
    (47, 47,'Übungsweg 47','5',10),
    (48, 48,'Übungsweg 48','33',10),
    (49, 49,'Übungsweg 49','9',11),
    (50, 50,'Übungsweg 50','18',12),
    (51, 51,'Übungsweg 51','27',12),
    (52, 52,'Übungsweg 52','14',12),
    (53, 53,'Übungsweg 53','21',12),
    (54, 54,'Übungsweg 54','12',13),
    (55, 55,'Übungsweg 55','7',13),
    (56, 56,'Übungsweg 56','29',13),
    (57, 57,'Übungsweg 57','15',13),
    (58, 58,'Übungsweg 58','33',13),
    (59, 59,'Übungsweg 59','10',4),
    (60, 60,'Übungsweg 60','22',4),
    (61, 61,'Übungsweg 61','18',14),
    (62, 62,'Übungsweg 62','5',14),
    (63, 63,'Übungsweg 63','27',14)
ON DUPLICATE KEY UPDATE AdressePK = adr_adressen.AdressePK;

INSERT INTO adr_telefonnummern (TelefonPK, PersonFK, Telefonnummer, TypFK) VALUES
    (1, 1, 'Festnetz-01', 1),
    (2, 1, 'Mobil-02', 2),
    (3, 1, 'Festnetz-03', 1),
    (4, 2, 'Festnetz-04', 1),
    (5, 2, 'Mobil-05', 2),
    (6, 3, 'Festnetz-06', 1),
    (7, 3, 'Mobil-07', 2)
ON DUPLICATE KEY UPDATE TelefonPK = adr_telefonnummern.TelefonPK;

-- Best?tigt die eingef?gten Zeilen in allen sechs ?bungstabellen.
COMMIT;
