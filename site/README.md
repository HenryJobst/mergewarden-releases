# Webseite

Statische Seite für mergewarden.de, abgeleitet von der Vorlage `workbench-website`
(Gestaltung, Impressum und Datenschutz übernommen, Inhalt neu). Deutsch unter
`index.html`, Englisch unter `en/index.html`. Kein Build, keine Abhängigkeiten.

Ausgeliefert über GitHub Pages unter `mergewarden.de`. Der Workflow `pages` deployt bei jedem Push auf `site/**`.

## Animierter Ablauf

`workflow-vorschau/` und `en/workflow-preview/` zeigen den Ablauf eines Laufs als
Diagramm. Die Daten stehen in `generated/workflow-daten.de.json` und `.en.json` und
zeigen das Zielbild; Schritte mit ∗ sind noch nicht umgesetzt. Wird einer umgesetzt,
entfällt sein ∗ in beiden Dateien und in der Beschreibung auf beiden Seiten. `abseits`
nimmt einen Knoten aus dem automatischen Durchlauf. Die Daten sind von Hand gepflegt; ein Abgleich mit dem Handbuch gehört
in die Übertragungs-Pipeline (siehe Spec im privaten Repository). Die Bibliothek
unter `vendor/` (Mermaid und mermaid-flow-player, MIT) aktualisiert
`scripts/vendor-mermaid-flow-player.sh`.
