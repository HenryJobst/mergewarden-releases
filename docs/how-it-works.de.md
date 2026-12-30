# Funktionsweise und Vertrauensmodell

> **Deutsch** · [English](how-it-works.md)

> Stand: Version 0.3.2, 2026-12-30

## Was MergeWarden ist

MergeWarden führt einen Durchlauf je Ticket: Plan, Freigaben, Tests, Review
und Protokoll. Der Agent arbeitet, MergeWarden prüft und hält fest, was geschah.
Die Prüfungen sind deterministisch: Sie beruhen auf Regeln, Diffs, Testläufen und
dem Stand am Host, nicht auf dem Urteil eines Modells.

MergeWarden ist kein Ersatz für Review durch Menschen. Es
erzwingt den Ablauf und die Freigaben, es schützt nicht davor, dass ein Agent mit
den Rechten, die er hat, Schaden anrichtet; was er erreicht, begrenzt erst die [Sandbox](sandbox.de.md) (siehe „Grenzen“).

## Rollen und Freigaben

Jede Rolle hat nur die Rechte ihrer Aufgabe:

- **analyst** liest.
- **developer** setzt um, pusht und veröffentlicht.
- **reviewer** schreibt Diskussions-Threads und Kommentare.
- **tester** (optional) schreibt und führt Tests aus.
- **human** erteilt die Freigaben.

Folgende Entscheidungen gehören ausschließlich der Rolle `human`: Plan freigeben
und zurückziehen, Merge-Reife bestätigen, abschließen, wieder öffnen,
abbrechen, eine offene Frage beantworten und eine Ausnahme erteilen. Die Prüfung
sitzt in der Fachlogik, nicht in der Kommandozeile oder im MCP-Server.

Die Rolle nennt der Aufrufer beim Start. Damit ein Agent sie nicht einfach
wählt, lehnen Kommandozeile und MCP-Server die Rolle `human` ab, wenn der Prozess
zu einem Agentenlauf gehört. Zwei Merkmale zeigen das an. Das erste ist die
Markierung `MERGEWARDEN_AGENT_RUN` in der Umgebung: `mergewarden agent` setzt
sie, und jeder Projektbefehl, den MergeWarden startet (Tests, Prüfschritte,
`mutate`), trägt sie auch dann, wenn eine Person den Aufruf auslöst. Dasselbe gilt
für Hooks und Filter, die MergeWarden über git startet. Das zweite
ist die Kette der Elternprozesse: Hängt ein `mergewarden agent` darin, gilt der
Prozess als Teil des Agentenlaufs, auch wenn der Agent die Variable entfernt hat.
Unter Linux und Windows fängt das auch einen Prozess, der sich per Doppel-Fork vom
Agenten löst (Linux: `agent` nimmt Verwaiste auf und beendet sie am Ende des
Laufs; Windows: ein benannter Job). Lässt sich die Herkunft nicht feststellen,
bleibt `human` erlaubt, damit ein Start von Hand im Terminal oder aus dem
mergewarden-monitor immer geht. Eine Person gibt deshalb in einem eigenen
Terminal frei, nicht aus dem Inneren eines Agentenlaufs (ADR 261222-213739).

## Der Ablauf eines Durchlaufs

Ein Durchlauf gehört zu genau einem Ticket und durchläuft die Phasen
`Planning`, `Implementation`, `MergeRequest` und `Done`; dazu kommen `Escalated`
und `Aborted`. Jeder Übergang ist ausdrücklich, typisiert und wird geprüft. Eine
Nacharbeit (`rework`) zählt gegen ein Budget (Standard: 3). Ist es verbraucht,
eskaliert der Durchlauf an einen Menschen; `reopen` gewährt genau einen weiteren Zyklus.

Der Plan wird gegen die Akzeptanzkriterien geprüft, die Abnahme verlangt je
Kriterium ein Urteil mit Beleg und ist an den Diff gebunden. Eine rote Pipeline
verweigert den Abschluss, auch bei gültiger Freigabe.

Optional schreibt ein Tester die Tests vor der Umsetzung. Die Reihenfolge „erst rot,
dann grün“ erzwingt das Werkzeug; der Entwickler darf die Tests des Testers nicht
verändern.

## Wo Konfiguration und Regeln herkommen

MergeWarden liest Konfiguration, Regeln und Prompts aus dem Basis-Branch, nicht
aus dem Arbeitsbaum. Eine Änderung an diesen Dateien im Branch des Agenten ändert
die Regeln dieses Durchlaufs nicht. Eine Konfiguration mit unbekanntem Schlüssel oder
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
  einen Broker, einen Zwischenprozess, der das Token hält. Der Agent wird ohne
  `GITHUB_TOKEN`, `GITLAB_TOKEN` und ähnliche Variablen gestartet. Das Token steht
  weder in der Befehlszeile noch in der Umgebung von `git`.
- **Geheimnisprüfung:** Vor jedem Beitrag am Host prüft MergeWarden den Text auf
  Token und Schlüssel. Ein Treffer verhindert den Beitrag; die Meldung nennt Regel
  und Zeile, nie den Wert.
- **Kennzeichnung:** Jeder Text, den MergeWarden veröffentlicht, trägt in der
  ersten sichtbaren Zeile den Hinweis, dass ein Agent ihn geschrieben hat.

## Was man prüfen kann

Der Stand eines Durchlaufs ist les- und vergleichbar (`status`, `timeline`, `audit`).
Das Protokoll hält Schritte, Befunde und Kosten fest. `doctor` prüft ein Projekt,
ohne etwas zu ändern: Konfiguration, Regeln, Zugang zum Host, Schutz des
Basis-Branches und Labels.

## Grenzen

Diese Punkte sind bekannt:

- **Die Sperre für `human` im Agentenlauf ist ein Schutz vor Versehen, keine Sicherheitsgrenze.**
  Ein Agent, der mit den Rechten des Aufrufers läuft und gezielt angreift, kann sie umgehen: mit `ptrace` oder
  `/proc` gegen den Startprozess, durch das Beenden von `mergewarden agent`, über einen Dienst, der
  nicht sein Kind ist (`systemd-run --user`, `at`, `cron`, ein laufender `tmux`-Server, `schtasks`, WMI)
  und unter Windows über das Kopieren des Job-Handles. **Unter macOS ist die Lücke offen:** Dort gibt es
  weder Aufnahme von Verwaisten noch einen Job. Eine freie Shell, ein Doppel-Fork und das Entfernen der
  Variable zusammen führen zu `human`. Im Kubernetes-Betrieb läuft der Launcher außerhalb der Sandbox;
  dort schützen die Markierung und die Grenze der Sandbox, die Prüfung der Elternkette nicht.
- **Ohne Sandbox gibt es keine Isolation.** Schaltet das Projekt sie für Claude Code ab (`sandbox.off`) oder starten Sie
  einen freien Befehl hinter `--`, läuft der Agent mit dem `HOME` des Aufrufers, mit dessen
  Dateien und Schlüsselbund. Die gefilterte Umgebung hält nur Tokens des Hosts fern.
- **Die [Sandbox](sandbox.de.md) hat Grenzen.** `mergewarden agent --harness …` startet Claude Code oder OpenCode in einer
  lokalen virtuellen Maschine, unter Linux und auf Macs mit Apple-Prozessor. OpenCode läuft nur dort, mit einem
  [Anbieter](glossary.de.md) Ihrer Wahl. Ein erlaubter Host bleibt ein Weg nach außen,
  Testergebnisse bleiben Aussagen des Gasts, und wer nach dem Lauf Code des Agenten auf dem Host startet, ist nicht
  geschützt.
- **Der Berechtigungsmodus ersetzt keinen Schutz vor Prompt-Injection.** Er
  verweigert, was nicht erlaubt ist; er schützt nicht davor, dass ein Text im
  Ticket oder im Code den Agenten zu etwas überredet, das erlaubt ist. Der Modus
  `bypassPermissions` wird nicht verwendet.
- **Das Protokoll liegt im Arbeitsbaum und ist dort beschreibbar.** Wer das Laufverzeichnis
  beschreiben kann, kann eine Zeile der Rolle `human` fälschen. Dagegen hält die Fachlogik
  die Entscheidung, der Broker fixiert den Haltepunkt, jede Bestätigung ist an den
  Fingerabdruck des Diffs gebunden, und MergeWarden vergleicht die Laufakte mit dem Stand
  am Host (ADR 261209-061215). Vollständig geschlossen ist das nicht.
- **Der Schutz der Konfiguration des Agenten-Werkzeugs ist eine Grundlage, kein Siegel.**
  `init` schreibt die Verbote für Claude Code und OpenCode und die Pfadregel `APPROVAL-06`
  für die Dateien, die einem Agenten Werkzeuge oder Rechte geben (Einstellungen, `.mcp.json`,
  `AGENTS.md`, `CODEOWNERS`). `Bash` bleibt erlaubt, und für ein Werkzeug, das `init` nicht
  kennt, trägt eine Person die Pfadregel von Hand ein.
- **Das Budget ist eine Grenze mit Überhang:** Claude Code bricht erst nach einem
  Zug ab und kostet dann mehr als angegeben. OpenCode beendet MergeWarden einige Schritte nach dem Erreichen, und ohne
  bekannten Preis begrenzt `--budget` einen Lauf mit OpenCode nicht. Hart begrenzt nur ein Limit beim Anbieter.
- **Ein Checkout führt genau einen aktiven Durchlauf.**
- **Lokale Ergebnisse kann ein Agent beeinflussen.** Der lokale Lauf ist keine verlässliche
  Prüfinstanz: Was Tests, Prüfschritte und Protokoll melden, liegt im Arbeitsbaum des Agenten.
  Der Pipeline-Modus, der die Prüfung auf den CI-Runner verlegt, folgt in einer späteren Version.
- **Der Testjob der GitLab-Vorlage schützt nur die Tokens, die er kennt.** Code aus dem
  Merge Request kann die Variablen der Shell des Runners lesen. Die Vorlage bricht ab, wenn
  der Job eines der Tokens von MergeWarden sieht; jede andere geheime CI-Variable muss das
  Projekt selbst auf andere Jobs beschränken. `CI_JOB_TOKEN` gibt GitLab jedem Job; es bleibt
  lesbar und gilt, solange der Job läuft.
- **Die GitLab-Vorlage hat eine bekannte Lücke.** Der Job `tests` führt erst die Prüfschritte
  und danach die Testbefehle im selben Dateisystem aus. Testcode aus dem Merge Request kann
  deshalb `check-steps.json` überschreiben und einen roten Prüfschritt als grün ausgeben. Bei
  kritischen Änderungen hilft die Freigabe einer zweiten Person, bei allen anderen gibt es kein
  Gegenmittel.
- **Erprobt ist der Ablauf bisher in einem Probelauf gegen GitLab und in einem Lauf gegen GitHub.**
  Der GitHub-Lauf war das öffentliche Beispiel-Repository (`HenryJobst/mergewarden-example`, Release 0.2.0);
  darüber hinaus ist die GitHub-Anbindung nur gegen Testserver geprüft.
- **Befunde außerhalb der geänderten Dateien blockieren nie;** Ausnahme ist ein
  geänderter Test des Testers.
- **Es prüft nur bis zum Merge.** Was danach im Betrieb geschieht, ist nicht Teil
  von MergeWarden.

## Geplant

Diese Punkte sind geplant, aber noch nicht umgesetzt. Sie sind keine Zusage, und es
gibt keinen Termin; ein Release beschreibt immer nur, was es kann.

| Grenze heute | Geplante Antwort |
| --- | --- |
| Die Sandbox gibt es nur für Claude Code und OpenCode und nicht unter Windows | Weitere Agenten-Werkzeuge in der Sandbox, Windows und im Kubernetes-Cluster OpenSandbox |
| Weitere Dateien, die nie automatisch freigegeben werden sollten (Symlinks, Submodul-Zeiger, `CODEOWNERS`), sind noch nicht erfasst | Diese Dateien kommen als eingebaute kritische Pfade hinzu |
| Erprobt gegen GitLab und in einem Lauf gegen GitHub (Beispiel-Repository), sonst GitHub nur gegen Testserver; die Pipeline-Vorlage nicht gegen einen echten Runner | Weitere Probeläufe gegen GitHub und ein Probelauf gegen einen echten Runner |
| Ein Katalog zur Prüfung der Sicherheitsgrenzen fehlt | Eine Sicherheitsprüfung der eigenen Grenzen mit einem Szenariokatalog, der als Testsuite läuft |

Weitere geplante Funktionen:

- Prompts der Rollen je Projekt und je Aufruf ergänzen.
- Programmausgaben in weiteren Sprachen.

## Stand dieser Seite

Diese Seite beschreibt die Version des jeweiligen Releases. Vor jedem Release ist
sie gegen das Handbuch und die technische Dokumentation zu prüfen.
