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
`scripts/demo-run.txt`. Ändert sich eine Ausgabe, wird sie in beiden Sprachfassungen nachgezogen.

## Beispielprojekt

`scripts/example-repo.sh` baut das öffentliche Beispiel-Repository und führt darin einen Lauf mit echtem Agenten aus, für
GitHub, GitLab oder Clara (`--host`). Die Schritte `create`, `reset`, `run`, `approve-plan`, `continue`, `merge` und `clean` (räumt alles ab, was ein Lauf
hinterlassen hat, auf Wunsch auch das Repository) machen
das wiederholbar, etwa nach einem neuen Release; Aufruf und Optionen stehen im Kopf des Skripts. Freigaben setzt das Skript
nur selbst, wenn du `all` mit `--yes --auto-approve` aufrufst. Dann baut es das ganze Beispiel ohne manuellen Schritt, gibt
Planfreigabe und Merge-Entscheidung als die Person, die es startet, und ein Vermerk am Request sagt das. Es ist gegen
GitHub und GitLab noch nicht gelaufen.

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
