# Designsystem: Website MergeWarden

> **Deutsch** · [English](DESIGN.md)

Beschreibt die Startseite unter `site/` (`site/index.html` und `site/de/index.html`). Die übrigen Seiten unter `site/` (Monitor, Ablaufvorschau, Rechtliches) tragen noch das bisherige einfarbige Aussehen, bis sie folgen. Für das Dashboard des Monitors gilt das Dokument nicht. Die maschinenlesbaren Werte stehen im Kopf von [DESIGN.md](DESIGN.md) und werden nur dort gepflegt.

## Überblick

**Leitbild: „Das Übliche“ (Standard der Kategorie)**

Die Seite ist das, was Entwickler von einer guten Werkzeug-Website erwarten, vollständig ausgeführt: eine Überschrift mit zwei Aktionen, daneben echte Terminalausgabe, Fakten mit Haarlinienrahmen, danach die Erklärung Abschnitt für Abschnitt. Der Maßstab ist linear.app. Eine Metapher liegt nicht darüber.

Der Beleg ist das Material. Abgewiesene Befehle, fehlgeschlagene Tests und die Zeitleiste, die beides festhält, stehen als dunkle Terminalfelder mit echter Ausgabe da. Alles darum herum bleibt ruhig: Weiß, Schieferton für die Schrift und ein Blau.

**Merkmale:**

- Weißer Grund und schieferfarbene Schrift, mit einem dunklen Schema je nach Systemeinstellung
- Ein Blau für Aktionen, Links und Fokus
- Inter für Text, von der Seite selbst ausgeliefert; Monospace für Befehle und Ausgaben
- Dunkle Terminalfelder als einzige gefüllte Flächen
- Flach: Haarlinienrahmen und Radien von 8px, keine Schatten

## Farben

Eine kühle, neutrale Palette mit einem Akzent. Jede Flächenfarbe hat einen dunklen Wert, der über `prefers-color-scheme` gewählt wird.

| Name | Hell | Dunkel | Verwendung |
| --- | --- | --- | --- |
| Papier | `#ffffff` | `#0b0f17` | Seite und Navigation |
| Schiefertinte | `#111827` | `#f3f4f6` | Überschriften, Text, Name, zweite Schaltfläche |
| gedämpfte Tinte | `#4b5563` | `#a7b0be` | Einleitungen, Erläuterungen, Karten, Navigation, Tabellenköpfe, Fußzeile |
| Haarlinie | `#e5e7eb` | `#232b38` | Rahmen von Abschnitten, Karten, Tabellen, Listen und zweiter Schaltfläche |
| weiches Papier | `#f9fafb` | `#111722` | Füllung der zweiten Schaltfläche beim Überfahren |
| Aktionsblau | `#2563eb` | `#2563eb` | Hauptschaltfläche, Fokusrahmen, Textauswahl, Schreibmarke; Schrift darauf weiß |
| Aktionsblau beim Überfahren | `#1d4ed8` | `#1d4ed8` | nur Hauptschaltfläche |
| Linkblau | `#1d4ed8` | `#93c5fd` | Textlinks |
| Terminal | `#111827` | `#151c2b` | Grund der Terminalfelder; im dunklen Schema mit Rahmen in `#34415a` |

In den Terminalfeldern: Text `#e5e7eb`, gedämpft `#9ca3af` für Anmerkungen und Auslassungen, Weiß für Befehle, Rot `#fca5a5` für abgewiesen oder fehlgeschlagen, Grün `#86efac` für bestanden.

**Regel „Ein Blau“.** Auf der Seite selbst ist Blau der einzige Farbton und markiert, was man betätigen kann oder was den Fokus hat. Rangordnung entsteht durch Größe, Gewicht und gedämpfte Tinte.
**Regel „Ergebnis“.** Rot und Grün gehören zur Terminalausgabe, in der die Zeile das Ergebnis schon in Worten nennt („error:“, „failed“, „passed“). Sie schmücken nie Überschriften, Karten oder Schaltflächen.

## Typografie

**Textschrift:** Inter (400 bis 700), zwei lokale `woff2`-Teilsätze, ersatzweise die Systemschrift ohne Serifen. **Codeschrift:** `SF Mono, JetBrains Mono, Consolas, monospace`, nicht mit der Seite ausgeliefert.

- **Hauptüberschrift** (700, `clamp(2.25rem, 3.9vw, 3.25rem)`, eng gesetzt): das eine `h1`.
- **Abschnittsüberschrift** (`clamp(1.6rem, 3vw, 2.25rem)`).
- **Zwischenüberschrift** (1.1rem): Schritte und andere `h3`.
- **Vorspann** (1.15rem, gedämpft, höchstens 36ch): die zwei Sätze unter der Hauptüberschrift. **Einleitung** (1.1rem, gedämpft): der Beginn eines Abschnitts.
- **Text** (1rem, Zeilenhöhe 1.6, höchstens 68ch) und **Erläuterung** (0.95rem): Karten, Tabellen, Schaltflächen, Navigation.
- **Bildunterschrift** (0.85rem, gedämpft): unter Terminalfeldern und in Spaltenköpfen.
- **Code** (0.82rem, Zeilenhöhe 1.7, Tabellenziffern): Terminalfelder. Code im Fließtext 0.88em.

**Regel „Satz“.** Überschriften sind Sätze oder schlichte Wendungen in normaler Schreibung, gleichmäßig auf die Zeilen verteilt. Ein Abschnitt beginnt mit seiner Überschrift, darüber steht nichts.
**Regel „Wortlaut“.** Monospace kennzeichnet, was ein Programm liest oder ausgibt: Befehle, Ausgaben, Rollennamen. Fließtext steht nie in Monospace.

## Aufbau

Ein Behälter, höchstens 1120px breit mit 1.5rem seitlichem Abstand. Abschnitte haben oben und unten 5rem (schmal 3.5rem) und beginnen mit einer Haarlinie. Der Einstieg ist ein Raster im Verhältnis 11 zu 9, Text links und Terminal rechts, mit 3rem Abstand; darunter drei gleich breite Faktenkarten mit 1rem Abstand. Die Schritte eines Laufs stellen Erklärung und Terminalfeld im Verhältnis 5 zu 7 nebeneinander. Listen und Fragen bleiben in Lesebreite.

Der einzige Umbruchpunkt ist 820px: Raster werden einspaltig, die Navigation bleibt nicht mehr stehen, und Tabellen stapeln, wobei jede Zelle ihre Spalte über `data-label` nennt. Navigation und Schaltflächen brechen um, Terminalzeilen brechen mit 2ch hängendem Einzug um, sodass nichts seitlich scrollt.

## Tiefe

Die Seite ist flach. Die fest stehende Navigation ist deckendes Papier mit einer Haarlinie darunter. Tiefe entsteht allein durch den Kontrast zwischen dunklem Terminalfeld und Seite.

**Regel „Flach“.** Getrennt wird durch eine Haarlinie von 1px oder durch Abstand. Keine Schatten, Verläufe oder Unschärfe.

## Formen

Ein Radius, 8px, für Schaltflächen, Karten und Terminalfelder; der Fokusrahmen nutzt 4px. Rahmen 1px. Kleine Symbole sind direkt gezeichnet: das GitHub-Zeichen in der Navigation und ein gedrehter Winkel aus zwei Strichen an den Fragen.

## Bausteine

- **Schaltflächen:** schlicht und kompakt, Innenabstand 0.7rem 1.25rem, Radius 8px, Rahmen 1px, 0.95rem im Gewicht 600, ohne Unterstreichung. Die Hauptschaltfläche ist in Aktionsblau gefüllt; die zweite ist durchsichtig mit Haarlinienrahmen und füllt sich beim Überfahren mit weichem Papier. Die Füllung wechselt in 0,15 s. Der Fokus ist ein blauer Rahmen von 2px im Abstand von 3px, wie bei jedem fokussierbaren Element.
- **Terminalfeld:** das prägende Element. Eine `figure` mit einem `pre` auf der Terminalfarbe, Radius 8px, Innenabstand 1.1rem mal 1.25rem, jede Ausgabezeile für sich. Befehle weiß und fett, Ergebnisse rot oder grün, Anmerkungen gedämpft. Darunter kann eine gedämpfte Bildunterschrift stehen. Die Ausgabe ist echt, bleibt auf der deutschen Seite englisch und ist mit `lang="en"` ausgezeichnet. Im Einstieg erscheinen die Zeilen einmal nacheinander im Abstand von 0,08 s; bei reduzierter Bewegung stehen sie sofort da.
- **Karten:** Haarlinie, Radius 8px, Innenabstand 1.25rem, eine fette Zeile in Tinte, darunter gedämpfter Text, keine Füllung. Drei nebeneinander unter dem Einstieg.
- **Navigation:** fest stehende Leiste, mindestens 4rem hoch: links der Name fett in Tinte, rechts gedämpfte Textlinks und das GitHub-Zeichen (20px). Links werden beim Überfahren zu Tinte.
- **Schritte eines Laufs:** nummerierte Liste mit Haarlinien dazwischen. Jeder Schritt hat eine Überschrift mit Nummer, gedämpfte Erklärung und ein Terminalfeld. Wo ein Mensch entscheiden muss, sagt es ein fetter Satz in Tinte.
- **Tabellen, Listen, Fragen:** Tabellen haben Haarlinienzeilen, gedämpfte Spaltenköpfe und fette Zeilenköpfe; Rollennamen stehen in Monospace. Fragen sind `details` zwischen Haarlinien mit dem Winkel rechts.

## Ja und Nein

- **Ja:** Jeder neuen Flächenfarbe einen Wert für beide Schemata geben und über `prefers-color-scheme` umschalten.
- **Ja:** Belege als echte Programmausgabe in einem Terminalfeld zeigen und in der Bildunterschrift sagen, wie sie entstanden ist.
- **Ja:** Jede Änderung in der englischen und der deutschen Seite vornehmen.
- **Ja:** Schriften und andere Dateien auf dem eigenen Server der Seite halten.
- **Ja:** Die Marken `download` und `effort` erhalten; ihren Inhalt schreibt die Release-Pipeline.
- **Nein:** Keine zweite Akzentfarbe auf der Seite; Rot und Grün bleiben in den Terminalfeldern.
- **Nein:** Keine Schatten, Verläufe oder Unschärfe.
- **Nein:** Keine erfundenen Ausgaben, Stimmen oder Zahlen, um ein Feld oder eine Karte zu füllen.
- **Nein:** Keine Anfragen an Dritte, Frameworks oder Build-Schritte.
- **Nein:** Keine Metapher oder thematische Zierde über den Standard der Kategorie legen.
