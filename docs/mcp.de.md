# MCP-Server

> **Deutsch** · [English](mcp.md)

> Stand: Version 0.1.1, 2026-12-04

`mergewarden-mcp` stellt denselben Durchlauf wie die CLI über das
[Model Context Protocol](https://modelcontextprotocol.io/) bereit. Ein Agent
ruft Werkzeuge auf, statt Unterprozesse zu starten und Textausgaben zu deuten.
Die Anwendungsschicht ist dieselbe; es gibt keine zweite Wahrheit über
Übergänge.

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
die Rolle keine Werkzeugoption, sondern eine Startoption.

Mit einer Agentenrolle erreicht der Server den Host nur über den Broker, der den
Durchlauf bedient (`mergewarden agent`): `open_mr` und `close` scheitern ohne ihn mit
einem festen Satz, statt mit dem Token aus der Umgebung zu arbeiten
(ADR 0079).

Der frühere Schalter `--actor` ist ersetzt und wird nicht als Alias
weitergeführt: Ein Aufruf mit `--actor` bricht am Argumentparser, statt still als
`developer` zu laufen. Die Migration ersetzt `--actor agent` durch
`--role developer` (oder `analyst`/`reviewer`/`tester`), `--actor human` durch
`--role human` und `MERGEWARDEN_ACTOR` durch `MERGEWARDEN_ROLE`; eine noch
gesetzte `MERGEWARDEN_ACTOR` (auch leer) bricht den Start ab. Die Rolle steht
weiter im Protokollfeld `actor`.

## Werkzeuge

| Werkzeug | Argument | Wirkung |
| --- | --- | --- |
| `start` | `ticket` (Referenz, z. B. `42`, `local:7`, `gitlab:host/projekt#42`) | Legt einen Durchlauf an und setzt ihn nach `Planning` |
| `status` | – | Berichtet den gespeicherten Durchlauf oder einen Hinweis |
| `timeline` | – | Gibt das Protokoll des Durchlaufs als Zeitleiste aus, ältester Eintrag zuerst |
| `metrics` | – | Kennzahlen über alle Durchläufe des Projekts: Nacharbeiten, Dauer, Median, Zeit je Phase |
| `audit` | – | Entscheidungen aller Durchläufe als Audit: was entschieden wurde und wie es ausging |
| `classes` | – | Regeln, die in mehreren Durchläufen wiederkamen, mit ihrer Durchsetzung, und die längste Kette je Aufgabe |
| `drift` | – | Vergleicht jede Planfreigabe mit dem heutigen Stand: bewegter Commit und geänderter Regel-Digest |
| `init` | `harness` (optional: Liste aus `claude-code`, `opencode`; ohne Angabe alle) | Nur eine Person (`--role human`): legt `.mergewarden/config.json`, die Vorlage der Freigaberegeln, den Schutz der Agenten-Harnesses (`.claude/settings.json`, `opencode.json`; der Parameter `harness` nennt die zu schreibenden, ohne Angabe alle) und die Labels am Host an; überschreibt nie eine vorhandene Datei |
| `doctor` | – | Nur eine Person (`--role human`): prüft lesend Konfiguration, Regeln, CI-Prüfungen, die unter `tests` fehlen, Host, Rechte des Zugangs, Branch-Schutz, Freigabe-Einstellung und Labels und nennt je Mangel die Abhilfe; ein Mangel ist Inhalt der Antwort (`structuredContent.healthy`, `defects`), kein Fehler des Werkzeugs |
| `approval_evaluate` | `kind` (optional: `diff` wie die Pipeline, Standard, oder `plan` als reine Vorschau), `judgement` (optional: Urteilsdatei des Prüfers nur für die Vorschau; eine Agentenrolle nennt eine Datei in Projekt oder Laufverzeichnis) | Nur lesend, für jede Rolle: zeigt, ob die Änderung eine Freigabe verlangt (nötig, nicht nötig, Urteil fehlt), die Gründe mit ihrer Quelle (Label, Konfigurationsänderung, kritischer Pfad, Pfadregel mit Kennung und höchstens zehn Pfaden, verbale Regel) und die Konflikte der Regeln als `MW-APPROVAL-001` bis `003` (nicht blockierend). Regeln, `critical_paths` und Label-Einstellung kommen vom Basis-Branch, nie aus dem Arbeitsbaum, die Dateien aus dem Diff dagegen. Das Label am Merge Request prüft nur die Pipeline. Eine ungültige Regeldatei ist ein Fehler; bei `code_approval: off` wird nichts gelesen. CLI: `mergewarden approval-evaluate`. Das Urteil zu verbalen Regeln schreibt der Review-Job des Projekts, nie MergeWarden; Format und Pflichten stehen im [Handbuch](guide.de.md#urteil-des-prüfers) (ADR 0089) |
| `open_mr` | – | Nur Entwickler und Mensch: legt Branch und Commit an, pusht und öffnet oder aktualisiert den Merge-Request. Mit `diff_review_before_mr` veröffentlicht es nichts, solange eine Person den Diff nicht bestätigt hat, und nennt, was fehlt; ohne die Einstellung prüft es Planfreigabe, Review und Abnahme selbst (ADR 0087) |
| `close` | – | Nur Entwickler und Mensch: löscht den Branch eines fertigen Durchlaufs, lokal und beim Host; das Laufverzeichnis bleibt |
| `discuss` | – | Legt für jeden blockierenden Befund einen Diskussions-Thread am Pull Request an; ein Befund mit Thread bleibt unberührt; Rolle `reviewer` oder `human` |
| `pipeline_retrigger` | `pr` (optional; ohne sie der Pull Request des Durchlaufs) | Nur eine Person (`--role human`): startet den Job `approval` der Pipeline neu, wenn für den Stand ein gültiges Approve einer zweiten Person vorliegt, und nur diesen Job; ohne Approve tut es nichts und sagt es. Es wartet nicht; das Warten bietet `mergewarden pipeline retrigger --wait` an der CLI. Ein Agent bittet den Broker (`pipeline.retry`) |
| `sync` | – | Nur eine Person (`--role human`): fragt das Ticket nach der Planfreigabe; ein berechtigtes Label oder `/approve-plan` als erste Zeile eines Kommentars nach der Anfrage übernimmt der Durchlauf wie `approve_plan` (Quelle `ticket-label` oder `ticket-command` im Protokoll). Fehlt die Anfrage zum Plan, stellt `sync` sie ein, höchstens einmal je Plan-Fingerabdruck. Mit `diff_review_before_mr` fragt `sync` danach ebenso nach der Merge-Reife: Ein geprüfter Diff bekommt seine Anfrage, und das Label `merge-ready` oder `/confirm-merge-ready` übernimmt der Durchlauf wie `confirm_merge_ready`, gebunden an den Diff, den die Person sah. Setzt kein Label und schreibt keinen Befehl; bei einem lokalen Ticket gibt es nichts zu fragen. Ein Agent hat dafür keine Operation, der Broker fragt im Faden |
| `approve_plan` | – | Plan-Freigabe, nur mit `--role human`; verlangt gültige und prüfbare `criteria.json`, bei vorhandenem `ticket.md` auch `analyse.json` und Kriterien mit passender Herkunft, und einen Plan ohne offene Rückfrage, der die Planprüfung besteht; bindet dessen Fingerabdruck. In der Umsetzung erneuert derselbe Aufruf die Freigabe, wenn sich die Regeldateien des Basis-Branches seit der Freigabe geändert haben und der Plan derselbe ist; die Phase bleibt. Jede Erneuerung prüft den Plan neu, in jedem Projekt, mit Tester an oder aus, und bindet den Plan, den sie geprüft hat. Im Stand `merge-request` gibt es nichts zu erneuern (ADR 0088) |
| `revoke_plan` | – | Nimmt die Planfreigabe zurück und führt zurück nach `Planning`, nur mit `--role human` |
| `run_tests` | `command` (Programm und Argumente; leer lässt die konfigurierten Testbefehle `tests` für die geänderten Dateien laufen) | Führt den Befehl ohne Shell aus, misst die Dauer und legt `tests.json` ab; ohne `command` laufen die konfigurierten Teile als ein Nachweis (`parts` in der Antwort, ein roter Teil macht den Nachweis rot), ein `command` bei konfigurierten Tests ist abgelehnt, nach `max_test_attempts` fehlgeschlagenen Testläufen sperrt das Werkzeug, und `test_timeout_seconds` beendet einen zu langen Befehl (`timed_out`); der Befehl läuft in einer bereinigten Umgebung (Positivliste, Geheimnisse als `<REDACTED>`), neue Dateien ohne `.gitignore`-Eintrag meldet `new_files`; ein roter Test ist kein Fehler, eine Überschreitung des Zeitbudgets ein Befund |
| `except` | `rule`, `location`, `reason` | Menschliche Ausnahme, nur mit `--role human`: zu genau einem blockierenden Befund; steht im Protokoll und hebt den Befund beim Abschluss auf |
| `mutate` | `command` (Programm und Argumente) | Wendet `mutation.json` in einer Kopie des Projektbaums an und lässt den Befehl dort laufen; ein überlebender Mutant ist ein Befund über die Tests, kein Fehler |
| `skeleton_done` | `command` (Programm und Argumente) | Nur Entwickler und Mensch, nur mit eingeschaltetem Tester in der Stufe `skeleton` (oder in `interface-review`, um geänderte Stubs neu zu übergeben; die Stufe bleibt oder wechselt nach `tests`, ohne eine Wiederholung zu zählen): prüft `interfaces.json` (jedes Kriterium mit dem Nachweis `test` braucht einen Eintrag, jedes genannte Kriterium muss es geben), verlangt `criteria.json`, führt den Befehl ohne Shell aus (der Durchlauf muss bestehen; er belegt nur den Bau der Stubs und zählt nicht als Testbeleg), schreibt Rolle und Diff-Fingerabdruck der Stubs in die angenommene Protokollzeile und schaltet die Stufe weiter: nach `interface-review`, wenn `interface_review` es verlangt, sonst nach `tests`. Eine Ablehnung steht im Protokoll |
| `interface_review` | – | Nur Reviewer und Mensch, nur mit eingeschaltetem Tester in der Stufe `interface-review`: liest `interface-review.json` (ein Urteil `testable` oder `not-testable` je Kriterium mit dem Nachweis `test`, eines `hollow` oder `has-logic` zu den Stubs), verlangt, dass sein `diff` den übergebenen Stubs und dem aktuellen Diff gleicht, und schaltet die Stufe weiter: nach `tests` bei sauberem Urteil, sonst zurück nach `skeleton`; das dritte gescheiterte Review eskaliert. Eine Ablehnung steht mit Rolle im Protokoll |
| `tests_done` | `command` (Programm und Argumente) | Nur Tester und Mensch, nur mit eingeschaltetem Tester in der Stufe `tests`: vergleicht den Arbeitsbaum mit `tester-base.json` und lehnt bei einer neuen, geänderten oder gelöschten Datei außerhalb der Testpfade mit `MW-TESTER-003` ab (ohne Testlauf; eine menschliche Ausnahme `except` für `MW-TESTER-003` mit dem Pfad als Ort nimmt die Datei heraus), ebenso ohne neue oder geänderte Testdatei, führt den Befehl ohne Shell aus, lehnt mit `MW-TESTER-003` ab, wenn der Testlauf eine vorhandene Datei (Test oder nicht) geändert oder gelöscht oder eine neue außerhalb der Testpfade angelegt hat, und mit `MW-TESTER-002`, wenn er besteht; ein roter Testlauf zählt für „rot vor grün“, die Testdateien landen mit Hash in `tester-tests.json` und die Stufe wechselt nach `build`. Eine Ablehnung steht mit Rolle im Protokoll |
| `reject_tests` | `reason` (Pflicht, höchstens 8000 Zeichen) | Nur Entwickler und Mensch, nur mit eingeschaltetem Tester in der Stufe `build`: weist die Tests des Testers zurück; die Stufe wechselt zurück nach `tests`, `test_rejections` steigt um eins, MergeWarden nimmt eine neue `tester-base.json` auf und lässt die alte `tester-tests.json` als Vergleich liegen; das nächste angenommene `tests_done` schreibt sie neu und behält die Tests früherer Runden (nach einer Rückweisung ist ein vollständig grüner Testlauf dort kein `MW-TESTER-002` mehr). Vor jeder Änderung lehnt der Aufruf ab bei einer zu großen Basis, ohne `tester-tests.json`, bei geändertem Plan und mit `MW-TESTER-001`, wenn eine übergebene Testdatei nicht mehr ihrem Fingerabdruck entspricht (keine Ausnahme). Der Grund steht als `noted`-Zeile mit Rolle im Protokoll (`timeline`), wo der Tester ihn liest; die dritte Rückweisung eskaliert mit dem Grund `tests-rejected`, lässt die Stufe stehen und zählt sich nicht selbst. Eine Ablehnung steht mit Rolle im Protokoll |
| `evidence` | – | Liest den Testbeleg aus dem Protokoll: rot vor grün belegt oder nicht. Der strukturierte Inhalt trägt zusätzlich `red_first_missing` (Wahrheitswert) und `unproven_criteria` (Kriterien ohne gefangene Mutante auf dem aktuellen Diff), gemessen am Schalter `test_evidence`; der Text nennt den Mangel |
| `check_plan` | – | Prüft Kriterien, Analyse und Plan wie die Freigabe, ohne etwas freizugeben oder zu ändern; nennt den ersten Mangel (jede Rolle) |
| `brief` | – | Liest die Vorprüfung aus `ticket.md` und `analyse.json`: ausdrückliche Kriterien, Pfadmuster, Zitate und offene Rückfragen; ohne Modell und ohne Zustandsänderung |
| `review` | – | Legt eine Prüfrunde für `diff.patch` an; derselbe Diff erneut nutzt das neueste Urteil wieder und kostet kein Budget |
| `rule_catalogue` | `language` (optional, z. B. `rust`, `web`) | Zeigt den wirksamen Regelkatalog mit Schwere, Ziel und Ursprung (mechanisch oder Urteil): mitgelieferte Regeln, Sicherheitsregeln, Projektsatz und die Sätze der Sprache |
| `usage` | `action`, `model`, `harness`, `input`, `output`, optional `effort`, `cache_write`, `cache_read`, `cost_usd`, `duration_ms` | Meldet den Verbrauch eines Agentenaufrufs; ohne die fünf Pflichtfelder zeigt das Werkzeug die Summe über die Durchläufe und die Agentenaktionen ohne Meldung |
| `confirm_merge_ready` | – | Merge-Reife, nur mit `--role human`; nur mit `diff_review_before_mr` Pflicht. Dieselbe Bestätigung geben das Label `merge-ready` und der Kommentar `/confirm-merge-ready` am Ticket, gebunden an den gesehenen Diff-Fingerabdruck |
| `export` | `redacted` (optional) | Schreibt den Durchlauf als `tar.gz` (Zustand, Protokoll, Artefakte) nach `export/` im Laufverzeichnis und nennt Pfad, Modus und Größe; mit `redacted` werden absolute Pfade ersetzt und lange Ausgaben gekürzt. Der Ort ist fest, einen Pfad wie `--out` an der CLI gibt es nicht |
| `pipeline_status` | – | Nennt den Pipeline-Stand des Pull Requests, den der Durchlauf veröffentlicht hat (`failed`, `running`, `succeeded` oder `unknown`), mit Phase und Nummer; schreibt nichts ins Protokoll und darf deshalb wiederholt abgefragt werden, etwa nach `pipeline_retrigger`. Ohne Pull Request des Durchlaufs ist es ein Fehler. Entspricht `mergewarden pipeline-status` |
| `resume` | – | Nimmt einen unterbrochenen Durchlauf wieder auf: checkt den Branch des Durchlaufs aus, soweit es ihn gibt, nennt Phase, wartende Freigabe (`plan`, `hold`, `code`, `answer`), nächsten Schritt, einen fremden Akteur und eine rote Pipeline bei „Fertig“ und fragt für eine Person das Ticket (`sync`); Agenten überspringen den Abgleich. Ein Ticket, das sich nicht lesen lässt, bricht nie ab (ADR 0097) |
| `review_package` | – | Schreibt die Prüfunterlage `review/index.html` im Laufverzeichnis (Diff je Datei, Zusammenhang von Ticket und Plan zu den Kriterien, Befunde, Testbeleg, Hinweise) und nennt Pfad, Branch und Basis, damit man dieselbe Änderung mit `git difftool` oder einem Werkzeug wie Codiff öffnen kann |
| `rework` | `reason` oder `from` | Nur Entwickler und Mensch: zurück nach `Planning`, eskaliert über dem Budget. `from` nimmt den Text einer Markdown-Datei als Grund (bis 8000 Zeichen, `reason` bis 500; genau eines von beiden); der Server liest nur reguläre Dateien unterhalb von Projekt oder Laufverzeichnis, prüft sie auf Geheimnisse und nennt bei jeder Ablehnung denselben Satz (dieselbe Funktion wie die CLI für eine Agentenrolle) |
| `finish` | – | Abschluss nach akzeptiertem Merge-Request, nur mit `--role human`; verlangt `diff.patch`, verweigert Dateien außerhalb des Ticket-Umfangs und blockierende Befunde im Diff; prüft die Nachweispflicht nach dem letzten Testlauf (Schalter `test_evidence`, ADR 0099): mit `block` lehnt er ab, mit `warn` hängt der Text des Ergebnisses je Mangel eine Zeile „Hinweis: …“ an. Der strukturierte Inhalt von `finish` trägt die Hinweise nicht |
| `abort` | `reason` | Bricht den Durchlauf ab, nur mit `--role human` |
| `reopen` | – | Öffnet einen eskalierten Durchlauf, nur mit `--role human` |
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

- Ein Serverprozess führt genau einen Durchlauf pro Laufverzeichnis. Für mehrere
  Tickets startet der Client mehrere Server mit unterschiedlichen
  `--state-file`-Pfaden.
- Es gibt keinen HTTP-Transport, keinen Port und keine Authentifizierung; der
  Server ist ein lokales Werkzeug.
- Modell und Aufwand eines Agenten wählt `mergewarden agent` (nur CLI, ADR 0090); der Server startet
  keinen Agenten. Den Schlüssel `agents` liest er mit der übrigen Konfiguration und startet nicht,
  wenn er ungültig ist (ADR 0100).
- Die Werkzeuge der Tester-Stufen (`skeleton_done`, `interface_review`, `tests_done`, `reject_tests`)
  gleichen den Befehlen der CLI; die Rolle kommt wie immer aus `--role`. Die bekannten Grenzen des
  Schutzes der Tests (etwa das ungeschlüsselte Siegel im Laufverzeichnis) stehen in
  ADR 0104.
- Die Protokollversion handelt das SDK aus. Der Server unterstützt die vom
  installierten `rmcp` angebotenen Versionen; ein Client, der eine ältere
  verlangt, bekommt die nächstpassende genannt.
