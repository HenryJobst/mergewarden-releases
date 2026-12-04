# Webseite

Statische Seite für mergewarden.de, abgeleitet von der Vorlage `workbench-website`
(Gestaltung, Impressum und Datenschutz übernommen, Inhalt neu). Deutsch unter
`index.html`, Englisch unter `en/index.html`. Kein Build, keine Abhängigkeiten.

Ausgeliefert über GitHub Pages unter `henryjobst.github.io/mergewarden-releases`; die Domain mergewarden.de zeigt noch auf die alte Seite. Der Workflow `pages` deployt bei jedem Push auf `site/**`.

## Umstellung von mergewarden.de

1. Erledigt: Das Repository ist öffentlich, die Pages-Quelle ist „GitHub Actions“.
2. In `workbench-website` die Pages-Domain entfernen und die Datei `CNAME` löschen;
   eine Domain gehört nur zu einem Repository.
3. Einstellungen, Pages: Domain `mergewarden.de` eintragen, „Enforce HTTPS“ setzen.
4. DNS prüfen: Die Einträge müssen auf GitHub Pages zeigen (vermutlich unverändert).

## Animierter Ablauf

`workflow-vorschau/` und `en/workflow-preview/` zeigen den Ablauf eines Laufs als
Diagramm. Die Daten stehen in `generated/workflow-daten.de.json` und `.en.json` und
bilden den Stand des aktuellen Releases ab. Neue Stufen kommen mit der Umsetzung hinzu:
Phase und Übergänge in beiden Dateien ergänzen, `npm test` (oder `node --test`)
prüft, dass die Ziele existieren, alles erreichbar ist und Deutsch und Englisch
übereinstimmen. Die Daten sind von Hand gepflegt; ein Abgleich mit dem Handbuch gehört
in die Übertragungs-Pipeline (siehe Spec im privaten Repository). Die Bibliothek
unter `vendor/` (Mermaid und mermaid-flow-player, MIT) aktualisiert
`scripts/vendor-mermaid-flow-player.sh`.
