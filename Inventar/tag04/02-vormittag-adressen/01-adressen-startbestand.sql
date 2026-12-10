-- Adressbestand von Niko zur JOIN-Praxis an DBP-Tag 04.
-- Die sechs Tabellen werden in der vorhandenen Datenbank dbp erg?nzt.
-- Feste IDs erhalten die Zuordnungen aus der gelieferten SQL-Datei.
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
    (1, 'Max Müller'),
    (2, 'Tom Schmidt'),
    (3, 'Ulf Schneider'),
    (4, 'Anna Müller'),
    (5, 'Max Schmidt'),
    (6, 'Sophie Schneider'),
    (7, 'Lukas Fischer'),
    (8, 'Emilia Weber'),
    (9, 'Leon Meyer'),
    (10, 'Mia Wagner'),
    (11, 'Felix Becker'),
    (12, 'Hannah Bauer'),
    (13, 'Noah Hoffmann'),
    (14, 'Lena Krause'),
    (15, 'Paul Lange'),
    (16, 'Laura Schmitt'),
    (17, 'Elias Hartmann'),
    (18, 'Marie Hofmann'),
    (19, 'David Lang'),
    (20, 'Emma Schmid'),
    (21, 'Jonas Schulz'),
    (22, 'Lina Köhler'),
    (23, 'Tim Werner'),
    (24, 'Eva Schäfer'),
    (25, 'Moritz Koch'),
    (26, 'Clara Richter'),
    (27, 'Julian Vogel'),
    (28, 'Sarah Herrmann'),
    (29, 'Luisa Neumann'),
    (30, 'Benjamin Krüger'),
    (31, 'Anna Zimmermann'),
    (32, 'Finn Schwarz'),
    (33, 'Marie Braun'),
    (34, 'Julia Wagner'),
    (35, 'Simon Lehmann'),
    (36, 'Charlotte Schumacher'),
    (37, 'Daniel Maier'),
    (38, 'Lea Schröder'),
    (39, 'Fabian Koch'),
    (40, 'Lisa Richter'),
    (41, 'Maximilian Vogel'),
    (42, 'Emily Herrmann'),
    (43, 'Alexander Neumann'),
    (44, 'Lukas Gruber'),
    (45, 'Sophia Huber'),
    (46, 'Maximilian Wagner'),
    (47, 'Emma Müller'),
    (48, 'Leon Pichler'),
    (49, 'Laura Meier'),
    (50, 'Noah Müller'),
    (51, 'Elena Schneider'),
    (52, 'Luca Fischer'),
    (53, 'Anna Keller'),
    (54, 'Jakub Kowalski'),
    (55, 'Zofia Nowak'),
    (56, 'Jan Wiśniewski'),
    (57, 'Maja Dąbrowska'),
    (58, 'Filip Kamiński'),
    (59, 'Иван Иванов'),
    (60, 'Мария Петрова'),
    (61, 'Георги Димитров'),
    (62, 'София Георгиева'),
    (63, 'Николай Василев')
ON DUPLICATE KEY UPDATE PersonPK = adr_personen.PersonPK;

INSERT INTO adr_adressen (AdressePK, PersonFK, Strasse, Nr, StadtFK) VALUES
    (1, 1, 'Löwenallee', '10', 1),
    (2, 1, 'Bärenweg', '15', 2),
    (3, 2, 'Falkenstraße', '20', 3),
    (4, 3, 'Adlergasse', '30', 1),
    (5, 5,'Schwanenallee','23',1),
    (6, 6,'Elefantenpfad','56',1),
    (7, 7,'Bärenplatz','3',2),
    (8, 8,'Hasenpfad','19',2),
    (9, 9,'Dachsweg','11',3),
    (10, 10,'Wolfstraße','30',3),
    (11, 11,'Taubenflug','27',3),
    (12, 12,'Rehbergstraße','5',3),
    (13, 13,'Kranichweg','48',3),
    (14, 14,'Eulenhorst','12',3),
    (15, 15,'Froschteichallee','29',3),
    (16, 16,'Pinguinplatz','33',3),
    (17, 17,'Kängurugasse','21',4),
    (18, 18,'Giraffenstraße','4',4),
    (19, 19,'Papageienweg','16',5),
    (20, 20,'Schildkrötenbucht','55',5),
    (21, 21,'Tigerpfad','8',5),
    (22, 22,'Igelgarten','26',5),
    (23, 23,'Robbenkai','13',6),
    (24, 24,'Schmetterlingsweg','60',6),
    (25, 25,'Waschbärweg','2',6),
    (26, 26,'Pelikanplatz','17',6),
    (27, 27,'Zebrahof','10',6),
    (28, 28,'Meisenweg','44',7),
    (29, 29,'Otterstraße','36',7),
    (30, 30,'Gepardenallee','9',7),
    (31, 31,'Nashornstraße','22',7),
    (32, 32,'Kolibriweg','37',7),
    (33, 33,'Maulwurfsgrund','15',7),
    (34, 34,'Storchennest','48',8),
    (35, 35,'Falkenflug','2',8),
    (36, 36,'Entenbachweg','19',8),
    (37, 37,'Frettchengasse','41',8),
    (38, 38,'Krokodilufer','26',8),
    (39, 39,'Mardersteig','8',8),
    (40, 40,'Walstraße','55',9),
    (41, 41,'Seehundkai','31',9),
    (42, 42,'Pfauenallee','29',9),
    (43, 43,'Hechtstraße','4',9),
    (44, 44,'Amselgarten','16',10),
    (45, 45,'Delfinbucht','62',10),
    (46, 46,'Luchsweg','23',10),
    (47, 47,'Eichhörnchenplatz','5',10),
    (48, 48,'Affenpfad','33',10),
    (49, 49,'Wieselweg','9',11),
    (50, 50,'Hamsterhügel','18',12),
    (51, 51,'Geiergasse','27',12),
    (52, 52,'Biberbucht','14',12),
    (53, 53,'Haihafen','21',12),
    (54, 54,'Ulica Wilka','12',13),
    (55, 55,'Aleja Orlich Skrzydel','7',13),
    (56, 56,'Droga Zubra','29',13),
    (57, 57,'Sowia Ulica','15',13),
    (58, 58,'Jelen Przejscie','33',13),
    (59, 59,'Ulitsa Medved','10',4),
    (60, 60,'Aleia Delfin','22',4),
    (61, 61,'Sokolovo Shose','18',14),
    (62, 62,'Pat Zayats','5',14),
    (63, 63,'Lisichka Ulica','27',14)
ON DUPLICATE KEY UPDATE AdressePK = adr_adressen.AdressePK;

INSERT INTO adr_telefonnummern (TelefonPK, PersonFK, Telefonnummer, TypFK) VALUES
    (1, 1, '030-1234567', 1),
    (2, 1, '0171-3456789', 2),
    (3, 1, '030-5678901', 1),
    (4, 2, '030-2345678', 1),
    (5, 2, '0172-4567890', 2),
    (6, 3, '030-6789012', 1),
    (7, 3, '0151-7890123', 2)
ON DUPLICATE KEY UPDATE TelefonPK = adr_telefonnummern.TelefonPK;

-- Best?tigt die eingef?gten Zeilen in allen sechs ?bungstabellen.
COMMIT;
