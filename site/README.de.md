# Webseite

> [English](README.md) · **Deutsch**

Statische Seite für mergewarden.de, abgeleitet von der Vorlage `workbench-website`
(Gestaltung, Impressum und Datenschutz übernommen, Inhalt neu). Englisch unter
`index.html`, Deutsch unter `de/index.html`. Die früheren Adressen (`en/…`,
`impressum/`, `datenschutz/`, `workflow-vorschau/`) leiten weiter. Kein Build, keine Abhängigkeiten.

Ausgeliefert über GitHub Pages unter `mergewarden.de`. Der Workflow `pages` deployt bei jedem Push auf `site/**`.

## Startseite

Die Schrift Inter liegt unter `fonts/` (SIL Open Font License, siehe `fonts/LICENSE-Inter.txt`). Die Terminalausgaben der
Startseite stammen aus `scripts/demo-run.sh`; Aufruf und Ergebnis stehen im Kopf des Skripts und in
`scripts/demo-run.txt`. Ausgenommen sind die Stationen 1 und 4: Sie stammen aus einem Lauf mit echtem Agenten, den
`scripts/agent-run.sh` in einem eigenen GitHub-Repository aufzeichnet (Ergebnis: `scripts/agent-run.txt`). Ändert sich eine Ausgabe, wird sie in beiden Sprachfassungen nachgezogen.

## Beispielprojekt

`scripts/example-repo.sh` baut das öffentliche Beispiel-Repository und führt darin einen Lauf mit echtem Agenten aus, für
GitHub, GitLab oder Clara (`--host`). Die Schritte `create`, `reset`, `run`, `approve-plan`, `continue`, `merge` und `clean` (räumt alles ab, was ein Lauf
hinterlassen hat, auf Wunsch auch das Repository) machen
das wiederholbar, etwa nach einem neuen Release; Aufruf und Optionen stehen im Kopf des Skripts. `all` baut das ganze Beispiel ohne manuellen Schritt; das Skript durchläuft die Gates der Rolle human, die mergewarden
wie jeden anderen Aufrufer behandelt. Die Schritte sind gegen GitHub gelaufen, gegen GitLab nicht.

Die Startseite verlinkt Issue und Pull Request des Beispiels. `reset` schließt den alten Request, und ein neuer Lauf
öffnet einen mit höherer Nummer, der Link wäre dann veraltet. Nach einem Release deshalb `clean --yes --delete-repo` und
danach `all --yes` aufrufen: Das Issue ist wieder `#1`, der Pull Request `#2`. Danach beide Links der Startseite prüfen.

## Monitor

`monitor/` (Englisch) und `de/monitor/` (Deutsch) beschreiben mergewarden-monitor, dessen Programme im Repository
`HenryJobst/mergewarden-monitor-releases` liegen; `en/monitor/` leitet weiter. Die Download-Links stehen zwischen
`<!-- download:start -->` und `<!-- download:end -->` und nennen die Version; sie werden bei jedem Release des
Monitors erneuert. Die Kennzahlen (KI-Kosten, Tests, Abdeckung, Downloads, jeweils mit Datum) stehen zwischen
`<!-- effort:start -->` und `<!-- effort:end -->`. Bis zum ersten Release stehen dort Platzhalter.
`test/monitor-pages.test.js` prüft Sprachpaare, Marker, Verlinkung und Sitemap.

## Animierter Ablauf

`workflow-preview/` und `de/workflow-vorschau/` zeigen den Ablauf eines Durchlaufs als
Diagramm. Die Daten stehen in `generated/workflow-daten.de.json` und `.en.json` und
zeigen das Zielbild; Schritte mit ∗ sind noch nicht umgesetzt. Wird einer umgesetzt,
entfällt sein ∗ in beiden Dateien und in der Beschreibung auf beiden Seiten. `abseits`
nimmt einen Knoten aus dem automatischen Durchlauf. Die Daten sind von Hand gepflegt; ein Abgleich mit dem Handbuch gehört
in die Übertragungs-Pipeline (siehe Spec im privaten Repository). Die Bibliothek
unter `vendor/` (Mermaid und mermaid-flow-player, MIT) aktualisiert
`scripts/vendor-mermaid-flow-player.sh`.
