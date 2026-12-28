# MCP-Server

> **Deutsch** · [English](mcp.md)

> Stand: Version 0.3.1, 2026-12-28

`mergewarden-mcp` stellt denselben Durchlauf wie die CLI über das
[Model Context Protocol](https://modelcontextprotocol.io/) bereit. Ein Agent
ruft Werkzeuge auf, statt Unterprozesse zu starten und Textausgaben zu deuten.
Die Anwendungsschicht ist dieselbe; es gibt keine zweite Wahrheit über
Übergänge.

Auf dieser Seite:

<!-- toc -->
- [Installation](#installation)
- [Start](#start)
- [Anbindung im Agenten](#anbindung-im-agenten)
- [Werkzeuge](#werkzeuge)
- [Ergebnisse](#ergebnisse)
  - [Sicherung des Durchlaufs](#sicherung-des-durchlaufs)
- [Rolle und Fehler](#rolle-und-fehler)
- [Sprache und Messung](#sprache-und-messung)
- [Grenzen](#grenzen)
<!-- /toc -->

## Installation

Das Binary wird aus dem Workspace gebaut oder direkt installiert:

```bash
cargo install --path crates/mergewarden_mcp
cargo build -p mergewarden_mcp --release
```

`cargo install` legt `mergewarden-mcp` in `~/.cargo/bin` ab; der Release-Build
liegt unter `target/release/mergewarden-mcp`. Voraussetzung ist die gepinnte
Toolchain (`rust-toolchain.toml`), mindestens jedoch Rust 1.89.

## Start

Der Server spricht ausschließlich JSON-RPC über stdin und stdout. Er läuft, bis
der Client die Verbindung schließt.

```bash
mergewarden-mcp --lang de --role developer
mergewarden-mcp --state-file .mergewarden/runs --max-reworks 5 --timings
```

| Option | Umgebung | Standard | Wirkung |
| --- | --- | --- | --- |
| `--state-file <DIR>` | `MERGEWARDEN_STATE_FILE` | `.mergewarden/runs` | Wurzel der Laufverzeichnisse |
| `--run <RUN>` | `MERGEWARDEN_RUN` | – | Lauf bei mehreren: Verzeichnisname oder Ticket-Referenz |
| `--expected-git-dir <DIR>` | `MERGEWARDEN_EXPECTED_GIT_DIR` | – | Erwartetes gemeinsames Git-Verzeichnis; bei Abweichung startet der Server nicht |
| `--rules-dir <DIR>` | `MERGEWARDEN_RULES_DIR` | `.mergewarden` | Verzeichnis mit `rules.json`, `rules/*.md` und `rules/*.json` |
| `--rule-language <LANG>` | `MERGEWARDEN_RULE_LANGUAGE` | keins | Sprachsätze, gegen die die Schwere von Befunden gebunden wird |
| `--role <analyst\|developer\|reviewer\|tester\|human>` | `MERGEWARDEN_ROLE` | `developer` | Rolle, mit der der Server Befehle ausführt; bestimmt die Rechte |
| `--max-reworks <N>` | – | `3` | Nacharbeitsbudget neuer Durchläufe |
| `--max-reviews <N>` | – | `3` | Prüfrunden über neue Änderungen; eine Wiederverwendung kostet nichts |
| `--max-test-seconds <SECONDS>` | – | keins | Zeitbudget eines Testlaufs; eine Überschreitung ist ein Befund |
| `--lang <de\|en>` | `MERGEWARDEN_LANG` | Locale, sonst Englisch | Sprache aller Antworten |
| `--timings` | `MERGEWARDEN_TIMINGS=1` | aus | Dauer jedes Werkzeugaufrufs auf stderr |

## Anbindung im Agenten

Jeder MCP-Client konfiguriert den Server als Kommando mit Argumenten. Ein
typischer Eintrag sieht so aus:

```json
{
  "mcpServers": {
    "mergewarden": {
      "command": "mergewarden-mcp",
      "args": ["--role", "developer", "--lang", "de"]
    }
  }
}
```

Für Freigaben startet ein Mensch denselben Server mit `--role human`. Ein
Agent, der sich selbst freigeben könnte, würde die Regel aushebeln; deshalb ist
die Rolle keine Werkzeugoption, sondern eine Startoption. Unter einem Agentenlauf
startet der Server mit `--role human` nicht: Ist `MERGEWARDEN_AGENT_RUN` gesetzt
oder hängt ein `mergewarden agent` in der Elternkette, endet er mit Exit-Code 1 und
einem Satz auf der Fehlerausgabe, bevor er etwas liest
(ADR 261222-213739).

Mit einer Agentenrolle erreicht der Server den Host nur über den Broker, der den
Durchlauf bedient (`mergewarden agent`): `open_mr` und `close` scheitern ohne ihn mit
einem festen Satz, statt mit dem Token aus der Umgebung zu arbeiten
(ADR 261122-162820).

Mit `MERGEWARDEN_STATE=broker` schickt der Server jeden Werkzeugaufruf eines Agenten, der den Durchlauf liest oder
ändert, als Befehl an den Broker (ADR 261224-002848). Die Antwort ist dann der Text der CLI, ohne
strukturierte Felder; endet der Befehl nicht mit Exit-Code 0, ist sie ein Fehler. Werkzeuge einer Person lehnt der
Server auf diesem Weg ab. In der [Sandbox](sandbox.de.md) gilt dieser
Weg immer; auf dem Host ändert sich ohne die Variable nichts.

Der frühere Schalter `--actor` ist ersetzt und wird nicht als Alias
weitergeführt: Ein Aufruf mit `--actor` bricht am Argumentparser, statt still als
`developer` zu laufen. Die Migration ersetzt `--actor agent` durch
`--role developer` (oder `analyst`/`reviewer`/`tester`), `--actor human` durch
`--role human` und `MERGEWARDEN_ACTOR` durch `MERGEWARDEN_ROLE`; eine noch
gesetzte `MERGEWARDEN_ACTOR` (auch leer) bricht den Start ab. Die Rolle steht
weiter im Protokollfeld `actor`.

Der Server startet keinen Agenten und hat deshalb kein Werkzeug und keinen Parameter für den Zusatz
zum Prompt eines Aufrufs (`mergewarden agent --prompt-append`, nur CLI;
ADR 261206-184949, Punkt 12). Die Projektdateien (`append.md`,
`<rolle>.append.md`) und die Ausgabesprache (`prompts.output_language`) wirken für jeden Agenten,
den `mergewarden agent` startet, gleich, ob er den MCP-Server nutzt oder die CLI. Ein späteres Werkzeug,
das einen Agenten startet, bekäme den Parameter `prompt_append` nur für die Rolle `human`.

## Werkzeuge

| Werkzeug | Argument | Wirkung |
| --- | --- | --- |
| `start` | `ticket` (Referenz, z. B. `42`, `local:7`, `gitlab:host/projekt#42`) | Legt einen Durchlauf an und setzt ihn nach `Planning` |
| `status` | `json` (optional, boolean) | Berichtet den gespeicherten Durchlauf oder einen Hinweis; darunter die blockierenden Befunde aus `findings.json`, nach Regel und Datei gruppiert (ADR 261207-090903), ohne ausgenommene Befunde und ohne `MW-CHECK-01`, die menschlichen Ausnahmen des Durchlaufs und eine Zeile mit den Regeln, die in der letzten Prüfrunde nur beobachtet haben (ADR 261207-073109). In der Planung nach `reopen` zusätzlich die Rückmeldung am Merge Request: Zahl der Threads und Kommentare, die ersten drei, im Payload `host_feedback` mit `threads`, `comments`, `omitted`, `unchecked` und `unchecked_authors` (Verfasser, deren Rechte nicht prüfbar waren; ADR 261207-115121). In der Umsetzung zusätzlich, was für `open_mr` noch fehlt (Planfreigabe, Regelauswertung, Review, Abnahme, bei Haltepunkt die Bestätigung, je mit der Rolle), im Payload `open_readiness` mit `ready` und `missing` (`plan_approval`, `rules_not_evaluated`, `review`, `acceptance`, `confirmation`, `plan_changed`, `basis_changed`, `blocking_findings`), ein Lesefehler als `open_readiness_error` (#216). Mit `json: true` liefert er statt des Textes das JSON-Dokument von `status --json` (Phasenkette, Schritte, `waiting_for`, `next_step`; ADR 261214-113222) |
| `timeline` | – | Gibt das Protokoll des Durchlaufs als Zeitleiste aus, ältester Eintrag zuerst |
| `metrics` | – | Kennzahlen über alle Durchläufe des Projekts: Nacharbeiten, Dauer, Median, Zeit je Phase; beobachtete Regeln stehen in einer eigenen Zeile, getrennt von den gezählten (ADR 261207-073109) |
| `audit` | – | Entscheidungen aller Durchläufe als Audit: was entschieden wurde und wie es ausging |
| `classes` | – | Regeln, die in mehreren Durchläufen wiederkamen, mit ihrer Durchsetzung, und die längste Kette je Aufgabe |
| `drift` | – | Vergleicht jede Planfreigabe mit dem heutigen Stand: bewegter Commit und geänderter Regel-Digest |
| `init` | `harness` (optional: Liste aus `claude-code`, `opencode`; ohne Angabe alle) | Nur eine Person (`--role human`): legt `.mergewarden/config.json`, die Vorlage der Freigaberegeln, den Schutz der Agenten-Harnesses (`.claude/settings.json`, `opencode.json`; der Parameter `harness` nennt die zu schreibenden, ohne Angabe alle) und die Labels am Host an; überschreibt nie eine vorhandene Datei |
| `doctor` | – | Nur eine Person (`--role human`): prüft lesend Konfiguration, Regeln, CI-Prüfungen, die unter `tests` fehlen, Host, Rechte des Zugangs, Branch-Schutz, Freigabe-Einstellung und Labels und nennt je Mangel die Abhilfe; ein Mangel ist Inhalt der Antwort (`structuredContent.healthy`, `defects`), kein Fehler des Werkzeugs |
| `approval_evaluate` | `kind` (optional: `diff` wie die Pipeline, Standard, oder `plan` als reine Vorschau), `judgement` (optional: Urteilsdatei des Prüfers nur für die Vorschau; eine Agentenrolle nennt eine Datei in Projekt oder Laufverzeichnis) | Nur lesend, für jede Rolle: zeigt, ob die Änderung eine Freigabe verlangt (nötig, nicht nötig, Urteil fehlt), die Gründe mit ihrer Quelle (Label, Konfigurationsänderung, kritischer Pfad, Pfadregel mit Kennung und höchstens zehn Pfaden, verbale Regel) und die Konflikte der Regeln als `MW-APPROVAL-001` bis `003` (nicht blockierend) und die Treffer beobachteter Regeln (`Mode: observe`), die keine Freigabe verlangen. Regeln, `critical_paths` und Label-Einstellung kommen vom Basis-Branch, nie aus dem Arbeitsbaum, die Dateien aus dem Diff dagegen. Das Label am Merge Request prüft nur die Pipeline. Eine ungültige Regeldatei ist ein Fehler; bei `code_approval: off` wird nichts gelesen. CLI: `mergewarden approval-evaluate`. Das Urteil zu verbalen Regeln schreibt der Review-Job des Projekts, nie MergeWarden; Format und Pflichten stehen im [Handbuch](guide.de.md#urteil-des-prüfers) (ADR 261126-104955) |
| `open_mr` | – | Nur Entwickler und Mensch: committet den Code mit den Pfaden des Diffs, pusht und öffnet oder aktualisiert den Merge-Request. In einem gesicherten Durchlauf (ADR 261207-115121) muss sein Branch ausgecheckt sein, sonst nennt der Fehler `resume`; ohne Sicherung legt `open_mr` den Branch an wie bisher. Mit `diff_review_before_mr` veröffentlicht es nichts, solange eine Person den Diff nicht bestätigt hat, und nennt, was fehlt; ohne die Einstellung prüft es Planfreigabe, Review und Abnahme selbst (ADR 261125-235734). Außer auf GitHub vergleicht es im Durchgang, der den Merge Request öffnet, die Laufakte mit dem Stand am Host und lehnt bei einem Befund `MW-RECORD-001` bis `-003` ab; die Meldung nennt je Befund den `except`-Befehl. Ein Agent fragt den Host über seinen Broker, ohne Broker scheitert `open_mr` (ADR 261209-061215). Ist der Merge Request schon offen und gibt es keinen neuen Code, ändert der Aufruf nichts am Host und antwortet mit `already_open: true` (#206) |
| `advance` | – | Tut den nächsten Schritt, den die Rolle des Servers darf, oder sagt, wer dran ist (#152): Wenn nichts fehlt und die Rolle veröffentlichen darf, dieselbe Antwort wie `open_mr`; sonst ohne Protokollzeile `structuredContent` mit `action` `waiting` (und `missing` wie `open_readiness` in `status`), `next` (mit `command` und `role`) oder `nothing`. `waiting` und `next` entsprechen dem Ausstiegscode 3 der CLI (`mergewarden advance`); mit `diff_review_before_mr` veröffentlicht das Werkzeug nie |
| `close` | – | Nur Entwickler und Mensch: löscht den Branch eines fertigen Durchlaufs, lokal und beim Host; das Laufverzeichnis bleibt. Ein Branch, den es nicht mehr gibt, ist kein Fehler: `branch` im Payload nennt `local` und `host` mit `deleted` oder `absent`. Ein ausgecheckter Branch ist ein Fehler, der den Wechsel auf den Basis-Branch vorschlägt (ADR 261208-204622). Unter dem Broker löscht ein Agent den Branch beim Host erst nach dem Merge seines Merge Requests (ADR 261209-061215) |
| `discuss` | – | Legt für jeden blockierenden Befund einen Diskussions-Thread am Pull Request an; ein Befund mit Thread bleibt unberührt; Rolle `reviewer` oder `human` |
| `pipeline_retrigger` | `pr` (optional; ohne sie der Pull Request des Durchlaufs) | Nur eine Person (`--role human`): startet den Job `approval` der Pipeline neu, wenn für den Stand ein gültiges Approve einer zweiten Person vorliegt, und nur diesen Job; ohne Approve tut es nichts und sagt es. Es wartet nicht; das Warten bietet `mergewarden pipeline retrigger --wait` an der CLI. Ein Agent bittet den Broker (`pipeline.retry`) |
| `sync` | – | Nur eine Person (`--role human`): fragt das Ticket nach der Planfreigabe; ein berechtigtes Label oder `/approve-plan` als erste Zeile eines Kommentars nach der Anfrage übernimmt der Durchlauf wie `approve_plan` (Quelle `ticket-label` oder `ticket-command` im Protokoll). Fehlt die Anfrage zum Plan, stellt `sync` sie ein, höchstens einmal je Plan-Fingerabdruck. Mit `diff_review_before_mr` fragt `sync` danach ebenso nach der Merge-Reife: Ein geprüfter Diff bekommt seine Anfrage, und das Label `merge-ready` oder `/confirm-merge-ready` übernimmt der Durchlauf wie `confirm_merge_ready`, gebunden an den Diff, den die Person sah. Setzt kein Label und schreibt keinen Befehl; bei einem lokalen Ticket gibt es nichts zu fragen. Ein Agent hat dafür keine Operation, der Broker fragt im Faden |
| `approve_plan` | – | Plan-Freigabe, nur mit `--role human`; verlangt gültige und prüfbare `criteria.json`, bei vorhandenem `ticket.md` auch `analysis.json` und Kriterien mit passender Herkunft, und einen Plan ohne offene Rückfrage, der die Planprüfung besteht; bindet dessen Fingerabdruck. In der Umsetzung erneuert derselbe Aufruf die Freigabe, wenn sich die Regeldateien des Basis-Branches seit der Freigabe geändert haben und der Plan derselbe ist; die Phase bleibt. Jede Erneuerung prüft den Plan neu, in jedem Projekt, mit Tester an oder aus, und bindet den Plan, den sie geprüft hat. Im Stand `merge-request` gibt es nichts zu erneuern (ADR 261126-151914) |
| `revoke_plan` | – | Nimmt die Planfreigabe zurück und führt zurück nach `Planning`, nur mit `--role human` |
| `reject_plan` | `reason` oder `from` (Markdown-Datei), genau eines | Weist den Plan in `Planning` mit einer Anmerkung zurück, nur mit `--role human`: hängt sie an die Anmerkungen der laufenden Planung an, der Agent liest alle beim nächsten Planungsaufruf; Phase, Nacharbeits-Budget und Freigabe bleiben, `approve_plan` leert die Anmerkungen. CLI: `mergewarden reject-plan` |
| `run_tests` | `command` (Programm und Argumente; leer lässt die konfigurierten Testbefehle `tests` für die geänderten Dateien laufen), `gate` (führt das Test-Gate `gate` der Konfiguration aus statt der Tests; zusammen mit `command` abgelehnt, ohne `gate` in der Konfiguration ebenso) | Führt den Befehl ohne Shell aus, misst die Dauer und legt `tests.json` ab; ohne `command` laufen die konfigurierten Teile als ein Nachweis (`parts` in der Antwort, ein roter Teil macht den Nachweis rot), ein `command` bei konfigurierten Tests ist abgelehnt, nach `max_test_attempts` fehlgeschlagenen Testläufen sperrt das Werkzeug, und `test_timeout_seconds` beendet einen zu langen Befehl (`timed_out`); der Befehl läuft in einer bereinigten Umgebung (Positivliste, Geheimnisse als `<REDACTED>`), neue Dateien ohne `.gitignore`-Eintrag meldet `new_files`; ein roter Test ist kein Fehler, eine Überschreitung des Zeitbudgets ein Befund |
| `except` | `rule`, `location`, `reason` | Menschliche Ausnahme, nur mit `--role human`: zu genau einem blockierenden Befund; steht im Protokoll und hebt den Befund für den ganzen Durchlauf auf. Ein Ort ohne blockierenden Befund wird abgelehnt (außer bei `MW-RECORD-*` und `MW-TESTER-*`); der Aufruf führt dafür die konfigurierten Prüfungen aus |
| `mutate` | `command` (Programm und Argumente) oder `framework` (`true`, ohne `command`; zusammen abgelehnt) | Wendet `mutation.json` in einer Kopie des Projektbaums an und lässt den Befehl dort laufen; ein überlebender Mutant ist ein Befund über die Tests, kein Fehler. Mit `framework` mutiert das Werkzeug aus `mutation_frameworks` den geänderten Code selbst; die Antwort zählt je Kriterium gefangene und überlebende Mutanten (Zeitüberschreitungen zählen als gefangen und stehen je Kriterium dabei; `mutants[].timeout` kennzeichnet sie) und zählt die nicht zugeordneten; das Protokoll nennt sie mit Pfad und Zeile. `cut` zählt die wegen `max_mutants` fehlenden Mutanten. CLI: `mergewarden mutate --framework` |
| `deps` | `action` (`add`, `remove` oder `update`), `ecosystem`, `package`, `version` (optional), `reason` (Pflicht) | Nur Entwickler und Mensch, nur in der Umsetzung: ändert eine Abhängigkeit so, wie ein Schritt `(dependency)` des freigegebenen Plans sie nennt. `package` darf die Version tragen (`vite@7.1.0`), dann bleibt `version` leer; ohne Version gilt die des Plans. Unter einer Agentenrolle führt der Broker den Paketmanager aus (Operation `deps.change`), ohne Broker lehnt das Werkzeug ab; der Server einer Person führt ihn selbst aus, mit der Konfiguration des Basis-Branches. Der strukturierte Inhalt (`kind` `dependency`) trägt `line`, `lockfile_before`, `lockfile_after`, `exit_code` und `hosts_checked`; der Text nennt dazu die Ausgabe des Paketmanagers, das Protokoll nicht. CLI: `mergewarden deps` (ADR 261212-160628, [Handbuch](guide.de.md#abhängigkeiten-ändern)) |
| `skeleton_done` | `command` (Programm und Argumente) | Nur Entwickler und Mensch, nur mit eingeschaltetem Tester in der Stufe `skeleton` (oder in `interface-review`, um geänderte Stubs neu zu übergeben; die Stufe bleibt oder wechselt nach `tests`, ohne eine Wiederholung zu zählen): prüft `interfaces.json` (jedes Kriterium mit dem Nachweis `test` braucht einen Eintrag, jedes genannte Kriterium muss es geben), verlangt `criteria.json`, führt den Befehl ohne Shell aus (der Durchlauf muss bestehen; er belegt nur den Bau der Stubs und zählt nicht als Testbeleg), schreibt Rolle und Diff-Fingerabdruck der Stubs in die angenommene Protokollzeile und schaltet die Stufe weiter: nach `interface-review`, wenn `interface_review` es verlangt, sonst nach `tests`. Eine Ablehnung steht im Protokoll |
| `interface_review` | – | Nur Reviewer und Mensch, nur mit eingeschaltetem Tester in der Stufe `interface-review`: liest `interface-review.json` (ein Urteil `testable` oder `not-testable` je Kriterium mit dem Nachweis `test`, eines `hollow` oder `has-logic` zu den Stubs), verlangt, dass sein `diff` den übergebenen Stubs und dem aktuellen Diff gleicht, und schaltet die Stufe weiter: nach `tests` bei sauberem Urteil, sonst zurück nach `skeleton`; das dritte gescheiterte Review eskaliert. Eine Ablehnung steht mit Rolle im Protokoll |
| `tests_done` | `command` (Programm und Argumente) | Nur Tester und Mensch, nur mit eingeschaltetem Tester in der Stufe `tests`: vergleicht den Arbeitsbaum mit `tester-base.json` und lehnt bei einer neuen, geänderten oder gelöschten Datei außerhalb der Testpfade mit `MW-TESTER-003` ab (ohne Testlauf; eine menschliche Ausnahme `except` für `MW-TESTER-003` mit dem Pfad als Ort nimmt die Datei heraus), ebenso ohne neue oder geänderte Testdatei, führt den Befehl ohne Shell aus, lehnt mit `MW-TESTER-003` ab, wenn der Testlauf eine vorhandene Datei (Test oder nicht) geändert oder gelöscht oder eine neue außerhalb der Testpfade angelegt hat, und mit `MW-TESTER-002`, wenn er besteht; ein roter Testlauf zählt für „rot vor grün“, die Testdateien landen mit Hash in `tester-tests.json` und die Stufe wechselt nach `build`. Eine Ablehnung steht mit Rolle im Protokoll |
| `reject_tests` | `reason` (Pflicht, höchstens 8000 Zeichen) | Nur Entwickler und Mensch, nur mit eingeschaltetem Tester in der Stufe `build`: weist die Tests des Testers zurück; die Stufe wechselt zurück nach `tests`, `test_rejections` steigt um eins, MergeWarden nimmt eine neue `tester-base.json` auf und lässt die alte `tester-tests.json` als Vergleich liegen; das nächste angenommene `tests_done` schreibt sie neu und behält die Tests früherer Runden (nach einer Rückweisung ist ein vollständig grüner Testlauf dort kein `MW-TESTER-002` mehr). Vor jeder Änderung lehnt der Aufruf ab bei einer zu großen Basis, ohne `tester-tests.json`, bei geändertem Plan und mit `MW-TESTER-001`, wenn eine übergebene Testdatei nicht mehr ihrem Fingerabdruck entspricht (keine Ausnahme). Der Grund steht als `noted`-Zeile mit Rolle im Protokoll (`timeline`), wo der Tester ihn liest; die dritte Rückweisung eskaliert mit dem Grund `tests-rejected`, lässt die Stufe stehen und zählt sich nicht selbst. Eine Ablehnung steht mit Rolle im Protokoll |
| `check` | – | Führt die konfigurierten Prüfungen auf dem Diff aus und zeigt die Ausgabe jeder fehlgeschlagenen (höchstens 200 Zeilen je Prüfung, Steuerzeichen maskiert); der strukturierte Inhalt (`kind` `check_failures`) trägt je Prüfung `name`, `location`, `reproduce`, `exit_code` und die `output` (höchstens 64 KiB, Geheimnisse als `<REDACTED>`, Umgebung wie bei `test`). Ändert nichts und schreibt nichts ins Protokoll; der Befund MW-CHECK-01 nennt nur Prüfung und Befehl |
| `report_budget` | `phase` (Pflicht), `usd` (Pflicht) | Nimmt die Selbstauskunft über den Verbrauch einer Phase auf (`planning`, `implementation`, `merge-request`; alle Rollen, nur Planung, Umsetzung und Merge Request): je Phase zählt der Höchstwert, `result` ist `taken` oder `warning` (ab 80 Prozent) mit `total` und `limit`; über `run_budget_usd` eskaliert der Lauf (`budget-exceeded`). CLI: `mergewarden report-budget` (ADR 261209-121950) |
| `reset_tests` | `reason` (Pflicht) | Nur Mensch, nur in der Umsetzung: setzt den Zähler der fehlgeschlagenen Testläufe zurück, wenn die Umgebung und nicht der Code scheiterte; der Grund steht im Protokoll, `tests.json` bleibt. Payload: `failed_attempts_reset`. CLI: `mergewarden reset-tests --reason` (ADR 261208-230026) |
| `pipeline_ingest` | `wait` (optional) | Nimmt das Ergebnis der Pipeline-Prüfung des Code-Commits in den Lauf auf (nur Entwickler und Mensch, nur Umsetzung und Merge Request): ohne blockierenden Befund `passed`, ohne Ergebnis `no_result` mit `state`, bei gescheiterter oder unbekannter Pipeline `observed` mit `count`, `environment`, `marker` und `failed` (Exit 4 der CLI; bei `max_reworks` Beobachtungen eskaliert der Lauf), ohne Code-Commit `no_code_commit` (Exit 5), mit `pipeline_findings` = `hold` `held` mit Ursachen, sonst der Rücksprung wie bei `rework`; ein geschlossener Pull Request eskaliert. `status` nennt ein offenes Ergebnis als `pipeline_result`, ein unlesbares als `pipeline_result_error`. CLI: `mergewarden pipeline-ingest` (ADR 261209-110407) Mit `wait: true` liest der Aufruf die Pipeline erneut, solange sie läuft (`pipeline_polling`), und endet mit `timed_out` (Lauf unverändert) oder `canceled`; abbrechen lässt er sich durch Abbruch der Anfrage oder `pipeline-ingest --cancel-wait`. |
| `evidence` | – | Liest den Testbeleg aus dem Protokoll: rot vor grün belegt oder nicht. Der strukturierte Inhalt trägt zusätzlich `red_first_missing` (Wahrheitswert) und `unproven_criteria` (Kriterien ohne gefangene Mutante auf dem aktuellen Diff) und `survived_criteria` (davon die, für die eine Mutante überlebte), gemessen am Schalter `test_evidence`; dazu `unreliable_states` (Zahl der Diff-Stände mit Fehlschlag und Erfolg, die kein rot vor grün belegen); der Text nennt den Mangel |
| `check_plan` | – | Prüft Kriterien, Analyse und Plan wie die Freigabe, ohne etwas freizugeben oder zu ändern; nennt den ersten Mangel (jede Rolle) |
| `brief` | – | Liest die Vorprüfung aus `ticket.md` und `analysis.json`: ausdrückliche Kriterien, Pfadmuster, Zitate und offene Rückfragen; ohne Modell und ohne Zustandsänderung |
| `review` | – | Nur für `reviewer` und `human` (#302). Holt zuerst den Basis-Branch vom Server (nicht innerhalb eines Agentenlaufs) und legt dann eine Prüfrunde für `diff.patch` an; derselbe Diff erneut nutzt das neueste Urteil wieder und kostet kein Budget. Ist der Server nicht erreichbar, steht eine Warnung vor dem Text und im Payload `stale_base` mit `branch` und `commit` (#271). `unanswered` nennt die blockierenden Befunde der vorigen Runde ohne Antwort als `regel@fundstelle` (#249) |
| `rule_catalogue` | `language` (optional, z. B. `rust`, `web`) | Zeigt den wirksamen Regelkatalog mit Schwere, Ziel und Ursprung (mechanisch oder Urteil), eine beobachtete Regel mit dem Zusatz „beobachtend“: mitgelieferte Regeln, Sicherheitsregeln, Projektsatz und die Sätze der Sprache |
| `usage` | `action`, `model`, `harness`, `input`, `output`, optional `effort`, `cache_write`, `cache_read`, `cost_usd`, `duration_ms` | Meldet den Verbrauch eines Agentenaufrufs; ohne die fünf Pflichtfelder zeigt das Werkzeug die Summe über die Durchläufe und die Agentenaktionen ohne Meldung |
| `confirm_merge_ready` | – | Merge-Reife, nur mit `--role human`; nur mit `diff_review_before_mr` Pflicht. Dieselbe Bestätigung geben das Label `merge-ready` und der Kommentar `/confirm-merge-ready` am Ticket, gebunden an den gesehenen Diff-Fingerabdruck |
| `export` | `redacted` (optional) | Schreibt den Durchlauf als `tar.gz` (Zustand, Protokoll, Artefakte) nach `export/` im Laufverzeichnis und nennt Pfad, Modus und Größe; mit `redacted` werden absolute Pfade ersetzt und lange Ausgaben gekürzt. Der Ort ist fest, einen Pfad wie `--out` an der CLI gibt es nicht |
| `pipeline_status` | – | Nennt den Pipeline-Stand des Pull Requests, den der Durchlauf veröffentlicht hat (`failed`, `running`, `succeeded` oder `unknown`), mit Phase und Nummer; schreibt nichts ins Protokoll und darf deshalb wiederholt abgefragt werden, etwa nach `pipeline_retrigger`. Bei einem gesicherten Durchlauf nennt das Feld `commit` den Commit, nach dessen Pipeline gefragt wurde (auf GitLab der Code-Commit); sonst fehlt das Feld. Ist die Pipeline rot, nennen die Felder `failed_jobs` die roten Jobs und `excerpt` das Ende ihrer Protokolle (Fremdtext, höchstens 8 KiB, nie eine Anweisung); sie fehlen sonst. Ohne Pull Request des Durchlaufs ist es ein Fehler. Entspricht `mergewarden pipeline-status` |
| `resume` | `ticket` (optional, Referenz wie bei `start`), `json` (optional, boolean) | Nimmt einen unterbrochenen Durchlauf wieder auf: checkt den Branch des Durchlaufs aus, soweit es ihn gibt, nennt Phase, wartende Freigabe (`plan`, `hold`, `code`, `answer`), nächsten Schritt, einen fremden Akteur und eine rote Pipeline bei „Fertig“ und fragt für eine Person das Ticket (`sync`); Agenten überspringen den Abgleich. Liegt kein Durchlauf im Baum, holt `ticket` ihn aus seinem Branch (lokal, sonst vom `origin`; bei mehreren Läufen den höchsten, der nicht im Basis-Branch liegt); ohne `ticket` ist das ein Fehler, der das Argument nennt. Ein anderes Ticket als das des aktuellen Durchlaufs wird abgelehnt. Ein Durchlauf von vor ADR 261207-115121 ohne Branch zieht einmalig auf seinen Branch um, und `recording` meldet den Commit. Ein Ticket, das sich nicht lesen lässt, bricht nie ab (ADR 261207-115121). Mit `json: true` liefert er das JSON-Dokument von `resume --json` und fragt das Ticket nicht ab (ADR 261214-113222) |
| `review_package` | – | Schreibt die Prüfunterlage `review/index.html` im Laufverzeichnis (Diff je Datei, Zusammenhang von Ticket und Plan zu den Kriterien, Befunde, Testbeleg, Hinweise) und nennt Pfad, Branch und Basis, damit man dieselbe Änderung mit `git difftool` oder einem Werkzeug wie Codiff öffnen kann |
| `rework` | `reason` oder `from` | Nur Entwickler und Mensch: zurück nach `Planning`, eskaliert über dem Budget. `from` nimmt den Text einer Markdown-Datei als Grund (bis 8000 Zeichen, `reason` bis 500; genau eines von beiden); der Server liest nur reguläre Dateien unterhalb von Projekt oder Laufverzeichnis, prüft sie auf Geheimnisse und nennt bei jeder Ablehnung denselben Satz (dieselbe Funktion wie die CLI für eine Agentenrolle) |
| `finish` | – | Abschluss nach akzeptiertem Merge-Request, nur mit `--role human`; verlangt `diff.patch`, verweigert Dateien außerhalb des Ticket-Umfangs und blockierende Befunde im Diff; prüft die Nachweispflicht nach dem letzten Testlauf (Schalter `test_evidence`, ADR 261201-004505): mit `block` lehnt er ab, mit `warn` hängt der Text des Ergebnisses je Mangel eine Zeile „Hinweis: …“ an. Der strukturierte Inhalt von `finish` trägt die Hinweise nicht. Erst `finish`, dann mergen: Nach dem Merge committet `finish` den Endstand nur lokal (`recording.push` `skipped_after_merge`). Auf jedem Host vergleicht `finish` die Laufakte mit dem Kopf des Merge Requests (sonst des Branches) und lehnt bei einem Befund `MW-RECORD-001` bis `-003` ab; ist der Host nicht lesbar, lehnt es ebenfalls ab, und `except` hilft dann nicht (ADR 261209-061215) |
| `merge` | – | Stößt den Merge des Merge Requests eines abgenommenen Laufs (Phase `done`) am Host an, nur mit `--role human`; verlangt eine grüne Pipeline des Kopfes, einen Diff, den Tests und Review noch abdecken, und das Token `MERGEWARDEN_MERGE_TOKEN`. Der Kopf geht als `sha` mit, ein geänderter Kopf lehnt der Host ab. `structuredContent.warnings` nennt, ohne den Merge aufzuhalten, fehlende Commits des Basis-Branches (`behind`), dessen rote Pipeline (`base_red`) oder einen Host, der es nicht sagt (`base_unread`). Eine Wiederholung nach dem Merge ändert nichts (ADR 261213-205213) `finish` hält den Code-Commit fest; steht ein anderer am Kopf, lehnt `merge` ab (#228). |
| `abort` | `reason` | Bricht den Durchlauf ab, nur mit `--role human`. Ein Merge Request bleibt am Host offen; die Antwort nennt ihn, und `pull_request` steht im Payload |
| `reopen` | `reason` oder `from` (optional; aus „Fertig“ Pflicht) | Nur mit `--role human`: öffnet einen eskalierten Durchlauf oder einen fertigen, dessen Merge Request nicht gemergt ist, und setzt ihn nach `Planning`. `from` nimmt den Grund aus einer Markdown-Datei wie bei `rework`. Aus „Fertig“ fragt der Server den Host; gemergt, nicht erreichbar oder ohne Token bleibt der Durchlauf fertig. Das Wiederöffnen aus „Fertig“ zählt als Nacharbeit (höchstens bis zum Budget). Mit Merge Request liest der Server Threads und Kommentare für die Planung (`host-feedback.json`), nur von Verfassern mit Schreibrecht am Projekt; Verfasser, deren Rechte nicht prüfbar waren, nennt die Ausgabe. Sind Threads oder Kommentare nicht lesbar, bleibt ein fertiger Durchlauf fertig, ein eskalierter öffnet mit Warnung |
| `answer` | `answer` | Beantwortet einen eskalierten Durchlauf, nur mit `--role human`; die Antwort steht im Durchlauf, weiter in der Planung |

Die Namen entsprechen den CLI-Unterkommandos (`approve-plan` wird zu
`approve_plan`). Ein unbekanntes Werkzeug beantwortet das SDK als
Protokollfehler.

## Ergebnisse

Jedes erfolgreiche Ergebnis trägt lesbaren Text und einen strukturierten
Zustand. Der Text ist derselbe Satz, den die CLI ausgibt.

```json
{
  "content": [{ "type": "text", "text": "Ticket local:42 | Phase Planung | Nacharbeiten 0/3" }],
  "structuredContent": {
    "ticket": "local:42",
    "origin": "local",
    "phase": "planning",
    "reworks": 0,
    "max_reworks": 3
  }
}
```

Nach einem Übergang ergänzt `event` das Geschehen, etwa
`{"kind":"phase_changed","from":"planning","to":"implementation"}`. Die
`phase`-Werte bleiben Englisch, weil sie Maschinenschnittstelle sind; der Text
ist lokalisiert.

### Sicherung des Durchlaufs

Bei einem gesicherten Durchlauf (ADR 261207-115121) trägt jedes Ergebnis das
Feld `recording`, und der Text bekommt eine Zeile, wenn es etwas zu sagen gibt. Ein Durchlauf ohne Sicherung
(Laufwurzel außerhalb des Git-Baums) behält die Form seiner Ergebnisse ohne das Feld.

```json
{ "recording": { "state": "committed", "commit": "3f2a…", "branch": "mergewarden/local-7", "push": "pushed", "reason": null } }
```

| `state` | Bedeutung |
| --- | --- |
| `unchanged` | Der Befehl hat den Zustand nicht geändert; kein Commit |
| `not_on_branch` | Der Branch (`branch`) ist nicht ausgecheckt; nichts committet, `resume` stellt ihn wieder her |
| `committed` | Die Laufakte ist committet (`commit`); `push` sagt, was danach geschah |
| `failed` | Der Commit ist gescheitert (`reason`); der Befehl selbst gelang |
| `no_identity` | Git kennt keinen Namen oder keine E-Mail-Adresse; `missing` nennt die Schlüssel (`user.name`, `user.email`), nichts ist committet |

| `push` | Bedeutung |
| --- | --- |
| `pushed` | Nach `origin` gepusht, von einer Person direkt, von einem Agenten über den Broker |
| `no_origin` | Kein `origin`; der Commit bleibt lokal |
| `origin_not_network` | `origin` ist keine https- oder ssh-Adresse (ein Pfad, `file://`, `ext::`); MergeWarden pusht nicht dorthin, der Commit bleibt lokal, eine Warnung |
| `no_broker` | Ein Agent ohne Broker; der nächste Push nimmt den Commit mit |
| `held` | Mit Merge Request wartet der Protokoll-Commit auf eine erfolgreiche Pipeline der Einreichung (`reason`); ein Hinweis, keine Warnung |
| `skipped_after_merge` | `finish` nach dem Merge: nur lokal committet, damit kein gelöschter Branch neu entsteht |
| `failed` | Der Push ist gescheitert (`reason`); der Befehl selbst gelang |
| `record_diverged` | Das Protokoll im Protokoll-Commit setzt das nicht fort, das der Vergleich von `finish` oder `open_mr` am Host las (`findings` mit `rule` und `location`, `MW-RECORD-001`); nichts wurde gepusht, eine Person prüft den Commit |

## Rolle und Fehler

Abgelehnte Befehle setzen `isError: true` und nennen den Grund im selben Satz
wie die CLI, zum Beispiel `Aktion „Plan freigeben“ ist in Phase „Planung“ nicht möglich`. Der Zustand
bleibt unverändert. `status` ohne gespeicherten Durchlauf ist ein Erfolg mit
eine Erfolgsantwort mit der Wurzel der Laufverzeichnisse.

## Sprache und Messung

Die Sprache folgt `--lang`, dann `MERGEWARDEN_LANG`, dann der Locale und fällt
sonst auf Englisch zurück; Details unter [Sprache](language.de.md). Mit `--timings`
schreibt der Server nach jedem Aufruf eine Zeile wie
`Zeit: Werkzeug status in 0,412 ms` auf stderr. Die Zahlen dienen der Entwicklung
und erscheinen nicht in der Antwort an den Agenten.

## Grenzen

- Ein Serverprozess führt genau einen Durchlauf. Ein gesicherter Durchlauf liegt
  auf seinem Branch; für mehrere Tickets braucht jedes einen eigenen Worktree und
  einen eigenen Server.
- Welche Durchläufe schon im Basis-Branch liegen, stellt der Server beim Start
  fest. Wird während einer langen Sitzung gemergt, hilft ein Neustart.
- Es gibt keinen HTTP-Transport, keinen Port und keine Authentifizierung; der
  Server ist ein lokales Werkzeug.
- Der Server bietet jede Aktion als eigenes Werkzeug an und kein allgemeines `execute` mit einer Liste von
  Befehlen dahinter. Die Werkzeugliste (47 Werkzeuge, gemessen am 2026-12-25 mit einem installierten Build) umfasst rund 22 KB
  JSON, etwa 5.500 Token je Sitzung; die längsten Definitionen sind `usage`, `deps` und `pipeline_ingest` mit
  je etwa 1,5 KB. Ein Client, der Werkzeugschemas bei Bedarf lädt, nimmt die Last aus der Sitzung. Ein einziger
  Einstieg (`commands` und `describe` wie bei loopcraft) wurde erwogen und verworfen: Ein Harness kann nur einzelne
  Werkzeuge über ihren Namen erlauben oder verbieten (`approve_plan` gegen `status`), die Parameter wären nicht
  mehr je Werkzeug typisiert, und die Ersparnis ist klein.
- `deps` wartet bis zu 600 Sekunden auf den Paketmanager. Der Broker beantwortet so lange keine andere
  Anfrage, und ein Client mit kürzerer Frist bekommt keine Antwort, obwohl die Änderung weiterläuft
  (ADR 261212-160628).
- Modell und Aufwand eines Agenten wählt `mergewarden agent` (nur CLI, ADR 261126-091236); der Server startet
  keinen Agenten. Den Schlüssel `agents` liest er mit der übrigen Konfiguration und startet nicht,
  wenn er ungültig ist (ADR 261201-084415).
- Die Werkzeuge der Tester-Stufen (`skeleton_done`, `interface_review`, `tests_done`, `reject_tests`)
  gleichen den Befehlen der CLI; die Rolle kommt wie immer aus `--role`. Die bekannten Grenzen des
  Schutzes der Tests (etwa das ungeschlüsselte Siegel im Laufverzeichnis) stehen in
  ADR 261201-174335.
- Die Protokollversion handelt das SDK aus. Der Server unterstützt die vom
  installierten `rmcp` angebotenen Versionen; ein Client, der eine ältere
  verlangt, bekommt die nächstpassende genannt.
