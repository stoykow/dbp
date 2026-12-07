---
lang: de-DE
title: "Eine Suche für das PHP-Fundbüro entwickeln"
subtitle: "Praxisauftrag für Tag 6"
module: "Datenbanken und Programmieren"
toc: false
---

# Eine Suche für das PHP-Fundbüro entwickeln

## Formular und Leseendpunkt im PHP-Fundbüro

Verwende das [vorbereitete PHP-Fundbüro](README.md). Es arbeitet mit der eigenen Fundbüro-Datenbank.

1. Öffne `http://dbp-docker.local:8105/basis03.php` und erfasse zwei fiktive Funde mit unterschiedlichen Namen und Fundorten. Nutze für einen Fund den Namen „Adapter“ und den Fundort „Werkstatt“. Kontrolliere die Einträge in der HTML-Fundliste.
2. Rufe `http://dbp-docker.local:8105/funde-api.php?fundort=Werkstatt` auf. Prüfe unter **Netzwerk** in den Browser-Entwicklerwerkzeugen die Methode, den HTTP-Status und den Antworttyp. Vergleiche die Antwort mit einem Aufruf ohne Filter.
3. Öffne [funde-api.php](html/funde-api.php) in deiner Kurskopie. Ersetze für einen zweiten Leseendpunkt den Standortfilter durch einen exakten Gegenstandsfilter. Speichere die geänderte Datei als `funde-nach-gegenstand.php` neben dem bestehenden Endpunkt. Passe Abfrageparameter, Fehlermeldung, Datenbankspalte und Bindungsnamen konsistent an.
4. Teste `/funde-nach-gegenstand.php?gegenstand=Adapter` mit einem vorhandenen fiktiven Gegenstand sowie mit einem unbekannten Namen. Erwarte bei gültigen Anfragen jeweils HTTP 200 und einmal eine leere Liste. Im gemeinsamen Laborsystem schlägst du die Änderungen vor und prüfst die ausgeführte Kurskopie der Lernbegleitung.

Die SQL-Anweisung verwendet einen Platzhalter und bindet den übergebenen Wert mit `execute()`. Nutze diese Struktur in deiner Kopie weiter.

## Suche im Browser

Erstelle in derselben Kurskopie `funde-suche.html` und öffne die Datei über die Adresse des Fundbüros. Die Seite ruft deinen JSON-Endpunkt auf. Ergänze in der Vorlage das Auslesen des Suchbegriffs aus `new FormData(formular)`. Teste beim Anzeigen die Funde mit einem bekannten und einem unbekannten Namen.

```html
<!doctype html>
<html lang="de">
<meta charset="utf-8">
<title>Fundbüro durchsuchen</title>
<h1>Fundbüro durchsuchen</h1>
<form id="suche">
  <label>Gegenstand <input name="gegenstand" required></label>
  <button>Suchen</button>
</form>
<pre id="ausgabe" aria-live="polite"></pre>
<script>
const formular = document.querySelector("#suche");
const ausgabe = document.querySelector("#ausgabe");

formular.addEventListener("submit", async (ereignis) => {
  ereignis.preventDefault();
  const suchbegriff = ""; // Ergänze hier den Wert aus dem Formular.
  const parameter = new URLSearchParams({ gegenstand: suchbegriff });
  try {
    const antwort = await fetch("funde-nach-gegenstand.php?" + parameter);
    if (!antwort.ok) throw new Error("HTTP " + antwort.status);
    const daten = await antwort.json();
    ausgabe.textContent = JSON.stringify(daten.funde, null, 2);
  } catch (fehler) {
    ausgabe.textContent = "Suche fehlgeschlagen: " + fehler.message;
  }
});
</script>
</html>
```

Vergleiche für beide Testfälle den Suchbegriff, die URL im Netzwerk-Tab und die Ausgabe im Browser. Im gemeinsamen Kursbetrieb testest du die von der Lernbegleitung bereitgestellte Kurskopie und erstellst deine Änderung lokal.

## Kontrolle und Abgabe

Gib die PHP-Datei, deine HTML-Seite und zwei dokumentierte Tests ab. Erkläre in einem Satz den Weg des Suchbegriffs vom Formular über PHP bis zum SQL-Parameter.

## Vertiefung

Erweitere den Leseendpunkt um beide Filter. Prüfe einen Treffer mit richtigem Fundort und eine leere Ergebnisliste mit falschem Fundort.

## Quellen und Hilfsmittel

- [PHP-Fundbüro mit JSON-API](README.md).
- [Vorbereiteter PHP-Endpunkt](html/funde-api.php).
- KI-gestützte Erstellung und didaktische Anpassung für DBP.
