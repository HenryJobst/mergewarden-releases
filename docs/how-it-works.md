# Funktionsweise und Vertrauensmodell

> **Deutsch** · [English](how-it-works.en.md)

> Stand: Version 0.1.0, 2026-12-04

> **Entwurf.** Diese Seite ist für die Veröffentlichung neben den Programmen
> gedacht. Sie beschreibt, was MergeWarden tut, worauf man sich verlassen kann und
> wo die Grenzen liegen, ohne den Aufbau des Quellcodes zu zeigen. Alle Aussagen
> sind aus dem Nutzerhandbuch und der technischen Dokumentation abgeleitet und
> vor jedem Release gegen sie zu prüfen.

## Was MergeWarden ist

MergeWarden führt einen Arbeitslauf für ein Ticket: Plan, Freigaben, Tests, Review
und Protokoll. Der Agent arbeitet, MergeWarden prüft und hält fest, was geschah.
Die Prüfungen sind deterministisch: Sie beruhen auf Regeln, Diffs, Testläufen und
dem Stand am Host, nicht auf dem Urteil eines Modells.

MergeWarden ist kein Ersatz für Review durch Menschen und keine Sandbox. Es
erzwingt den Ablauf und die Freigaben, es schützt nicht davor, dass ein Agent mit
den Rechten, die er hat, Schaden anrichtet (siehe „Grenzen“).

## Rollen und Freigaben

Jede Rolle hat nur die Rechte ihrer Aufgabe:

- **analyst** liest.
- **developer** setzt um, pusht und veröffentlicht.
- **reviewer** schreibt Diskussionsfäden und Kommentare.
- **tester** (optional) schreibt und führt Tests aus.
- **human** erteilt die Freigaben.

Folgende Entscheidungen gehören ausschließlich der Rolle `human`: Plan freigeben
und zurückziehen, Merge-Bereitschaft bestätigen, abschließen, wieder öffnen,
abbrechen, eine offene Frage beantworten und eine Ausnahme erteilen. Die Prüfung
sitzt in der Fachlogik, nicht in der Kommandozeile oder im MCP-Server; eine
Rolle kann sich diese Rechte nicht selbst geben.

## Der Ablauf eines Laufs

Ein Lauf gehört zu genau einem Ticket und durchläuft die Phasen
`Planning`, `Implementation`, `MergeRequest` und `Done`; dazu kommen `Escalated`
und `Aborted`. Jeder Übergang ist ausdrücklich, typisiert und wird geprüft. Eine
Rückweisung (`rework`) zählt gegen ein Budget (Standard: 3). Ist es verbraucht,
eskaliert der Lauf an einen Menschen; `reopen` gewährt genau einen weiteren Zyklus.

Der Plan wird gegen die Akzeptanzkriterien geprüft, die Abnahme verlangt je
Kriterium ein Urteil mit Beleg und ist an den Diff gebunden. Eine rote Pipeline
verweigert den Abschluss, auch bei gültiger Freigabe.

Optional schreibt ein Tester die Tests vor der Umsetzung. Die Reihenfolge „erst rot,
dann grün“ erzwingt das Werkzeug; der Entwickler darf die Tests des Testers nicht
verändern.

## Wo Konfiguration und Regeln herkommen

MergeWarden liest Konfiguration, Regeln und Prompts aus dem Basis-Branch, nicht
aus dem Arbeitsbaum. Eine Änderung an diesen Dateien im Branch des Agenten ändert
die Regeln dieses Laufs nicht. Eine Konfiguration mit unbekanntem Schlüssel oder
falschem Typ ist ein Fehler mit Fundstelle, kein stiller Standardwert.

## Was auf dem Rechner und am Host geschieht

- **Zwei Programme**, kein Container und kein Hintergrunddienst: `mergewarden`
  (Kommandozeile) und `mergewarden-mcp` (MCP-Server über stdio, ohne offenen Port).
- **Zustand** liegt in Dateien unter `.mergewarden/runs/<ticket>/`: der Stand in
  `run.json`, das Protokoll in `log.jsonl`. Schreibzugriffe sind atomar.
- **Der Host (GitHub, GitLab)** wird nur für das gefragt und beschrieben, was der
  Aufruf braucht: Branch pushen, Merge Request oder Pull Request öffnen, Labels,
  Kommentare, Freigabestand, Pipeline-Status.
- **Der Agent hält keine Tokens.** Eine Agentenrolle erreicht den Host nur über
  einen Vermittler (Broker), der das Token hält. Der Agent wird ohne
  `GITHUB_TOKEN`, `GITLAB_TOKEN` und ähnliche Variablen gestartet. Das Token steht
  weder in der Befehlszeile noch in der Umgebung von `git`.
- **Geheimnis-Scan:** Vor jedem Beitrag am Host prüft MergeWarden den Text auf
  Token und Schlüssel. Ein Treffer verhindert den Beitrag; die Meldung nennt Regel
  und Zeile, nie den Wert.
- **Kennzeichnung:** Jeder Text, den MergeWarden veröffentlicht, trägt in der
  ersten sichtbaren Zeile den Hinweis, dass ein Agent ihn geschrieben hat.

## Was man prüfen kann

Der Stand eines Laufs ist les- und vergleichbar (`status`, `timeline`, `audit`).
Das Protokoll hält Schritte, Befunde und Kosten fest. `doctor` prüft ein Projekt,
ohne etwas zu ändern: Konfiguration, Regeln, Zugang zum Host, Schutz des
Basis-Branches und Labels.

## Grenzen

Diese Punkte sind bekannt und stehen bewusst hier:

- **Keine Sandbox.** Der Agent läuft mit dem `HOME` des Aufrufers, mit dessen
  Dateien und Schlüsselbund. Die gefilterte Umgebung hält nur Tokens des Hosts
  fern. Wer mehr braucht, startet den Befehl in einem Container oder unter einem
  eigenen Benutzer. Als Sandbox ist OpenSandbox geplant (siehe „Geplant“).
- **Der Berechtigungsmodus ersetzt keinen Schutz vor Prompt-Injection.** Er
  verweigert, was nicht erlaubt ist; er schützt nicht davor, dass ein Text im
  Ticket oder im Code den Agenten zu etwas überredet, das erlaubt ist. Der Modus
  `bypassPermissions` wird nicht verwendet.
- **Das Protokoll liegt lokal.** Wer das Laufverzeichnis beschreiben kann, kann
  eine Zeile der Rolle `human` fälschen. Dagegen hält die Fachlogik die Entscheidung,
  der Broker fixiert den Haltepunkt, und jede Bestätigung ist an den Fingerabdruck
  des Diffs gebunden. Vollständig geschlossen ist das nicht.
- **Die Konfiguration des Agenten-Werkzeugs ist nicht durch `init` geschützt.** Dessen
  Einstellungen und Dateien wie `AGENTS.md` liegen im Repository; ein Agent, der sie
  ändern darf, kann seine eigenen Regeln ändern. Heute schützt nur eine Pfadregel, die
  `init` noch nicht schreibt, sodass eine Person sie von Hand einträgt.
- **Das Budget ist eine Grenze mit Überhang:** Claude Code bricht erst nach einem
  Zug ab und kostet dann mehr als angegeben.
- **Ein Checkout führt genau einen aktiven Lauf.**
- **Erprobt ist der Ablauf bisher in einem Probelauf gegen GitLab.** Die
  GitHub-Anbindung ist nur gegen Testserver geprüft, nicht gegen den echten Host.
- **Befunde außerhalb der geänderten Dateien blockieren nie;** Ausnahme ist ein
  geänderter Test des Testers.
- **Es prüft nur bis zum Merge.** Was danach im Betrieb geschieht, ist nicht Teil
  von MergeWarden.

## Geplant

Diese Punkte sind geplant, aber noch nicht umgesetzt. Sie sind keine Zusage, und es
gibt keinen Termin; ein Release beschreibt immer nur, was es kann.

| Grenze heute | Geplante Antwort |
| --- | --- |
| Keine Sandbox, der Agent läuft mit dem `HOME` des Aufrufers | Eine Sandbox für den Agentenlauf auf Basis von OpenSandbox, damit Dateien und Schlüsselbund des Aufrufers außerhalb der Reichweite des Agenten bleiben |
| Das Protokoll liegt nur lokal und lässt sich nicht gegen eine unabhängige Spur prüfen; ein Lauf lässt sich auf einem anderen Gerät nicht fortsetzen | Das Protokoll wandert in das Repository und wird von MergeWarden selbst gepusht, nicht vom Agenten. Der Host hält dann die Spur, gegen die das lokale Protokoll geprüft wird, und ein Lauf wird auf einem anderen Gerät fortsetzbar |
| Dateien des Agenten-Werkzeugs (zum Beispiel dessen Einstellungen und `AGENTS.md`) sind erst durch eine Pfadregel geschützt, die `init` noch nicht schreibt | `init` schreibt den Schutz der Konfiguration des Agenten-Werkzeugs, je Werkzeug hinter einer eigenen Schnittstelle |
| Weitere Dateien, die nie automatisch freigegeben werden sollten (Symlinks, Submodul-Zeiger, `CODEOWNERS`), sind noch nicht erfasst | Diese Dateien kommen als eingebaute kritische Pfade hinzu |
| Neue Regeln wirken sofort | Ein Beobachtungsmodus: eine neue Regel meldet zunächst nur und wird erst nach einer Beobachtungszeit durchgesetzt |
| Erprobt gegen GitLab; GitHub nur gegen Testserver, die Pipeline-Vorlage nicht gegen einen echten Runner | Probeläufe gegen GitHub und einen echten Runner |
| Ein Katalog zur Prüfung der Sicherheitsgrenzen fehlt | Eine Sicherheitsprüfung der eigenen Grenzen mit einem Szenariokatalog, der als Testsuite läuft |

Weitere geplante Funktionen:

- Befunde nach Ursache gruppieren, bevor ein Rework beginnt.
- Prompts der Rollen je Projekt und je Aufruf ergänzen.
- Programmausgaben in weiteren Sprachen.
- JSON-Schemas für die Verträge der Tester-Rolle.

## Stand dieser Seite

Diese Seite beschreibt die Version des jeweiligen Releases. Vor jedem Release ist
sie gegen das Handbuch und die technische Dokumentation zu prüfen.
