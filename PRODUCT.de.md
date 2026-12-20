# Produkt

> **Deutsch** · [English](PRODUCT.md)

<!-- impeccable:product-schema 1 -->

Diese Datei beschreibt die Website mergewarden.de (Quelle in `site/`), einschließlich des Bereichs zu
mergewarden-monitor. Die Programme selbst beschreibt sie nur so weit, wie die Website sie darstellt.

## Platform

web

## Nutzer

Die Seite spricht drei Gruppen an:

- Entwickler, die mit einem Coding-Agenten arbeiten und ihm nicht ungeprüft trauen wollen.
- Teamleads und Architekten, die Agenten im Team einführen und Freigaben, Rollen und Nachweise verantworten.
- Menschen aus Security und Compliance, die in Firma oder Behörde über die Zulassung mitentscheiden.

Mit den Programmen arbeiten am Ende Entwickler. Die beiden anderen Gruppen brauchen die Belege, um die Nutzung
empfehlen oder zulassen zu können.

## Zweck

Die Seite soll vom Ansatz überzeugen: Die Prüfungen und Freigaben liegen außerhalb des Agenten, in Code, den er
nicht ändern kann. Ein Besuch ist gelungen, wenn die Person verstanden hat, warum das nötig ist, was es leistet und
wo es endet. Der Download ist der nächste Schritt, aber nicht das vorrangige Ziel.

## Positionierung

MergeWarden ist eine deterministische Leitplanke für KI-gestützte Entwicklung:

- Plan, Tests, Befunde und die Prüfung vor dem Merge prüft Code ohne Modell; dieselbe Eingabe ergibt dasselbe
  Ergebnis.
- Freigaben erteilen nur Menschen, gebunden an den bestätigten Stand.
- Der Agent hält keine Zugangsdaten für den Git-Host; ein eigener Prozess spricht mit dem Host.
- Regeln und Konfiguration kommen aus dem Basis-Branch, nicht aus dem Arbeitsbaum des Agenten.

## Nutzungsumfeld

Besucher kommen über das GitHub-Repository `HenryJobst/mergewarden-releases` oder direkt auf mergewarden.de. Sie
prüfen die Aussagen an den Dokumenten im Repository (Nutzerhandbuch, Funktionsweise, Einordnung zum Stand der
Technik). Die Programme laufen lokal oder in der eigenen CI, mit GitHub oder GitLab als Host.

## Fähigkeiten und Grenzen

- Statische Seite ohne Build und ohne Abhängigkeiten, ausgeliefert über GitHub Pages.
- Zweisprachig: Englisch als Standard, Deutsch unter `de/`. Jede Änderung erfolgt in beiden Sprachen.
- MergeWarden ist keine Sandbox. Heute läuft der Agent über Claude Code. Die Grenzen stehen offen auf der Seite.
- Geplantes wird als geplant benannt, ohne Versprechen und ohne Termin.
- Kein gehosteter Dienst: Zwei Programme (Kommandozeile und MCP-Server) zum Herunterladen.
- Lizenz FSL-1.1-ALv2: keine Open-Source-Lizenz im Sinne der Open Source Definition, Quellcode nicht enthalten.
- Begriffe folgen dem Glossar (`docs/glossary.de.md`).
- Entschieden am 2026-12-17: Die Seiten werden neu gestaltet. DESIGN.md hält das neue Aussehen fest.

## Marke

- Namen: MergeWarden, mergewarden-monitor, Domain mergewarden.de. Der Name „MergeWarden“ ist von der Lizenz nicht
  erfasst.
- Ton: nüchtern und belegt. Jede Behauptung hat einen Beleg, Grenzen stehen offen da, keine Werbesprache.
- Aussehen (gewählt am 2026-12-17): der Standard für Seiten von Entwicklerwerkzeugen, konsequent ausgeführt; Messlatte: linear.app.

## Vorhandene Belege

- Dokumentation in `docs/`, darunter `how-it-works`, `landscape-assessment` und `development-effort`.
- Animierter Ablauf unter `site/workflow-preview/` und `site/de/workflow-vorschau/`.
- Kennzahlen zum Entwicklungsaufwand, jeweils mit Datum.
- Es gibt keine Kundenstimmen, Fallstudien, Referenzkunden oder Presse; nichts davon wird erfunden. Die
  Download-Zahlen enthalten automatisierte Zugriffe und belegen keine Verbreitung.

## Grundsätze

1. Erst erklären, warum die Prüfung außerhalb des Agenten liegen muss, dann anbieten.
2. Jede Aussage ist im Repository nachprüfbar.
3. Grenzen gehören zur Argumentation und werden nicht versteckt.
4. Die Seite beschreibt nur, was das veröffentlichte Release kann.
5. Entwickler können handeln; Teamleads und Security finden ihre Belege, ohne die Programme zu installieren.
