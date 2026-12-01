// In mongosh innerhalb des MongoDB-Containers einfügen.
// Ein erneuter Start setzt die drei ausdrücklich genannten Übungsdokumente zurück.
const inventar = db.getSiblingDB("dbp");

inventar.geraete.replaceOne(
  { _id: "INV-101" },
  {
    _id: "INV-101",
    typ: "Switch",
    standort: { id: 1, name: "Serverraum" },
    status: "aktiv",
    details: { ports: 24, poe: true }
  },
  { upsert: true }
);

inventar.geraete.replaceOne(
  { _id: "INV-103" },
  {
    _id: "INV-103",
    typ: "Notebook",
    standort: { id: 2, name: "Büro Nord" },
    status: "wartung",
    details: { ramGb: 16, betriebssystem: "Windows" }
  },
  { upsert: true }
);

inventar.geraete.replaceOne(
  { _id: "INV-104" },
  {
    _id: "INV-104",
    typ: "Notebook",
    status: "reserve"
  },
  { upsert: true }
);
