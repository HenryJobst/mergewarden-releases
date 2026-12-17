# Designsystem: Website MergeWarden

> **Deutsch** · [English](DESIGN.md)

Beschreibt die Seiten unter `site/`, wie sie sind. Für das Dashboard des Monitors gilt es nicht. Die maschinenlesbaren Werte stehen im Kopf von [DESIGN.md](DESIGN.md) und werden nur dort gepflegt.

## Überblick

**Leitbild: „Das Prüfprotokoll“**

Die Seite liest sich wie ein sauber geführtes Prüfprotokoll. Schritte sind nummeriert, Abschnitte tragen eine Marke in Monospace und sind durch Haarlinien getrennt, und nichts dient nur der Zierde. Schrift, Abstand und Reihenfolge tragen die Argumentation, sodass man eine Aussage nach der anderen prüfen kann.

**Merkmale:**

- Schwarze Tinte auf weißem Papier, im dunklen Schema umgekehrt
- Eine schmale Textspalte (760px)
- Systemschrift für Text, Monospace für Marken und Nummern
- Flach: Rahmen, keine Schatten
- Farbe markiert nur den aktuellen Schritt im animierten Ablauf

## Farben

Einfarbig, mit hellem und dunklem Schema je nach Systemeinstellung.

| Name | Hell | Dunkel | Verwendung |
| --- | --- | --- | --- |
| Tinte | `#111111` | `#f2f2f2` | Text, Überschriften, Links, Hauptschaltfläche, Rahmen der Schaltflächen |
| Papier | `#ffffff` | `#121212` | Seitenhintergrund; die Navigation nutzt ihn zu 92 % deckend mit 6px Unschärfe |
| gedämpfte Tinte | `#666666` | `#9a9a9a` | Einleitungen, Erläuterungen, Navigation, Marken |
| Haarlinie | `#e4e4e4` | `#333333` | Rahmen von Abschnitten, Tabellen und Karten, Unterstreichung von Links |
| Tinte beim Überfahren | `#333333` | `#dddddd` | nur Hauptschaltfläche |
| Papier beim Überfahren | `#f3f3f3` | `#1e1e1e` | nur zweite Schaltfläche |
| Spurblau | `#2563eb` | `#60a5fa` | Markierung im animierten Ablauf |

**Regel „Nur Tinte“.** Die Seiten nutzen Tinte, gedämpfte Tinte, Haarlinie und Papier. Rangordnung entsteht durch Größe, Gewicht und gedämpfte Tinte, nie durch einen neuen Farbton.
**Regel „Spur“.** Blau gehört zum animierten Ablauf und markiert dort den gezeigten Knoten und Pfad. Sonst kommt es nicht vor.

## Typografie

**Textschrift:** die Systemschrift ohne Serifen. **Markenschrift:** `SF Mono, JetBrains Mono, Fira Code, Consolas, monospace`. Keine Webfonts.

- **Hauptüberschrift** (2.1rem, bis 560px 1.7rem): das `h1` der Seite, ein kurzer Satz je Zeile.
- **Abschnittsüberschrift** (1.5rem); Karten- und Schrittüberschriften 0.98rem bis 1.05rem.
- **Einleitung** (1.15rem, gedämpft, höchstens 34rem).
- **Text** (1rem, Zeilenhöhe 1.6) und **Erläuterung** (0.95rem, gedämpft).
- **Marke** (0.8rem, Versalien, gesperrt) über Abschnitten; Belegzeilen und Schrittnummern 0.82rem bis 0.85rem ohne Versalien.

**Regel „Marke“.** Monospace kennzeichnet Protokollartiges: Abschnittsmarken, Schrittnummern, Belegzeilen, Schildchen und Code. Fließtext steht nie in Monospace.

## Aufbau

Eine zentrierte Spalte: 760px auf Start- und Monitorseite, 640px bei Impressum und Datenschutz, 1100px beim animierten Ablauf, dessen Diagramm bis zur Fensterbreite wachsen darf. Seitlicher Abstand 1.5rem. Abschnitte haben oben und unten 4.5rem (bis 560px 3rem) und enden mit einer Haarlinie. Der einzige Umbruchpunkt ist 560px: Kartenraster werden einspaltig, Tabellen stapeln. Links und Schaltflächen brechen um.

## Tiefe

Die Seiten sind flach. Einziges überlagertes Element ist die fest stehende Navigation, abgesetzt durch durchscheinendes Papier, Unschärfe und Haarlinie.

**Regel „Flach“.** Getrennt wird durch eine Haarlinie von 1px oder durch Abstand. Keine Schatten.

## Formen

Kleine Radien: 3px für Schildchen, 4px für Schaltflächen, 6px für Karten, Codeblöcke und Hinweise. Rahmen 1px. Geplante oder wartende Schritte im Ablaufdiagramm sind gestrichelt umrandet.

## Bausteine

- **Schaltflächen:** zurückhaltend und rechteckig, Innenabstand 0.6rem 1.1rem, Rahmen 1px in Tinte, Radius 4px, 0.95rem. Die Hauptschaltfläche ist gefüllt, die zweite durchsichtig; beim Überfahren ändert sich nur die Füllung.
- **Links:** Tinte mit 3px abgesetzter Unterstreichung in der Haarlinienfarbe, beim Überfahren in Tinte. Links in der Navigation sind gedämpft und ohne Unterstreichung.
- **Karten:** Haarlinie, Radius 6px, Innenabstand 1.25rem, Überschrift und gedämpfter Text, zweispaltig für Rollen und Angriffsfälle; die Zeile mit der Gegenmaßnahme steht in Tinte.
- **Navigation:** fest stehende Leiste mit dem Namen links und umbrechenden Textlinks samt GitHub-Symbol (20px).
- **Nummerierte Schritte:** Nummer in Monospace in einer Spalte von 2.25rem neben Überschrift und gedämpftem Text, Abstand 1.75rem. Das prägende Element des Protokolls.
- **Listen, Tabellen, Fragen:** Statuslisten beginnen je Eintrag fett in Tinte; Tabellen haben Haarlinien und gedämpfte Köpfe in Versalien; Fragen sind `details` zwischen Haarlinien mit `+` oder `-` in Monospace.

## Ja und Nein

- **Ja:** Jede neue Farbe für beide Schemata festlegen und über `prefers-color-scheme` umschalten.
- **Ja:** Fließtext in der Spalte von 760px halten, Einleitungen in 34rem.
- **Ja:** Jede Änderung in der englischen und der deutschen Seite vornehmen.
- **Ja:** Fest verdrahtete SVG-Farben im dunklen Schema überschreiben, wie bei `.arch-svg`.
- **Nein:** Keine Schatten, Verläufe oder zweite Akzentfarbe.
- **Nein:** Keine Webfonts, Frameworks oder Build-Schritte; die Seite hat keine.
- **Nein:** Zustände nicht allein durch Farbe unterscheiden; das Ablaufdiagramm nutzt gestrichelte Rahmen und Füllungen.
