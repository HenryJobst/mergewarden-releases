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
