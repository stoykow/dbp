USE dbp;

CREATE TABLE Kunde (
    Kunde_ID INT NOT NULL PRIMARY KEY,
    Name VARCHAR(100) NOT NULL
);

CREATE TABLE Bestellung (
    Bestellung_ID INT NOT NULL PRIMARY KEY,
    Kunde_ID INT NOT NULL,
    Betrag DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (Kunde_ID) REFERENCES Kunde (Kunde_ID)
);

INSERT INTO Kunde (Kunde_ID, Name) VALUES
    (1, 'Kunde 1'),
    (2, 'Kunde 2'),
    (3, 'Kunde 3');

INSERT INTO Bestellung (Bestellung_ID, Kunde_ID, Betrag) VALUES
    (1, 1, 80.00),
    (2, 1, 180.00),
    (3, 2, 50.00);
