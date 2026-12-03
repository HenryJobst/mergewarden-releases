# Webseite (Entwurf)

Statische Seite für mergewarden.de, abgeleitet von der Vorlage `workbench-website`
(Gestaltung, Impressum und Datenschutz übernommen, Inhalt neu). Deutsch unter
`index.html`, Englisch unter `en/index.html`. Kein Build, keine Abhängigkeiten.

Noch nicht ausgeliefert: Die Domain zeigt weiter auf die alte Seite.

## Umstellung von mergewarden.de

1. Dieses Repository wird öffentlich (oder der Tarif erlaubt Pages für private
   Repositories).
2. Einstellungen, Pages: Quelle „GitHub Actions“.
3. In `workbench-website` die Pages-Domain entfernen und die Datei `CNAME` löschen;
   eine Domain gehört nur zu einem Repository.
4. In `.github/workflows/pages.yml` den Trigger um `push` auf `site/**` erweitern
   und den Workflow einmal von Hand starten.
5. Einstellungen, Pages: Domain `mergewarden.de` eintragen, „Enforce HTTPS“ setzen.
6. DNS prüfen: Die Einträge müssen auf GitHub Pages zeigen (vermutlich unverändert).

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
