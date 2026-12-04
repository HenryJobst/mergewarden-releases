# Nutzerhandbuch

> **Deutsch** · [English](guide.md)

> Stand: Version 0.1.1, 2026-12-04

MergeWarden führt einen Durchlauf: ein Ticket, ein Plan, Freigaben, Tests,
Review und ein Protokoll. Der Agent arbeitet, MergeWarden prüft und hält fest,
was passiert ist. Diese Seite beschreibt den Umgang; die technische Doku steht
in arc42, die Sprachwahl in [Sprache](language.de.md), die
MCP-Werkzeuge in [MCP-Server](mcp.de.md).

## Einrichtung

```bash
cargo install --path crates/mergewarden
mergewarden --lang en status
```

Ein Durchlauf liegt unter `.mergewarden/runs/<ticket>/`. `--state-file` bzw.
`MERGEWARDEN_STATE_FILE` legt die Wurzel anders; Weitere Variablen braucht es nicht, solange die Vorgaben passen. `--lang de` und `--lang en` schalten die
Texte, `--role human` ist für Freigaben Pflicht.

Ein Projekt stellt seine Konfiguration in `.mergewarden/config.json` ein:

```json
{
  "$schema": "../../docs/schema/config.schema.json",
  "base_branch": "main",
  "max_reworks": 3,
  "test_timeout_seconds": 900,
  "max_test_attempts": 5,
  "tests": [
    {"name": "backend", "paths": ["**"], "command": ["cargo", "test"], "always": true},
    {"name": "frontend", "paths": ["frontend/**"], "command": ["npm", "test"], "directory": "frontend"}
  ],
  "checks": [
    {
      "name": "format",
      "paths": ["crates/**", "src/**"],
      "command": ["cargo", "fmt", "--check", "--", "{files}"],
      "directory": "."
    }
  ]
}
```

`base_branch` ist der Branch, gegen den die Änderung verglichen wird (Vorgabe
`main`), `max_reworks` das Nacharbeitsbudget (Vorgabe 3),
`approval_max_age_hours` die Frist der Planfreigabe in Stunden (Vorgabe 24, `0`
heißt unbefristet), `draft_pull_requests` ob ein Merge Request bzw. Pull Request als Entwurf
entsteht (Vorgabe `false`; GitHub kennt Entwürfe in privaten Repositories nur mit einem
kostenpflichtigen Plan, ein Projekt dort lässt es aus). Gelesen wird die Datei aus dem Branch, den `--base-branch`
bzw. `MERGEWARDEN_BASE_BRANCH` nennt (Vorgabe `main`); `--project` bzw.
`MERGEWARDEN_PROJECT` nennt das Projektverzeichnis (Vorgabe `.`). Die Datei wird beim
Lesen gegen das Schema geprüft; ein unbekannter
Schlüssel oder ein falscher Typ ist ein Fehler mit Ort, kein stiller Vorgabewert.
Fehlt die Datei im Branch, gelten die Vorgaben. Steht sie dort, lässt sich aber
nicht lesen (fehlendes oder beschädigtes Objekt, ein git, das mitten im Lesen
abbricht, ein Repository, das git ablehnt), ist das ein Fehler, keine Vorgabe
(ADR 0092).

`checks` beschreibt eigene Prüfungen: `name` (a–z, 0–9, `-`, `_`), `paths` mit
Pfadmustern (`*` je Verzeichnis, `**` über Verzeichnisse), `command` als Liste
aus Programm und Argumenten (`{files}` steht als eigenes Wort für die geänderten
Dateien) und `directory` relativ zur Projektwurzel. Geprüft wird ohne Shell; eine
Prüfung läuft nur, wenn ein Muster auf eine geänderte Datei passt, und ein
Fehlschlag wird ein Befund `MW-CHECK-01` mit dem Befehl, der ihn wiederholt.

`tests` nennt die Testbefehle der Teilprojekte: `name`, `paths`, `command` (Programm und
Argumente, ohne Shell), `directory` relativ zur Projektwurzel und `always` (läuft bei jeder
Änderung). `mergewarden test` ohne Befehl wählt die Teile, deren Muster auf eine geänderte Datei
passt, und führt sie nacheinander aus; alle Teile zusammen sind ein Testnachweis, ein roter Teil
macht ihn rot. Eine geänderte Datei, für die kein Eintrag zuständig ist, bricht den Aufruf ab:
ein Teilprojekt ohne Tests trägt einen Eintrag mit `["true"]` ein. Die Befehle liest MergeWarden aus
dem Basis-Branch, eine Änderung der Datei im Branch ändert sie für diesen Durchlauf nicht; ein Befehl
im Aufruf (`test -- …`) wird abgelehnt, sobald `tests` konfiguriert ist.
`test_timeout_seconds` (60 bis 7200, Vorgabe 900) beendet einen Befehl samt Prozessgruppe, der zu
lange läuft; das Ergebnis gilt als nicht bestanden und verbraucht einen Versuch.
`max_test_attempts` (Vorgabe 5) sperrt `test` nach so vielen fehlgeschlagenen Testläufen, bis
`rework` den Durchlauf zurück in die Planung führt
(ADR 0014, Nachtrag 2026-12-01).

### Projekt einrichten und prüfen

```bash
mergewarden --role human init
git add .mergewarden .claude/settings.json opencode.json && git commit -m "mergewarden: Projekt einrichten"
mergewarden --role human doctor
```

`init` legt `.mergewarden/config.json` (mit `$schema` und den Vorgaben), die Vorlage der Freigaberegeln
`.mergewarden/approval-rules.md` und die drei Labels am Host an (`plan-approved`, `merge-ready`,
`approval-required`, oder die Namen, die die Konfiguration nennt). Dazu schreibt `init` den Schutz für jeden bekannten Agenten-Harness: `.claude/settings.json` für Claude Code und
`opencode.json` für OpenCode, beide mit Verboten für `WebFetch`/`webfetch`, `WebSearch`/`websearch` und das Lesen von
`.env`, `.env.*` sowie von Dateien mit `token` oder `credential` im Namen. `mergewarden init --harness opencode`
(mehrere Namen mit Komma, `claude-code` und `opencode`) schreibt nur die genannten; ein unbekannter oder leerer Name bricht ab,
bevor eine Datei entsteht (dann fügt `git add` nur die Dateien hinzu, die `init` nennt); die Vorlage der Regeln hat dafür die Pfadregel `APPROVAL-06` für die
Dateien, die einem Agenten Werkzeuge oder Rechte geben. Passe beides an dein Projekt an: Die Verbote sind eine Grundlage, kein Siegel. `Bash` bleibt erlaubt (`cat .env`, `curl`), `.env` steht nur für das Wurzelverzeichnis da, und die Namensmuster `token` und `credential` verbergen auch Quelldateien wie `token.rs`. Bei OpenCode gilt dasselbe (`bash` bleibt offen), und `grep`, `glob` und `list` sind eigene Berechtigungen, die die `read`-Muster nicht erfassen: Das Werkzeug `grep` kann den Inhalt einer `.env` womöglich zeigen. Dort gewinnt die letzte passende Regel, `*.env` trifft auch `production.env` und Unterpfade, `*.env.*` verbietet auch `.env.example`, deshalb steht `*: allow` vor den Verboten, und eine `opencode.jsonc` neben der Datei führt OpenCode selbst zusammen, `init` liest sie nicht. Eine Datei, die es schon gibt, bleibt
unberührt (ein Verzeichnis oder ein hängender Symlink an ihrem Platz ist ein Fehler; `init` versucht jeden Schutz und nennt jeden Fehler, auch wenn ein Hindernis bei `.claude` liegt), und ein Label, das es gibt, ebenso; ein zweiter Aufruf ändert nichts. Kann der Host nicht
gefragt werden (kein `origin`, kein Zugang), entstehen die Dateien trotzdem, und die Ausgabe nennt, warum
die Labels fehlen. Die Testbefehle stehen unter `tests` in der Konfiguration (`mergewarden test` ohne
Befehl); ein Projekt ohne `tests` übergibt sie bei jedem
`mergewarden test -- <Programm> <Argumente>`. Konfiguration und Regeln liest MergeWarden aus dem
Basis-Branch; die Dateien müssen dort stehen, bevor sie gelten.

`doctor` ändert nichts und fragt, jede Antwort mit der Abhilfe, wenn etwas fehlt:

- Lädt die Konfiguration gegen das Schema?
- Laden die Freigaberegeln und das Regelverzeichnis?
- Unterscheiden sich Plan-Label und Merge-Label?
- Führt die CI Prüfungen aus (`.gitlab-ci.yml`, `.github/workflows/*.yml`), die unter `tests` fehlen? Das ist
  eine Heuristik: `doctor` liest die Dateien zeilenweise (`script:`, `run:`) und kennt nur bekannte
  Prüfwerkzeuge (`cargo fmt|clippy|test|nextest`, `npm test` und `npm run lint|format|typecheck`,
  `npx eslint|prettier|tsc`, `eslint`, `prettier`, `ruff`, `flake8`, `mypy`, `pytest`, `go vet|test`,
  `mvn test|verify`, `gradle test|check`). Ein Skript, das die Prüfung verpackt, ein `include:` und eine
  Matrix sieht er nicht; dann meldet `doctor` nichts dazu. Ein Testbefehl, der selbst ein Skript ist, deckt keine Zeile der CI ab; die Zeilen stehen dann als Mangel da.
- Ist der Host erreichbar und nimmt er den Zugang an (`GITHUB_TOKEN`, `GITLAB_TOKEN`, auch
  `MERGEWARDEN_GITHUB_TOKEN` und `MERGEWARDEN_GITLAB_TOKEN`)?
- Darf der Zugang schreiben (GitHub `push`, GitLab ab Developer)?
- Ist der Basis-Branch geschützt?
- Verfallen Freigaben bei neuen Commits?
- Gibt es die drei Labels am Host?

Eine Frage, die der Host nicht beantwortet (etwa ohne Administrationsrecht), steht als „nicht geprüft“ da und
ist kein Mangel. Bei einem Mangel endet `doctor` mit Exit-Code 1. Der Zugang erscheint nie in der Ausgabe.
Beide Befehle sind Sache einer Person (`--role human`); der MCP-Server bietet sie als `init` und `doctor`
an (ADR 0095).

## Ein Durchlauf

```bash
mergewarden start 42
mergewarden status
```

Phasen: `Planning`, `Implementation`, `MergeRequest`, `Done`, `Escalated`,
`Aborted`. `start` legt das Laufverzeichnis an; ein zweiter Start neben einem
belegten Durchlauf ist ein Fehler. Nacharbeit (`rework`) zählt gegen das Budget und
eskaliert darüber; der letzte Nacharbeitsgrund steht in `run.json`, in der Planungsphase bei
`status` und als Grund des angenommenen `rework` in `log.jsonl` und `timeline`. `reopen` gibt genau einen weiteren Zyklus. `answer` nimmt die
Antwort eines Menschen auf und setzt die Planung mit frischem Zähler fort. Ein
Abnahmekriterium, das der Diff weder belegt noch widerlegt, eskaliert mit dem
Grund `question` statt einer Nacharbeit; die Antwort nennt die fehlende
Tatsache. Was der Durchlauf
wann getan hat, steht in `log.jsonl`, der Zustand in `run.json`;
`mergewarden timeline` gibt das Protokoll als Zeitleiste aus, `mergewarden
metrics` zählt die Durchläufe des Projekts: Nacharbeiten, Dauer je Phase und Median;
`mergewarden audit` listet die Entscheidungen aller Durchläufe und wie sie ausgingen;
`mergewarden classes` zeigt die Regeln, die in mehreren Durchläufen wiederkamen, mit
ihrer Durchsetzung, und die längste Kette je Aufgabe; `mergewarden drift`
vergleicht jede Planfreigabe mit dem heutigen Stand der Basis;
`mergewarden open-mr` legt Branch und Commit an, pusht und öffnet oder
aktualisiert den Merge-Request bei GitHub (Token aus `GITHUB_TOKEN` oder
`MERGEWARDEN_GITHUB_TOKEN`); `.mergewarden/` gehört in die `.gitignore`, sonst
hält der Befehl an. `mergewarden close` löscht den Branch eines fertigen Durchlaufs,
lokal und beim Host; das Laufverzeichnis bleibt als Beleg.
`mergewarden discuss` legt für jeden blockierenden Befund einen
Diskussions-Thread am Pull Request an (Rolle `reviewer` oder `human`); `mergewarden finish` verweigert den
Abschluss, solange ein Thread offen ist oder der Zielbranch ungeschützt ist.
Ein GitLab-Projekt bucht die Laufzeit beim Abschluss als Time Spent, und ein
entferntes Ticket trägt genau einen Statuskommentar, den jeder Phasenwechsel
überschreibt (ADR 0070).
`mergewarden pipeline prepare --criteria <pfad>` liest die Abnahmekriterien aus
dem geprüften Stand, nicht aus dem Arbeitsbaum, und schreibt die mechanischen
Prüfschritte der Basis-Branch-Konfiguration nach `schritte.json`. Der CI-Job
führt sie aus und legt je Schritt `{"name", "befehl", "rc"}` in
`pruefschritte.json` ab; `pipeline evaluate` macht aus einem fehlgeschlagenen
Schritt und aus einem Schritt ohne Ergebnis einen blockierenden Befund
`MW-CHECK-01` (ADR 0061).
`mergewarden export [--redacted] [--out datei]` schreibt den Durchlauf als `tar.gz`
mit Zustand, Protokoll und Artefakten; `--redacted` ersetzt absolute Pfade und
kürzt lange Ausgaben.

## Artefakte

Der Agent schreibt, MergeWarden liest:

| Datei | Inhalt |
| --- | --- |
| `plan.md` | Schritte `- S1 (test): …` (Klassen `test`, `code`, `docs`, `reuse`; mit Tester auch `interface`), `- Goal:`, `- Question:` |
| `criteria.json` | Abnahmekriterien mit Verbindlichkeit und Belegart |
| `ticket.md` | Tickettext, `## Abnahmekriterien`, `## Umfang` |
| `analyse.json` | Pflicht bei `ticket.md`: Abdeckung und Rückfragen |
| `diff.patch` | die Änderung unter Review; das Werkzeug schreibt sie aus `git` (siehe unten) |
| `findings.json` | Befunde des Reviews |
| `mutation.json` | eine Mutante, die einen Test belegen soll |
| `tests.json` | Bericht des letzten Testlaufs |

## Vorab prüfen

`mergewarden status` nennt in der Planung, welche Dateien vorliegen (`ticket.md`, `analyse.json`,
`criteria.json`, `plan.md`) und was als Nächstes fehlt. `mergewarden check-plan` führt für jede
Rolle dieselben Prüfungen aus wie `approve-plan` (Plan, Kriterien, Prüfbarkeit, Ticket, Analyse,
Planaufbau) und nennt den ersten Mangel mit derselben Meldung; bei Erfolg nennt es Kriterien,
Schritte und Schritte ohne Kriterium. Der Befehl ändert nichts, schreibt kein Protokoll und gibt
nichts frei: Die Freigabe erteilt ein Mensch mit `approve-plan`
(ADR 0083).

`diff.patch` schreibt MergeWarden selbst, bevor `test`, `review`, `finish`, `discuss` oder
`open-mr` es lesen: aus dem Arbeitsbaum gegen den Basis-Branch, neue Dateien eingeschlossen, das
Verzeichnis der Durchläufe ausgenommen. Ein Agent braucht dafür kein `git`, und eine Datei, die er selbst
schreibt, wird überschrieben. Das Werkzeug ruft dabei nie `git add` und lässt keinen Filter, kein
Attribut und keine Konfiguration des Checkouts ein Programm ausführen oder den Inhalt verbergen
(ADR 0083, Punkt 6). Ohne `.git` gilt weiter die Datei, die der Aufrufer ablegt; in einem
Repository, dessen Basis-Branch sich nicht auflösen lässt, endet der Befehl mit einem Fehler.

## Freigaben

```bash
mergewarden --role human approve-plan
mergewarden --role human confirm-merge-ready
mergewarden --role human finish
```

Ein Fehlalarm lässt sich aufheben:

```bash
mergewarden --role human except --rule MW-REVIEW-001 --location src/a.rs:12 --reason "the rule sees a test double"
```

Die Ausnahme gilt wörtlich für diese Fundstelle, steht im Protokoll und hebt nur
diesen Befund beim Abschluss auf.

Freigaben sind menschlich: `approve-plan`, `revoke-plan`,
`confirm-merge-ready`, `finish`, `reopen`, `answer` lehnen einen Agenten ab. `approve-plan`
prüft Kriterien, Ticket, Analyse und Plan und bindet den Fingerabdruck von
`plan.md`; eine Änderung danach entwertet die Freigabe.

`confirm-merge-ready` ist nur mit der Einstellung `diff_review_before_mr: true` Pflicht: Dann
wartet `open-mr`, bis eine Person den Diff bestätigt hat, per Befehl, am MCP-Server oder am Ticket
mit dem Label `merge-ready` beziehungsweise dem Kommentar `/confirm-merge-ready` (ADR 0087). Ohne
die Einstellung (Standard) prüft `open-mr` selbst, dass Planfreigabe, Regelauswertung, Review und
Abnahme zum aktuellen Diff passen, und wechselt die Phase von allein.

Die Freigabe hält außerdem fest, gegen welchen Stand des Basis-Branches sie gilt,
und sie gilt befristet: Nach 24 Stunden verweigert `finish` den Abschluss, und ein
Änderung der Regeldateien im Basis-Branch verweigert `confirm-merge-ready`
(ADR 0088). Verglichen wird der Digest der Freigaberegeln,
von `.mergewarden/config.json` sowie von `rules.json` und den Dateien unter `rules/` im
Regelverzeichnis (`--rules-dir`, Vorgabe `.mergewarden`), nicht der Commit: Ein Basis-Branch, der sich ohne Regeländerung
bewegt, entwertet nichts. Eine abgelaufene Freigabe verlangt eine neue Freigabe. Solange kein Git
verbunden ist, vergleicht der Durchlauf nichts.

Den Basis-Branch löst MergeWarden für Konfiguration, Regeln und diesen Vergleich immer gleich auf:
zuerst `origin/<Branch>`, wie ihn der Host kennt, dann den lokalen Branch, und nur über den vollen
Namen (`refs/remotes/origin/<Branch>`, `refs/heads/<Branch>`), sodass ein Tag gleichen Namens nichts
ersetzt (ADR 0093). Ein veralteter lokaler
`main` versteckt damit keine Änderung mehr. MergeWarden holt nichts vom Server: `origin/<Branch>` ist
der Stand des letzten `git fetch`. Steht der lokale Branch woanders als `origin/<Branch>`, warnt
`sync` und nennt beide Commits.

Haben sich die Regeln geändert, der Plan aber nicht, erneuert eine Person die Freigabe, ohne
neu zu planen: mit `mergewarden --role human approve-plan` (MCP: `approve_plan`) oder
am Ticket (siehe unten). Das geht nur in der Umsetzung; die Phase bleibt, und die Frist der
Freigabe beginnt neu. Jede Erneuerung prüft den Plan neu, wie die Regeln jetzt stehen, in jedem
Projekt, mit Tester an oder aus: Ein Plan, der die Planprüfung nicht mehr besteht, lässt die
Erneuerung ablehnen. Die Erneuerung bindet den Plan, den sie geprüft hat; ändert sich `plan.md` während
des Aufrufs, schreibt eine Erneuerung am Ticket nichts, und eine über CLI oder MCP lehnt ab, weil der Plan
nicht mehr der freigegebene ist. Im Stand `merge-request` gibt es nichts zu erneuern: `open-mr` vergleicht dort
keine Basis mehr.

## Freigaben am Ticket

Wer den Plan am Ticket liest, gibt ihn dort frei (ADR 0087).
Wartet ein Durchlauf auf die Planfreigabe und besteht `plan.md` die Planprüfung, stellt MergeWarden einen
Kommentar am Ticket ein. Seine erste Zeile ist eine Marke mit dem Durchlauf und dem vollen SHA-256 des
Plans; danach steht der Plan, jede Zeile als Zitat (ein `<` wird als `&lt;` und ein `&` als `&amp;` geschrieben, ein unsichtbares oder umordnendes Zeichen als U+FFFD, und jedes `[`
wird zu `\[`, weil eine Linkdefinition `[x]: url` sonst unsichtbar bliebe, auch hinter einem Listen-
oder Zitatzeichen und über mehrere Zeilen; Markdown-Links des Plans erscheinen deshalb am Ticket als
Klartext, nicht anklickbar, damit nichts am Ticket verborgen bleibt), mit den Kriterien, ihren Schritten und den Annahmen. Ist der Kommentar
größer als `max_comment_bytes` oder steht `plan_in_comment` auf `summary`, folgt statt des Plans eine
Zusammenfassung mit einem Link auf `plan.md`; die Marke und der Link stehen vorn und überstehen jede
Kürzung. Pro Plan wird nur einmal gepostet, ein geänderter Plan fragt neu, und eine alte Marke (auch
eine mit nur 16 Zeichen des Hashs) gilt nie für den neuen Plan.

Die Freigabe geben zwei Wege:

- das Label `plan-approved` (Einstellung `plan_label`), oder
- ein Kommentar, dessen erste Zeile genau `/approve-plan` lautet.

Beides zählt nur nach der Anfrage und nur von einer berechtigten Person. Bei GitLab ist das ein Mitglied
ab Developer laut `members/all`; bei GitHub `OWNER`, `MEMBER` oder `COLLABORATOR` mit Schreibrecht laut
`collaborators/<login>/permission`. Der Benutzer, mit dem MergeWarden selbst postet, zählt nie, und eine
Marke in einem fremden Kommentar ist keine Anfrage. Gelten Label und Befehl zugleich, gewinnt der
spätere. Ein Befehl zählt ab dem Zeitpunkt, zu dem der Kommentar erstellt wurde (`created_at`); eine
spätere Bearbeitung macht ihn nie jünger. Ein alter Kommentar, den jemand nach einer neuen Anfrage zum
Befehl umschreibt, gibt deshalb nichts frei, was die Person nie sah; wer freigeben will, schreibt einen
neuen Kommentar. Ändert sich der Plan nach der
Anfrage, bindet die Freigabe den Stand, den die Person sah; eine neue Anfrage folgt.

Ändern sich die Regeldateien nach der Planfreigabe, der Plan aber nicht, stellt `sync` in der Umsetzung
eine Erneuerungsanfrage ein; ihre Marke trägt zusätzlich `rules=<digest>`. Label oder Befehl von vor dieser
Anfrage erneuern nie. Nach ihr erneuert `/approve-plan` die Freigabe, oder das Label `plan-approved`, das
dafür entfernt und erneut gesetzt wird: Ein Label, das noch von der ersten Freigabe steht, zählt nicht.
Ändern sich die Regeln danach noch einmal, erneuert die Antwort nichts, und eine neue Anfrage folgt. Ein
altes `merge-ready` oder `/confirm-merge-ready` bestätigt nach einer solchen Erneuerung nicht mehr, sobald
die Erneuerungsanfrage am Ticket stand. Kam die Erneuerung per CLI oder MCP, bevor ein `sync` die Anfrage
einstellte, bestätigt ein altes `merge-ready` weiter. Ist die Basis nicht lesbar, scheitert `sync` mit einem
Fehler; der Faden des Brokers fragt im nächsten Takt erneut.

Erkannt wird die Freigabe auf zwei Arten:

```bash
mergewarden --role human sync
```

`sync` (MCP: `sync`) fragt das Ticket einmal, übernimmt eine Freigabe über denselben Eingang wie
`approve-plan` (das Protokoll trägt `source` `ticket-label` oder `ticket-command` und die Person) und
stellt eine fehlende Anfrage ein. Bei einem lokalen Ticket gibt es keinen Host; `sync` sagt das und
endet mit Erfolg. Der Broker eines Agentenlaufs (`mergewarden agent`) fragt das Ticket im Faden alle
`approval_polling.interval_seconds`; das Zeitlimit `timeout_minutes` zählt nur, solange eine Anfrage am
Ticket auf eine Entscheidung wartet, nicht während der Umsetzung. Läuft es ab, meldet der Faden das auf
stderr, und `sync` fragt von Hand weiter. Ein Agent hat dafür keine Operation und kann weder ein Label
setzen noch einen Befehl schreiben.

### Haltepunkt vor dem Merge Request

Mit `diff_review_before_mr: true` bleibt ein Durchlauf nach Review und Abnahme in `implementation`.
`open-mr` veröffentlicht nichts, nennt, was fehlt, und endet mit Exit-Code 3, wie jede Pause an einem Gate
(ADR 0080); am MCP-Server ist es ein Ergebnis mit `waiting_for`. Die Person prüft den Diff (siehe
Prüfunterlage) und bestätigt ihn mit dem Label `merge-ready` (Einstellung `merge_label`), mit einem
Kommentar `/confirm-merge-ready` als erster Zeile, an der CLI oder am MCP-Server. Die Anfrage dafür trägt
die Marke `merge-ready-request` mit dem Fingerabdruck des Diffs, die geänderten Dateien, eine
Zusammenfassung von Befunden und Abnahme und den Pfad `review/index.html` im Durchlauf; sie entsteht erst, wenn
Review und Abnahme den Diff tragen. Jede Bestätigung bindet den Fingerabdruck eines Diffs: am Ticket den,
den die Person sah, an CLI und MCP-Server den, der gerade steht. `open-mr` vergleicht den Fingerabdruck vor dem Veröffentlichen mit dem Diff, den es einliest;
ändert der Agent danach eine Datei, lehnt `open-mr` ab und veröffentlicht nichts. Das ist keine harte Garantie:
Den Commit selbst prüft MergeWarden nicht gegen den Fingerabdruck, `git commit` führt Hooks und Filter aus,
die der Agent in `.git` anlegen kann, und zwischen dem Einlesen des Diffs und `git add` samt Commit bleibt ein
schmales Zeitfenster. Als Härtung bleibt offen, mit `-c core.hooksPath=/dev/null` und ohne Filter zu committen
oder den Diff `base...HEAD` nach dem Commit gegen den bestätigten Fingerabdruck zu prüfen. Dann stellt man den
bestätigten Stand wieder her oder schickt den Durchlauf mit `rework` zurück, und der neue Diff braucht eine neue
Bestätigung. Ohne die Einstellung (Standard) prüft `open-mr` selbst und braucht keine Bestätigung; auch dann
veröffentlicht es nur den Diff, den die Prüfung trug.

Die Einstellungen stehen in `.mergewarden/config.json`, werden aus dem Basis-Branch gelesen und lassen
sich in einem Agenten-Branch nicht lockern:

```json
{
  "diff_review_before_mr": true,
  "ticket_approval": {
    "plan_label": "plan-approved",
    "merge_label": "merge-ready",
    "plan_in_comment": "full",
    "max_comment_bytes": 60000
  },
  "approval_polling": { "enabled": true, "interval_seconds": 60, "timeout_minutes": 60 }
}
```

`plan_in_comment` ist `full` (Standard) oder `summary`; `max_comment_bytes` (Standard 60000, höchstens
65000, weil GitHub längere Kommentare mit 422 ablehnt) ist die Obergrenze eines Kommentars; die Polling-Werte gelten für Code-Freigabe und Ticket gleichermaßen.

Was nicht gilt: Der Ablauf ist bisher in einem Probelauf gegen GitLab erprobt. Die GitHub-Anbindung ist
nur gegen Testserver auf dem eigenen Rechner geprüft, nicht gegen den echten Host. Zugangsdaten einer
GitHub-App scheitern an `/user` mit 403: MergeWarden kennt dann den eigenen Benutzer nicht und liest
keine Freigabe am Ticket (es schließt, statt zu raten); dafür braucht es Zugangsdaten einer Person oder
eines Maschinenkontos. Das Protokoll im
Laufverzeichnis ist für einen Agenten beschreibbar: Eine gefälschte Zeile der Rolle `human` bestünde die
Prüfung des Brokers, wie schon bei der Planfreigabe, und ebenso ein gefälschter Fingerabdruck in
`run.json`: Der Broker prüft, dass der Zustand in `merge-request` steht und einen bestätigten Fingerabdruck
trägt, rechnet den Diff aber nicht selbst nach; das tut `open-mr` mit dem Diff, den es veröffentlicht.
Zwischen dem Einlesen dieses Diffs und dem Commit bleibt ein kurzes Fenster. Der Broker liest die Einstellung aus dem `--config-branch`, den die Person
beim Start von `mergewarden agent` angibt, und gibt sie dem Agenten als `MERGEWARDEN_BROKER_HOLD` mit;
`open-mr` an der CLI und am MCP-Server eines Agenten unter dem Broker richtet sich danach, nicht nach dem
eigenen `--config-branch`. Ein Broker, der von Hand mit `mergewarden broker start` läuft, gibt nichts mit:
Dann muss der Agent denselben `--config-branch` nennen. Das Laufverzeichnis selbst wird beim Schreiben der
Prüfunterlage über seinen Pfad geöffnet; eine offene Lücke ist, dass ein Link an dieser Stelle dabei nicht ausgeschlossen ist.

## Prüfunterlage

```bash
mergewarden review-package
```

`review-package` (MCP: `review_package`) schreibt `review/index.html` in das Laufverzeichnis: eine einzelne
HTML-Seite ohne Skript, Schrift oder Verweis nach außen, mit dem Diff je Datei, dem Weg von Ticket und
Plan zu den Abnahmekriterien, den Befunden je Datei und Zeile, dem Testbeleg und den Hinweisen. Texte aus
Diff, Befunden, Ticket und Plan erscheinen maskiert, auch Zeichen, die Text umordnen. Die Seite
entsteht auch von selbst, sobald ein Durchlauf am Haltepunkt wartet. Der Befehl nennt Pfad und Basis.

Den Diff prüft man auch mit einem eigenen Werkzeug. Bis `open-mr` den Branch `mergewarden/<laufverzeichnis>`
angelegt hat, liegt der Diff als `diff.patch` im Durchlauf (`git apply --check diff.patch` prüft ihn gegen den
Basis-Stand); danach öffnet `git difftool <Basis-Branch>...mergewarden/<laufverzeichnis>` oder ein Werkzeug wie
Codiff denselben Branch. Die Kommentare des Werkzeugs gehen als Nacharbeit zurück:

```bash
mergewarden rework --from review-comments.md
```

`rework --from <Datei>` (MCP: `rework` mit `from`) nimmt den Text einer Markdown-Datei als Grund, bis
8000 Zeichen (ein Grund auf der Befehlszeile bleibt bei 500); Grund und `--from` zusammen oder keins
von beiden lehnt der Befehl ab. Für eine Agentenrolle lesen CLI und MCP-Server die Datei gleich: nur als
reguläre Datei unterhalb von Projekt oder Laufverzeichnis (Links aufgelöst, beim Öffnen nicht gefolgt,
kein Warten auf ein FIFO), mit Prüfung auf Geheimnisse und demselben Satz bei jeder Ablehnung. Eine
Person (`--role human`) liest jede Datei, die sie nennt.
Der nächste Entwickleraufruf in der Planungsphase erhält den Grund im Startprompt, auch wenn das
Projekt einen eigenen Entwicklerprompt festgelegt hat; der bisherige Plan wird daran überarbeitet.

## Code-Freigabe

Manche Änderungen braucht die Freigabe einer zweiten Person am Merge Request: ein Approve, das für
genau den aktuellen Stand gilt, nach der Anfrage von MergeWarden kommt, von einer berechtigten Person
stammt und nicht von der Autorin oder dem Autor
(ADR 0086). Die Freigabe ist vom Entwurf unabhängig.

Die zweite Person gibt am Host mit dem eigenen Konto frei; MergeWarden hat dafür keinen
Befehl, und ein Agent kann keines geben. Ob ein gültiges Approve vorliegt, erfährt er nur indirekt:
`pipeline.retry job=approval` wird ohne gültiges Approve verweigert (Verweigerungen zählen nicht zur
Grenze der Neustarts, stehen aber im Protokoll).

- GitHub: Pull Request, „Files changed“, „Review changes“, „Approve“, oder `gh pr review --approve`.
  Berechtigt sind `OWNER`, `MEMBER` und `COLLABORATOR`, und zusätzlich muss die Person Schreibrecht
  haben: MergeWarden fragt für jede Person mit einem Approve für den aktuellen Stand (höchstens einmal
  je Aufruf) `GET repos/<repo>/collaborators/<login>/permission` und lässt `write`, `maintain` und
  `admin` zu (Feld `permission` oder `role_name`), denn ein `COLLABORATOR` kann nur lesen dürfen und
  ein `MEMBER` ist jedes Mitglied der Organisation. Voraussetzung ist ein Token, das Berechtigungen
  lesen darf (Recht zum Lesen der Mitarbeitenden des Repositorys, bei einem fein abgestuften Token
  `Metadata: read`, bei einem klassischen `repo`); schlägt die Abfrage fehl (401, 403, 404 oder
  unlesbar), zählt das Approve nicht. Für Anfragen bleibt es bei `author_association`. GitHub lässt
  die Autorin oder den Autor das eigene Pull Request nicht freigeben.
- GitLab: Merge Request, Schaltfläche „Approve“. MergeWarden liest die Systemnotiz „approved this merge
  request“; berechtigt sind Mitglieder ab Developer, und ein Approve zählt erst, wenn der Stand
  der Kopf dieses Merge Requests war (Zeitpunkt der Version des Merge Requests mit diesem
  Stand, sonst der ältesten Pipeline dieses Merge Requests); ohne beides zählt kein Approve.

Ein neuer Push entwertet das Approve, und die Anfrage wird für den neuen Stand einmal neu gestellt.
Verlangt eine berechtigte Person Änderungen, lehnt die Prüfung ab, bis sie das aufhebt; jeder andere
Mangel (keine Anfrage, kein Approve, ein Approve für einen älteren Stand) heißt Warten.

Drei Schlüssel in `.mergewarden/config.json` stellen das ein. Sie werden aus dem Basis-Branch gelesen,
ein Agent kann sie in seinem Branch nicht lockern, und das Schema prüft sie:

- `code_approval`: `critical` (Vorgabe), `always` oder `off`. `always` verlangt das Approve für jeden
  Merge Request. `critical` verlangt es, wenn eine Quelle der Freigabepflicht trifft (siehe
  [Freigabepflicht aus Regeln](#freigabepflicht-aus-regeln)): kritische Pfade, eine Änderung der
  Konfiguration, das Label, eine Regel der Regeldatei, ein Urteil des Prüfers; ebenso, wenn der Merge Request
  nicht von einem Branch eines Durchlaufs kommt (`mergewarden/<herkunft>-<ticket>`; ein Ad-hoc-Branch hat keinen
  Durchlauf), wenn die Abnahme entfällt (die Kriterien des Stands fehlen) oder wenn ein Kriterium als Bestand
  akzeptiert ist. `off` schaltet die Pflicht ab.
- `approval_polling`: `enabled` (Vorgabe `true`), `interval_seconds` (Vorgabe 60) und `timeout_minutes`
  (Vorgabe 60), je mindestens 1. Es bestimmt, ob der Broker eines Agentenlaufs (`mergewarden agent`)
  von selbst nach dem Approve fragt und den Job `approval` dann einmal neu startet; er endet mit dem
  Broker und belegt nie einen Runner. Bei `code_approval: off` fragt er nicht.
- `agent_pipeline_retry`: `enabled` (Vorgabe `true`), `max_per_head` (Vorgabe 3) und `jobs` (Vorgabe
  leer, also jeder fehlgeschlagene Job). Es begrenzt, was ein Agent über den Broker (`pipeline.retry`)
  in der Pipeline seines eigenen Merge Requests neu starten darf: nur fehlgeschlagene oder abgebrochene
  Jobs des aktuellen Stands, je Stand höchstens `max_per_head`-mal. Eine gefüllte Liste
  `{ "name": …, "max": … }` erlaubt nur diese Jobs, jeden höchstens `max`-mal. Den Job `approval` startet
  der Broker nur mit gültigem Approve, und kann der Host die Versuche nicht nennen, verweigert er.

```json
{
  "code_approval": "critical",
  "approval_polling": { "enabled": true, "interval_seconds": 60, "timeout_minutes": 60 },
  "agent_pipeline_retry": { "enabled": true, "max_per_head": 3, "jobs": [{ "name": "tests", "max": 2 }] },
  "test_evidence": { "red_first": "warn", "mutation": "warn" }
}
```

Der vierte Schlüssel, `test_evidence`, gehört nicht zur Code-Freigabe: `red_first` und `mutation`, je
`off`, `warn` (Vorgabe) oder `block`, bestimmen, ob `finish` die Nachweispflicht verlangt (siehe
[Prüfungen](#prüfungen)).

Die Befehle der Pipeline (alle mit `--pr`, bei GitHub und bei GitLab):

```bash
mergewarden pipeline approval --pr 7
mergewarden pipeline gate --pr 7
mergewarden --role human pipeline retrigger --pr 7 --wait
```

`pipeline approval` ist die erste Stufe. Es liest die Einstellung und die Regeln aus dem Basis-Branch und
die berührten Pfade aus dem Diff, den `pipeline prepare` abgelegt hat, postet die Anfrage einmal je Stand
und endet nur mit Erfolg, wenn keine Freigabe nötig ist oder ein gültiges Approve vorliegt; Warten und
Ablehnen enden mit Fehlerstatus und einem festen Satz mit dem Grund. `pipeline gate` bleibt das
Endurteil: Es liest die Freigabe zusätzlich, postet die Anfrage für den Stand einmal, wenn die Pflicht
besteht und keine Anfrage vorliegt (etwa weil erst das Gate die Lücke sieht), und nennt bei Pflicht den
Grund (kein Durchlauf, die Abnahme entfällt, Bestand akzeptiert). Ohne `--pr` überspringt `pipeline gate`
die Freigabeprüfung; die Vorlage muss `--pr` deshalb immer nennen. Eine rote Pipeline hält `finish` auf; einen eigenen Schalter gibt
es nicht. Ein bereits gemergter Merge Request hält `finish` nicht auf; ein Branch ohne offenen und ohne gemergten Merge Request schon (ADR 0106).

Der Host startet bei einem Approve keine Pipeline, der Job `approval` bliebe also rot.
`mergewarden pipeline retrigger` startet nur diesen Job neu, und nur, wenn für den Stand ein gültiges
Approve vorliegt; sonst tut es nichts und sagt es. Die späteren Jobs laufen von selbst weiter, weil sie
von ihm abhängen. Ohne `--pr` nimmt der Befehl den Pull Request des Durchlaufs; er ist Sache einer Person
(`--role human`, ebenso das MCP-Werkzeug `pipeline_retrigger`), ein Agent bittet seinen Broker. Mit
`--wait` fragt er im Abstand von `approval_polling` bis zum Zeitlimit, auch bei `enabled: false`; eine
Änderungsanforderung beendet das Warten sofort. Das Warten läuft lokal, nie auf einem Runner. Der Befehl
endet mit Erfolg, wenn er den Job gestartet hat oder nichts zu starten war, sonst mit Fehlerstatus. Bei
GitHub braucht das Token dafür das Recht für Actions; fehlt es, sagt ein fester Satz es mit dem Status
des Hosts.

Jeder Neustart steht im Protokoll `log.jsonl` des Durchlaufs als Zeile `pipeline.retry` mit Rolle, Job,
Stand, Nummer des Versuchs, Quelle (`agent`, `person`, `polling`) und Ergebnis (`restarted`, `refused`
mit Grund, `not_available`); Zeitleiste, Audit und Kennzahlen zeigen die Neustarts je Job und Stand. Ein
Neustart ohne Durchlauf (zum Beispiel für einen fremden Pull Request mit `--pr`) wird nicht protokolliert.

### Freigabepflicht aus Regeln

Im Modus `critical` verlangt die Code-Freigabe, wer mindestens eine dieser Quellen trifft
(ADR 0089). Innerhalb einer Auswertung und über die `update`-Aufrufe der Domäne wächst
die Pflicht nur: Ein späterer Schritt senkt sie nie. Jeder CI-Job rechnet aber neu. Ein milderes Urteil
bei einer Wiederholung des Review-Jobs oder ein zwischen zwei Jobs entferntes Label kann die Pflicht
senken; der Anfragekommentar, den ein früherer Job für den Stand gepostet hat, bleibt stehen. Jeder Grund
nennt seine Quelle.

- Eingebaute kritische Pfade und `critical_paths` in `.mergewarden/config.json`: eine Liste von Mustern
  (`*` je Verzeichnis, `**` über Verzeichnisse), relativ, ohne führenden `/` und ohne `..`; Vorgabe leer.
  Das frühere Verzeichnis `.workflow/` ist keine eigene Kategorie mehr; wer es schützen will, trägt es hier
  ein.
- Eine Änderung der eigenen Konfiguration: alles unter `.mergewarden/` außer `runs/`, auch die Regeldatei
  und `.mergewarden/pipeline/`.
- Das Label am Merge Request: `approval_label` (Vorgabe `approval-required`), Groß- und Kleinschreibung
  egal. Nur die Pipeline sieht es, `approval-evaluate` nicht.
- Die Pfadregeln der Regeldatei, soweit nicht ausdrücklich freigestellt.
- Verbale Regeln der Regeldatei, wenn das Urteil des Prüfers sie als zutreffend meldet.

Die Regeldatei ist `.mergewarden/approval-rules.md`, vom Basis-Branch gelesen, nie aus dem Arbeitsbaum.
Den Pfad `.workflow/freigabe.md` der Vorlage liest MergeWarden nicht. Eine fehlende Datei heißt keine Regeln,
eine ungültige Zeile mit Kennung ist ein Fehler mit Ort. Jede Zeile hat die Form
`- <ID> (<Merkmale>): <Text>`; die Merkmale stehen durch Semikolon getrennt in der Klammer:

- `Plan`, `Code` (Komma-getrennt): wann die Regel gilt; ohne Angabe beides.
- `Pfade: <Muster>, …`: die Regel trifft mechanisch, sobald eine geänderte Datei passt, ohne Urteil.
- `Frei von <ID>: <Muster>, …` (statt `Plan` und `Code`): nimmt Pfade von der benannten Pfadregel aus. Eine
  Freistellung gilt nie gegen eingebaute Pfade, `critical_paths`, Label, Konfigurationsänderung, Größe,
  Budget, Binärdatei oder ein Urteil.
- Eine Regel ohne `Pfade` und ohne `Frei von` ist eine verbale Regel und braucht das Urteil des Prüfers.

```markdown
- APPROVAL-01 (Plan, Code): Authentifizierung, Sitzungen, Tokens
- APPROVAL-02 (Code; Pfade: db/migrations/**): Datenbank-Migrationen
- APPROVAL-03 (Code; Pfade: src/auth/**): Auth-Code
- EXEMPT-01 (Frei von APPROVAL-03: src/auth/generated/**): erzeugter Code
```

Hier ist APPROVAL-01 verbal, APPROVAL-02 und APPROVAL-03 sind Pfadregeln, und EXEMPT-01 nimmt erzeugten Code von APPROVAL-03
aus, nicht aber von APPROVAL-02. Eine Regel mit `Pfade` bekommt kein Urteil; soll der Prüfer den Auth-Code
zusätzlich beurteilen, steht dafür eine eigene verbale Regel ohne `Pfade` in der Datei.

`mergewarden approval-evaluate [--kind plan|diff] [--judgement <Datei>]` (MCP: `approval_evaluate`) zeigt
nur lesend, was die Änderung verlangt: nötig, nicht nötig oder Urteil fehlt, mit den Gründen je Quelle
(Pfadregeln mit Kennung und höchstens zehn Pfaden) und den Konflikten. Regeln und Einstellungen kommen vom
Basis-Branch, die Dateien aus dem Diff. `--kind plan` ist eine reine Vorschau für den Plan; die Pipeline
wertet den Plan nicht aus, maßgeblich ist der Diff. Eine Urteilsdatei gilt nur für diesen Befehl; eine
Agentenrolle nennt nur Dateien im Projekt oder im Laufverzeichnis. Der Exit-Code ist 0, wenn die Auswertung
gelang, auch mit Konflikten; ein Fehler (ungültige Regeldatei, unlesbares Urteil, unbekannter Stand) endet
mit Fehlerstatus. Bei `code_approval: off` wird nichts gelesen.

Konflikte meldet MergeWarden selbst und ohne Modell, als Befund, der nicht blockiert: `MW-APPROVAL-001`
(Regeln untereinander: doppelte Kennung, gleiches Muster), `MW-APPROVAL-002` (eine Freistellung überschneidet
eine Regel, die sie nicht nennt; die Anforderung gilt) und `MW-APPROVAL-003` (das Urteil widerspricht der
Mechanik; die strengere Seite gilt). Ändert ein Diff die Regeldatei, prüft das Gate die neue Fassung aus dem
vorbereiteten Stand mit. Dafür braucht es das Revisionsobjekt lokal; ein flacher Checkout ohne den Commit
scheitert (`GIT_DEPTH: "0"` genügt).

Der Anfragekommentar am Merge Request nennt die Gründe, einmal je Stand. `pipeline approval` und
`pipeline gate` enden mit Fehlerstatus, solange die Freigabe fehlt oder abgelehnt ist; sie enden mit
Erfolg, wenn keine Freigabe nötig ist oder ein gültiges Approve vorliegt. Das Urteil liest nur das Gate
(Stufe Final): Fehlt es oder gehört es zu einem anderen Stand, endet das Gate ohne Erfolg und nennt die
Regeln. Der Job `approval` (Stufe BeforeReview) liest es nicht und kennt nur die mechanischen Quellen.
Das Gate endet außerdem ohne Erfolg, wenn kein vorbereiteter Stand vorliegt. Eine geänderte
Binärdatei löst die Pflicht aus (`MANUAL-REVIEW-01`), weil niemand ihren Diff liest.

### Urteil des Prüfers

Verbale Regeln beurteilt MergeWarden nicht selbst, und es schreibt auch keine Urteilsdatei. Das Urteil
schreibt der Review-Job des Projekts, bevor `pipeline gate` läuft. Der Job liest `approval-rules.json`, das
`pipeline prepare` ins Pipeline-Verzeichnis gelegt hat (je Regel `id`, `text`, `plan`, `code`, `paths`,
`exempts`, `verbal`), und schreibt `approval-judgement.json` in dasselbe Verzeichnis:

```json
{
  "fingerprint": "<der Wert von pipeline prepare --sha>",
  "rules": [
    { "rule": "APPROVAL-01", "applies": true, "reason": "ändert die Anmeldung" }
  ]
}
```

- `fingerprint` muss dem vorbereiteten Stand gleichen, also dem Wert, den `pipeline prepare --sha` bekam
  (GitHub: der Kopf-Commit des Pull Requests; GitLab: `CI_COMMIT_SHA`). Ein Urteil für einen anderen Stand
  zählt nicht.
- Jede verbale Regel braucht einen Eintrag, `applies` ist `true` oder `false`. Unbekannte Schlüssel sind ein
  Fehler; die Datei darf höchstens 1 MiB groß und kein Link sein. `reason` ist für Leser; MergeWarden wertet
  ihn nicht aus.
- Das Pipeline-Verzeichnis muss aus den Artefakten der früheren Jobs kommen, nie aus dem Branch. Eine Datei
  im Branch kann den Hash ihres eigenen Commits nicht tragen, und `.mergewarden/pipeline/` im Diff wäre
  ohnehin eine Konfigurationsänderung.
- Ein Projekt mit verbalen Regeln und ohne Erzeuger scheitert am Gate im Modus `critical` (fail-closed), bis
  es einen Review-Job mit dieser Datei ergänzt oder die verbalen Regeln streicht. Projekte mit nur Pfadregeln
  oder ohne Regeln merken nichts.

Der folgende Ausschnitt ist nur eine Skizze: Das Skript `./scripts/judge-approval-rules.sh` gibt es nicht,
es und die Namen der Stufen sind Platzhalter, die das Projekt durch den eigenen Erzeuger ersetzt.

```yaml
review:
  stage: quality
  needs: [approval]
  script:
    # liest .mergewarden/pipeline/approval-rules.json und schreibt
    # .mergewarden/pipeline/approval-judgement.json für den Stand von prepare --sha
    - ./scripts/judge-approval-rules.sh
  artifacts:
    paths: [.mergewarden/pipeline]
```

Das Gate braucht dann `needs: [approval, review]`, damit es die Artefakte des Review-Jobs bekommt.

### Pipeline-Vorlage

Der Job `approval` gehört in die erste Stufe, vor die teuren Jobs; diese hängen von ihm ab (`needs` oder
eine spätere `stage`). Ohne Approve bleibt er rot, die späteren Jobs laufen nicht, und der Host lässt
den Merge nicht zu. Der Ausschnitt für GitLab CI (`MERGEWARDEN_GITLAB_TOKEN` ist eine maskierte
Variable des Projekts mit einem Project Access Token der Rolle Developer und dem Scope `api`; der
Zugang `CI_JOB_TOKEN` genügt nicht):

```yaml
stages: [approval, quality]

variables:
  GIT_DEPTH: "0"
  MERGEWARDEN_GITLAB_API: $CI_API_V4_URL

approval:
  stage: approval
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
  script:
    # mergewarden hier installieren (`cargo install --path crates/mergewarden`)
    - git diff "$CI_MERGE_REQUEST_DIFF_BASE_SHA...$CI_COMMIT_SHA" > diff.patch
    - mergewarden pipeline prepare --sha "$CI_COMMIT_SHA" --diff diff.patch
    - mergewarden pipeline approval --pr "$CI_MERGE_REQUEST_IID"
  artifacts:
    paths: [.mergewarden/pipeline]

tests:
  stage: quality
  needs: [approval]
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
  script:
    - cargo test

gate:
  stage: quality
  needs: [approval, tests]
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
  script:
    - mergewarden pipeline gate --pr "$CI_MERGE_REQUEST_IID"
```

Nach dem Approve muss der Job `approval` neu starten; GitLab tut das nicht von selbst. Das übernimmt
`mergewarden --role human pipeline retrigger --pr <nummer>` (von Hand oder mit `--wait`) oder bei einem
Agentenlauf das Polling des Brokers. Der Ausschnitt für GitHub Actions hat zwei Workflows: den der
Pull Requests und einen, der auf das Review hört (`pull_request_review`) und den Job neu startet:

```yaml
# .github/workflows/pipeline.yml
name: pipeline
on: pull_request
permissions:
  contents: read
  pull-requests: write
jobs:
  approval:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4 # im Projekt an einen Commit-SHA binden
        with: { fetch-depth: 0 }
      # mergewarden hier installieren (`cargo install --path crates/mergewarden`)
      - run: |
          git diff "origin/${{ github.base_ref }}...${{ github.event.pull_request.head.sha }}" > diff.patch
          mergewarden pipeline prepare --sha "${{ github.event.pull_request.head.sha }}" --diff diff.patch
          mergewarden pipeline approval --pr "${{ github.event.pull_request.number }}"
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
  tests:
    needs: approval
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: cargo test

# .github/workflows/approval-retrigger.yml
name: approval-retrigger
on:
  pull_request_review:
    types: [submitted]
permissions:
  contents: read
  pull-requests: read
  actions: write
jobs:
  retrigger:
    if: github.event.review.state == 'approved'
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with: { fetch-depth: 0 }
      # mergewarden hier installieren
      - run: mergewarden --role human pipeline retrigger --pr "${{ github.event.pull_request.number }}"
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

Der Trigger `pull_request_review` startet bei jedem eingereichten Review einen eigenen Durchlauf; der
Workflow prüft über `retrigger` dasselbe Approve wie der Job und startet nur den Job `approval` des Pipeline-Laufs
zum Stand neu. Bei GitHub braucht das Token dafür das Recht `actions: write`. Der Ausschnitt ist eine
Vorlage und nicht gegen einen Runner erprobt; für das Posten der Anfrage verwendet sie
`GITHUB_TOKEN`, und ob eine Anfrage zählt, die ein Bot so postet, ist ungeprüft (Risiko: bei GitHub
zählt nur ein Kommentar einer Person mit `author_association` `OWNER`, `MEMBER` oder `COLLABORATOR`);
bis ein Durchlauf es belegt, nimmt man dafür das Token einer Person mit Schreibrecht. Installation von `mergewarden`, Caches und weitere Jobs
(Prüfer, `pipeline evaluate`) gehören dem Projekt.

## Kennzeichnung und Geheimnisse

Jeder Text, den MergeWarden veröffentlicht, trägt in der ersten sichtbaren Zeile
den Hinweis, dass ein Agent ihn erzeugt hat:

```
> *Erzeugt von MergeWarden (KI-Agent) mit claude-sonnet-5.*
```

Den Modellnamen setzt MergeWarden nur, wenn er ihn kennt. Quelle ist die
Umgebungsvariable `MERGEWARDEN_MODEL`; ohne sie bleibt der Satz ohne Modellteil.
Ein geratenes Modell wäre schlimmer als ein fehlendes, weil Befunde danach
sortiert werden (ADR 0071).

```bash
MERGEWARDEN_MODEL=claude-sonnet-5 mergewarden --role human finish
```

Vor dem Posten prüft MergeWarden den Text auf Geheimnisse: GitHub-Token
(`ghp_…`, `github_pat_…`), GitLab-Token (`glpat-…`), AWS-Zugangsschlüssel
(`AKIA…`) und private Schlüssel. Ein Treffer **verhindert** das Posten; der
Fehler nennt Regel und Zeile, nie den Wert. Ein harmloser Text mit einem
token-ähnlichen Wort wird deshalb abgelehnt und muss umformuliert werden.

## Token für den Push

`open-mr` pusht den Branch mit dem Token des Hosts von `origin`, wenn der Push an
`https://github.com/…` oder an den GitLab-Host des Aufrufers geht (siehe „GitLab“).
Bei GitHub ist das Token `GITHUB_TOKEN` oder `MERGEWARDEN_GITHUB_TOKEN`, bei GitLab
`GITLAB_TOKEN` oder `MERGEWARDEN_GITLAB_TOKEN`; ein Token der anderen Art wird nie
gelesen. Das Token steht weder in der Befehlszeile noch in der Umgebung von `git` noch
in einer benannten Datei: `git` fragt über `GIT_ASKPASS` das eigene Binary, und das
antwortet nur für den Host von `origin`. Weist der Host das Token ab, meldet
MergeWarden das mit einem festen Satz ohne Adresse
(ADR 0072). Ohne Token, bei einer
`ssh`-Adresse und bei jedem anderen Host pusht MergeWarden wie bisher.

## GitLab

Neben `github.com` bedient MergeWarden einen GitLab-Host: `gitlab.com` oder einen selbst
gehosteten Server. Den Host nennt der Aufrufer, nie das Repository: Die Variable
`MERGEWARDEN_GITLAB_API` trägt die Adresse der API, zum Beispiel
`https://gitlab.example.com/api/v4`; ohne sie ist es `https://gitlab.com/api/v4`.
Steht der Server unter einem Unterpfad, gehört er in die Adresse
(`https://beispiel.de/gitlab/api/v4`). Der Host von `origin` muss dem Host der Adresse
gleichen (Groß- und Kleinschreibung und der Port 443 zählen nicht), sonst sagt MergeWarden,
dass der Host nicht bedient wird, bevor es ein Token liest. Das Projekt darf in
Untergruppen liegen (`gruppe/untergruppe/projekt`). `http` ist nur für die API auf
`127.0.0.1`, `[::1]` und `localhost` erlaubt; der Push geht immer über `https`.

Das Token ist `GITLAB_TOKEN` oder `MERGEWARDEN_GITLAB_TOKEN` (in dieser Reihenfolge).
Empfohlen ist ein Project Access Token der Rolle Developer mit den Scopes `api` und
`write_repository` und Ablaufdatum; ein Token einer Person macht sie zur Autorin des Merge
Requests und reicht über ihr ganzes Konto. Beim Start prüft der Broker neben dem
Git-Zugang (`git ls-remote`) die API: Antwortet sie unter der genannten Adresse, und hat das
Token mindestens die Rolle Developer im Projekt oder in seiner Gruppe? Sonst bricht der
Start mit einem festen Satz ab, ohne Adresse und ohne Token.

```bash
export MERGEWARDEN_GITLAB_API=https://gitlab.example.com/api/v4
read -rs GITLAB_TOKEN && export GITLAB_TOKEN
mergewarden agent gitlab:gitlab.example.com/gruppe/projekt#1 --role developer --non-interactive --time-limit 30 --harness claude-code --budget 2
```

Bei GitLab bedient der Broker Push, Merge Request (anlegen, finden, aktualisieren),
Löschen des Branches, Pipeline, Zeit, Statuskommentar, GitLab-Tickets sowie Kommentare am
Merge Request, Diskussions-Threads und den Schutz des Zielbranches; `finish` hat dort dasselbe
Thread- und Schutz-Gate wie bei GitHub. Ein Thread ist eine allgemeine Diskussion ohne Position
im Diff. Ein Merge Request eines Forks mit gleichem Branch-Namen zählt nicht als der des Durchlaufs.
Die Pipeline-Befehle mit `--pr` gehen nur bei GitHub, außer `pipeline approval`, `pipeline gate` und
`pipeline retrigger`, die auch bei GitLab gehen (siehe „Code-Freigabe“).

Mit `draft_pull_requests: true` in der Konfiguration entsteht ein Merge Request als Entwurf
(`Draft: ` im Titel; bei GitHub das Feld `draft`), und jeder neue Stand von `open-mr` macht ihn
wieder zum Entwurf. Der Entwurf ist eine Merge-Sperre am Host: solange er steht, lässt der Host das
Mergen nicht zu. Aufheben darf ihn nur eine Person: `finish` hebt den Entwurf auf, nachdem das
Gate bestanden ist, und `confirm-merge-ready` tut es, wenn der Merge Request schon besteht. Ein Agent
hat dafür weder Recht noch Operation. Misslingt das Aufheben, bleibt der Durchlauf abgeschlossen, ein
fester Satz meldet es, und die Person hebt den Entwurf am Host auf
(ADR 0085). Die Code-Freigabe durch einen Approve am Host
ist davon unabhängig (siehe „Code-Freigabe“). Ein Probelauf gegen GitLab hat Push, Merge Request und
das Löschen des Branches geschafft; das Löschen schloss den offenen Merge Request. Das Token
hatte `api` und `write_repository`; ob `api` allein reicht, ist offen
(ADR 0082). Das Projekt muss das Laufverzeichnis
ignorieren (`.mergewarden/` in `.gitignore` oder `.git/info/exclude`); sonst bricht `open-mr` mit
„im Arbeitsbaum liegen Dateien, die der Durchlauf nicht geschrieben hat“ ab.

## Broker

`mergewarden broker start <ticket>` startet den Broker einer Aufgabe, den einen
Prozess, der das Token halten soll. Er prüft Durchlauf, `origin` und die Variable des
Tokens, bevor er etwas anlegt, und meldet jeden Mangel in einer Zeile ohne Token
und ohne Adresse. Danach sperrt er die Aufgabe, schreibt „Broker läuft.“ und
beantwortet die Anfragen aus `broker/requests/` im Laufverzeichnis, bis
`broker.stop` kommt. Ein zweiter Broker für denselben Durchlauf scheitert mit einer
Zeile, die den Prozess aus der Sperrdatei als ungeprüft nennt. Welche Operationen
es gibt und wie die Dokumente aussehen, steht in
ADR 0073 und im Schema
`docs/schema/broker.schema.json`.

`mergewarden agent <ticket> --role <rolle> -- <befehl…>` startet Broker und
Agent zusammen: Es prüft wie `broker start`, fragt den Host mit
`git ls-remote`, ob er die Anmeldung annimmt, und startet den Befehl ohne
`GITHUB_TOKEN`, `GITLAB_TOKEN`, `GH_TOKEN`, `GIT_ASKPASS`, `SSH_AUTH_SOCK`,
`GIT_CONFIG_*` und die Askpass-Variablen in der Umgebung; gesetzt sind
`MERGEWARDEN_ROLE` und `MERGEWARDEN_STATE_FILE`. Endet der Befehl, endet der
Broker und mit ihm die Prozessgruppe des Agenten. Die Rolle ist Pflicht
(`--role` oder `MERGEWARDEN_ROLE`), auch für `broker start`. Erlaubt sind
`analyst`, `developer`, `reviewer` und `tester`; ein Analyst liest nur, ein Reviewer
schreibt Threads und Kommentare, ein Tester schreibt Tests und führt sie aus, ein Entwickler pusht und veröffentlicht
(ADR 0078).

Eine Agentenrolle erreicht den Host nur über diesen Broker: `open-mr`, `close`
und `pipeline-status` brechen ohne laufenden Broker mit einem Satz ab, der
`mergewarden agent` nennt, und Threads, Branch-Schutz, Zeit und
Statuskommentar gehen ebenfalls über ihn. Wer als Person arbeitet, gibt
`--role human` an; ohne `--role` gilt `developer`
(ADR 0079).

### Ohne Terminal laufen

Ein Skript, ein Cron-Job oder ein CI-Runner startet einen Durchlauf mit
`--non-interactive`; der Exit-Code sagt, was geschehen ist:

`mergewarden agent <ticket> --role developer --non-interactive --time-limit 120 -- <befehl…>`

`--time-limit` ist Pflicht: ganze Minuten von 1 bis 1440, ohne Standardwert. Ohne
Limit, mit einem Limit außerhalb der Grenzen und mit einem Limit ohne
`--non-interactive` bricht der Befehl ab, bevor etwas startet. Der Befehl des Agenten
bekommt kein Terminal (`stdin` kommt aus `/dev/null`); ist die Zeit um, wird er
beendet. Den Ausgang liest MergeWarden aus der Phase des Durchlaufs, nicht aus dem, was der
Agent ausgibt.

| Code | Bedeutung |
| --- | --- |
| 0 | Der Durchlauf steht am Merge Request (oder ist abgeschlossen) |
| 1 | Fehlgeschlagen: der Befehl endete mit einem Fehler, auch wenn der Durchlauf den Merge Request erreicht hat, oder der Durchlauf ist nicht lesbar |
| 3 | An einem Gate pausiert: ein Mensch muss den Plan freigeben, eine Eskalation entscheiden oder am Haltepunkt den Diff bestätigen |
| 4 | Das Limit (Zeit oder Budget) ist erschöpft, ohne dass der Durchlauf ein Gate oder den Merge Request erreicht hat |

Die 2 bleibt der Argumentprüfung. Eine Zeile auf `stderr` nennt Ausgang, Phase und
das Ende des Befehls. Der Schalter gibt nichts frei: Freigaben bleiben Handlungen
eines Menschen, und `--role human` bleibt für `agent` verboten. Ohne
`--non-interactive` gilt wie bisher der Exit-Code des Befehls
(ADR 0080).

### Claude Code als Agent

Statt eines eigenen Befehls startet MergeWarden Claude Code selbst:

`mergewarden agent <ticket> --role developer --non-interactive --time-limit 120 --harness claude-code --budget 5`

`--harness` ersetzt den Befehl hinter `--` (beides zusammen ist ein Fehler),
verlangt `--non-interactive` und `--budget` (Dollar, größer als 0) und kennt nur
`claude-code`; `opencode`, `pi-dev` und `aider-desk` lehnt der Befehl ab. Vor dem
Start prüft er, dass `claude` im `PATH` steht und dass eine Anmeldung da ist
(`CLAUDE_CODE_OAUTH_TOKEN`, `ANTHROPIC_API_KEY` oder `~/.claude/.credentials.json`; unter
macOS liegt sie in der Keychain und wird nicht geprüft); fehlt etwas, nennt eine Zeile
es, ohne einen Wert, und nichts wird angelegt. Der Aufruf ist `claude -p` mit
`--permission-mode acceptEdits`, dem einen erlaubten Werkzeug `Bash(mergewarden:*)` und dem
Budget. `acceptEdits` erlaubt dem Agenten Änderungen an Dateien im Arbeitsordner (er legt
den Plan und die Änderung selbst an) und verweigert den Rest; `--permission-mode dont-ask`
verweigert auch das, `--permission-mode auto` lässt Claude Code selbst entscheiden.
`--model <NAME>` wählt das Modell (`--model haiku`), `--effort <STUFE>` den Aufwand (`low`, `medium`,
`high`, `xhigh`, `max`); ohne die Schalter gilt die Modellkategorie der Rolle (siehe „Modell und
Aufwand je Rolle“ unten). Das Verzeichnis des `mergewarden`-Binaries steht für den Agenten vor dem `PATH`,
und der Startprompt gibt ihm den Auftrag seiner Rolle, nennt Werkzeuge, Arbeitsordner und
Laufverzeichnis (siehe „Prompts je Rolle“ unten). Das Ergebnis von
`claude` geht unverändert auf `stdout`, auf `stderr` stehen der Ausgang des Durchlaufs, die
Kosten und die Aktionen, die Claude Code nicht ausführen durfte.

Den Exit-Code bestimmt weiter die Phase des Durchlaufs. Ein Fehler des Aufrufs oder ein
Ergebnis, das sich nicht lesen lässt, gibt 1; ein erschöpftes Budget gibt 4, es sei
denn, der Durchlauf steht am Merge Request (0) oder an einem Gate (3). Verweigert Claude
Code auch nur eine Aktion (Blockade), endet der Befehl mit 1, selbst am Merge Request;
die Zeile auf `stderr` nennt die Aktionen. Blockade und erschöpftes Budget zusammen
geben 1.

**Risiken.**

- Der Modus verweigert, was nicht erlaubt ist; er schützt nicht davor, dass ein Text im
  Ticket oder im Code den Agenten zu etwas überredet, das erlaubt ist. Mit `acceptEdits`
  gehört dazu, Dateien im Arbeitsordner zu ändern und Dateibefehle der Shell dort
  auszuführen (geprüft: `echo > datei` läuft, `curl` und `git` nicht). Der Agent kann
  alle `mergewarden`-Befehle seiner Rolle ausführen.
- `bypassPermissions` wird nicht verwendet und lässt sich nicht wählen.
- Es gibt keine Sandbox und kein Sicherheitsprofil: Der Agent läuft mit dem `HOME` des
  Aufrufers, mit dessen Dateien und Keychain. Die gefilterte Umgebung hält nur Tokens
  des Hosts fern. Wer das nicht will, startet den Befehl in einem Container oder unter
  einem eigenen Benutzer (offen bis 12.4).
- Das Budget ist eine Grenze mit Überhang: Claude Code bricht erst nach einem Zug ab
  und kostet dann mehr als angegeben.
- Probelauf mit einem kleinen Modell und knappem Budget (`mergewarden agent` für Analyse und Plan,
  Umsetzung, Review, Merge Request und `close`): Die Agenten hielten die
  Regeln ihrer Rolle ein. Ein gemischter Bash-Befehl (`ls && git …`) wurde jedes Mal verweigert und
  kostete Züge. Ein Durchlauf mit einer `criteria.json` ohne Verbindlichkeit blieb stehen, weil der
  Prompt vorhandene Dateien nicht ändert; ein Mensch ersetzt sie
  (ADR 0081, ADR 0084).

### Modell und Aufwand je Rolle

Eine Rolle nennt eine Modellkategorie, nie ein Modell; welches Modell und welcher Aufwand dahinter
stehen, legt eine Tabelle fest. Eingebaut sind drei Kategorien: `schnell`
(`haiku`/`low`), `standard` (`sonnet`/`medium`) und `gruendlich` (`sonnet`/`high`). Jede Rolle nutzt
`standard`, solange das Projekt nichts anderes sagt. Ein Projekt ändert das im Schlüssel `agents` von
`.mergewarden/config.json`, gelesen aus dem Basis-Branch:

```json
{
  "agents": {
    "categories": {
      "standard": { "model": "sonnet", "effort": "medium" },
      "gruendlich": { "model": "opus", "effort": "high",
                      "by_harness": { "claude-code": { "model": "claude-opus-5" } } }
    },
    "roles": { "reviewer": "gruendlich" }
  }
}
```

- `categories` ersetzt die eingebaute Tabelle vollständig; was dort fehlt, gibt es nicht. Ohne
  `standard` muss `roles` alle vier Rollen nennen, sonst bricht das Lesen der Konfiguration ab.
- `roles` kennt `analyst`, `developer`, `reviewer` und `tester` und nennt nur Kategorien der geltenden Tabelle;
  ein anderer Schlüssel oder eine unbekannte Kategorie bricht das Lesen der Konfiguration ab.
- `model` ist ein Alias oder eine feste ID; geprüft wird nur, dass der Name nicht leer ist, nicht mit
  `-` beginnt und weder Leerraum noch Steuerzeichen enthält. Ein Alias kann vom Anbieter neu zugeordnet werden. `effort`
  ist `low`, `medium`, `high`, `xhigh` oder `max`.
- `by_harness` gibt je Harness (`claude-code`, `opencode`, `pi-dev`, `aider-desk`) einen eigenen
  Modellnamen; ohne Eintrag gilt `model`.

Vorrang: `--model` und `--effort` (je für sich) vor der Kategorie der Rolle, die vor der eingebauten
Tabelle. Nur der Claude-Code-Adapter macht aus der Wahl `--model` und `--effort`; ein Harness, der
nicht wählen kann, lehnt ab, statt die Wahl fallen zu lassen. Eine Änderung unter `.mergewarden/`
braucht die Code-Freigabe (`CONFIG-CHANGE`) (ADR 0100). Der Agent
bekommt das gewählte Modell als `MERGEWARDEN_MODEL`, und ein veröffentlichter Text nennt es.

### Prompts je Rolle

Der Startprompt hängt von der Rolle (`--role analyst|developer|reviewer|tester`) und der Sprache
(`--lang`) ab; er ist der Auftrag der Rolle, in den Formaten und Befehlen von
MergeWarden (ADR 0084):

| Rolle | Auftrag |
| --- | --- |
| `analyst` | `analyse.json` und `criteria.json` nach dem Ticket; keine Fragen an den Menschen, sondern `questions` in der Analyse |
| `developer` | Plan (`plan.md`), Umsetzung test-getrieben, Tests mit `mergewarden test`, Veröffentlichen mit `open-mr`; fehlen Analyse oder Kriterien, schreibt er sie zuerst; mit Tester zuerst Stubs und `interfaces.json`, Abschluss mit `skeleton-done` |
| `reviewer` | Review (`findings.json`, `mergewarden review`) und Abnahme (`abnahme.json`), ohne Code zu ändern; in der Stufe `interface-review` das Schnittstellen-Review (`interface-review.json`, `mergewarden interface-review`) |
| `tester` | Tests zu den Kriterien in eigenen Dateien gegen die Stubs, ohne Stubs oder Produktionscode zu ändern; Abschluss mit `tests-done` |

Alle vier prüfen ihre Dateien vorab (`status`, `check-plan`), halten an den Gates an und
schließen mit einem Ergebnisbericht. Die Beispiele in den Prompts sind die des Parsers: ein Test
liest sie aus den Standardtexten und lässt die echten Adapter sie prüfen.
Nach einer Nacharbeit ergänzt MergeWarden beim Entwickler den gespeicherten Grund als zitierten
Text; Analyst und Reviewer erhalten diesen Zusatz nicht.

**Prompts je Projekt.** Ein Projekt ersetzt den ganzen Standardtext einer Rolle und Sprache durch
eine Datei `<rules-dir>/prompts/<rolle>.<sprache>.md`, vorgabegemäß
`.mergewarden/prompts/developer.de.md`. Gelesen wird sie aus dem Basis-Branch (`--config-branch`),
nie aus dem Arbeitsbaum: ein Agent, der unter `acceptEdits` Dateien schreibt, ändert damit nicht den
Prompt späterer Durchläufe; seine Änderung gilt erst nach dem Merge. Der Text darf die Platzhalter
`{ticket}`, `{role}`, `{directory}` und `{request}` enthalten; die ersten drei sind Pflicht. Ein
unbekannter oder fehlender Platzhalter, mehr als 10 KB und ein Text ohne UTF-8 beenden den Start
mit einer Zeile, die die Datei nennt, bevor ein Token gelesen oder ein Prozess gestartet wird. Zum
Anpassen kopiert man einen Standardtext aus
`crates/mergewarden_adapters/src/harness_claude_code/prompts/` (Bausteine `head`, `analysis`,
`plan`, `skeleton`, `reviewer`, `interface-review`, `tail` je Sprache) und ändert ihn.

## Prüfungen

```bash
mergewarden test
mergewarden test -- cargo test
mergewarden mutate -- cargo test
mergewarden evidence
mergewarden review
mergewarden rules --language rust
```

`test` führt den Befehl (oder die konfigurierten Teile) ohne Shell aus und legt `tests.json` ab; ein roter Test
ist kein Fehler. Der Befehl bekommt nur `PATH`, `HOME`, die Locale-Variablen,
`TMPDIR`, `TZ`, `TERM`, `USER`, `LOGNAME`, `SHELL` und die Toolchain-Orte `RUSTUP_HOME`, `CARGO_HOME`, `RUSTUP_TOOLCHAIN`; der Wert eines Geheimnisses
(Namen wie `*_TOKEN`, ab 8 Zeichen) steht als `<REDACTED>` in Ausgabe und Bericht.
Legt der Durchlauf Dateien an, die `.gitignore` nicht kennt, nennt `test` sie als Hinweis
(`new_files` in `tests.json`). Das schützt vor Versehen und ist keine Sandbox. `mutate` wendet `mutation.json` in einer Kopie des Baums an:
schlagen die Tests dort fehl, ist die Garantie belegt, sonst hat die Mutante
überlebt. `evidence` liest aus dem Protokoll, ob ein Test erst rot und dann grün
war. `review` bindet eine Runde an den Diff, `rules` zeigt den Regelkatalog.
Blockierende Befunde stoppen `finish` erst beim Abschluss (Meilenstein 5).

### Nachweispflicht

`finish` prüft nach dem letzten Testlauf zwei Nachweise, jeden mit eigenem Schalter unter
`test_evidence` in `.mergewarden/config.json` (siehe [Konfiguration](#code-freigabe)):

- `red_first`: Ein Testlauf ist fehlgeschlagen, bevor der erste bestand (über das ganze Protokoll des
  Durchlaufs; er bleibt über Nacharbeit gültig).
- `mutation`: Jedes Kriterium mit der Belegart `test` und der Stärke `must` hat eine gefangene Mutante
  (`mutate`), die zum aktuellen Diff gehört. Ändert sich der Diff danach, muss `mutate` erneut laufen;
  eine Zeile ohne Fingerabdruck aus einem alten Protokoll gilt als veraltet.

Mit `off` läuft die Prüfung nicht, mit `warn` (Vorgabe) endet `finish` erfolgreich und nennt den Mangel
als Hinweis (einmal je Mangel und Diff im Protokoll; `evidence` und die Prüfunterlage zeigen ihn immer),
mit `block` lehnt `finish` ab und nennt Nachweis und Kriterien. Ein Durchlauf ohne Kriterium mit der Belegart
`test` hat nichts zu belegen. Schaltet `rules.json` die Regel `MW-TEST-001` oder `MW-TEST-005` ab, gilt
der zugehörige Nachweis als `off`. `finish` führt `mutate` nie selbst aus. Grenze: `pipeline gate` und
der Job `approval` prüfen den Nachweis nicht, weil sie das Protokoll nicht lesen
(ADR 0099).

### Tester

Ein Projekt kann einschalten, dass ein eigener Agent in der Rolle `tester` die Tests schreibt. Der
Schlüssel steht in `.mergewarden/config.json` und wird wie alle anderen aus dem Basis-Branch gelesen:

```json
{
  "tester": { "mode": "off", "interface_review": "auto" }
}
```

`mode` ist `off` (Vorgabe) oder `on`. `interface_review` ist `off`, `auto` (Vorgabe) oder `always` und
bestimmt, wann der Prüfer die Schnittstellen der Stubs beurteilt: `auto` verlangt es, wenn der
Entwickler die Schnittstellen ganz oder teilweise selbst entworfen hat. Ein unbekannter Wert oder
Schlüssel bricht das Lesen der Konfiguration ab. Die Entscheidungen dahinter stehen in
ADR 0101 (Rolle), ADR 0102 (Stufen),
ADR 0103 (Vertrag und Review) und
ADR 0104 (Schutz der Tests, mit den bekannten Grenzen).

Mit eingeschaltetem Tester führt die erste Planfreigabe eines Durchlaufs in die Stufe `skeleton` der Phase
`Implementation`; die Stufen `interface-review`, `tests` und `build` folgen. Eine spätere Freigabe (nach
`rework`, `revoke-plan` oder `answer`) behält die Stufe, die der Durchlauf schon hat, und beginnt keine neuen
Stubs. Ohne Tester steht ein Durchlauf immer in `build`; ein Durchlauf, den eine ältere Fassung geschrieben hat,
betritt seine erste Stufe mit der nächsten Freigabe. Außerhalb von `Implementation` gilt die Stufe als
`build`. Mit eingeschaltetem Tester lehnen `open-mr` und `confirm-merge-ready` ab, solange der Durchlauf nicht
in `build` steht; ist der Tester aus, zählt eine gespeicherte Stufe nicht. `rework` und `reopen` ändern
die Stufe nicht: Eine unfertige Stufe bleibt und wird nicht übersprungen, die Tests des Testers bleiben,
und ein wieder geöffneter Durchlauf setzt nach der nächsten Freigabe die Stufe fort, in der er eskalierte.
`reopen` gibt außerdem je einen weiteren Versuch für die Wiederholungen des Schnittstellen-Reviews und die
Rückweisungen der Tests frei.

| Stufe | Rolle | Abschluss | Nächste Stufe |
| --- | --- | --- | --- |
| `skeleton` | `developer` | `skeleton-done` | `interface-review`, wenn das Review verlangt ist, sonst `tests` |
| `interface-review` | `reviewer` | `interface-review` | `tests`, wenn alle Kriterien testbar sind und die Stubs keine Logik enthalten, sonst zurück nach `skeleton` |
| `interface-review` | `developer` | `skeleton-done` (übergibt geänderte Stubs neu) | `interface-review`, wenn das Review verlangt ist, sonst `tests` |
| `tests` | `tester` | `tests-done` | `build` |
| `build` | `developer` | wie ohne Tester | – |

#### Stubs und Schnittstellenvertrag

In der Stufe `skeleton` legt der Entwickler die Stubs an (die Schnittstellen als Code ohne Logik) und schreibt den
Schnittstellenvertrag `interfaces.json` ins Laufverzeichnis:

```json
{
  "source": "plan",
  "interfaces": [
    { "path": "crates/x/src/lib.rs", "name": "parse_rule", "signature": "fn parse_rule(&str) -> Result<Rule, RuleError>", "criteria": ["CRITERION-1"] }
  ]
}
```

`source` ist `plan` (alle Einträge stammen aus Planschritten der Klasse `interface`), `developer` (der
Entwickler hat alles entworfen) oder `mixed` (der Plan nennt einen Teil). Jeder Eintrag nennt Pfad (relativ
zum Projekt, ohne `..`), Name, Signatur und die Kriterien, die er belegen hilft. Ein unbekannter Schlüssel,
ein leeres Feld oder ein Kriterium, das der Durchlauf nicht kennt, ist ein Fehler; die Datei darf höchstens
64 KB groß sein.

`mergewarden skeleton-done -- cargo test` (MCP: `skeleton_done`) schließt die Stufe ab. Nur `developer`
und `human` dürfen das, und nur mit eingeschaltetem Tester in der Stufe `skeleton` oder
`interface-review`; mit `mode: off` lehnt der Befehl ab. In `interface-review` übergibt er geänderte
Stubs neu (siehe unten). Er prüft den Vertrag: Jedes Kriterium mit dem Nachweis `test` braucht mindestens
einen Eintrag, sonst nennt die Ablehnung alle Kriterien ohne Eintrag. Ohne `criteria.json` lehnt der
Befehl ab, weil es nichts gibt, woran der Vertrag zu messen wäre. Danach führt MergeWarden den Testbefehl
selbst aus; der Testlauf muss bestehen, denn er zeigt, dass die Stubs bauen. Ein gescheiterter Testlauf wird
mit seinem Exit-Status abgelehnt. Der Testlauf steht mit der Aktion `skeleton-done` im Protokoll, zählt
aber nicht als Testbeleg: weder für „rot vor grün“ noch für die Abdeckung des Diffs bei Abschluss und
Veröffentlichung noch in der Prüfunterlage, denn er belegt nur, dass die Stubs bauen. Die angenommene
Zeile von `skeleton-done` nennt Rolle und Fingerabdruck des Diffs, den Fingerabdruck der Stubs. Dann wechselt der Durchlauf nach
`interface-review`, wenn `interface_review` es verlangt (`always` immer, `auto` bei `developer` und
`mixed`, `off` nie), sonst direkt nach `tests`. Jede Ablehnung steht im Protokoll.

#### Schnittstellen-Review

In der Stufe `interface-review` beurteilt ein Reviewer die Schnittstellen, bevor der Tester die Tests
schreibt. Er schreibt sein Urteil `interface-review.json` ins Laufverzeichnis:

```json
{
  "diff": "<Fingerabdruck der Stubs, 64 Zeichen>",
  "criteria": [
    { "id": "CRITERION-1", "verdict": "testable", "evidence": "parse_rule nimmt den Text und liefert die Regel" },
    { "id": "CRITERION-2", "verdict": "not-testable", "evidence": "keine Schnittstelle liefert die Fehlerart" }
  ],
  "skeleton": { "verdict": "hollow", "location": null }
}
```

`criteria` nennt genau die Kriterien mit dem Nachweis `test`, jedes einmal: `testable`, wenn ein Test es
über die Schnittstellen belegen kann, sonst `not-testable` mit `evidence` (Pflicht). `skeleton` ist
`hollow` (Code ohne Logik) oder `has-logic` mit `location` (Pflicht). Ein fehlendes oder zusätzliches
Kriterium, ein unbekannter Schlüssel oder Wert ist ein Fehler; die Datei darf höchstens 64 KB groß sein.
`diff` ist der Fingerabdruck der Stubs aus der angenommenen Zeile von `skeleton-done` im Protokoll.

`mergewarden interface-review` (MCP: `interface_review`) verbucht das Urteil. Nur `reviewer` und
`human` dürfen das, und nur mit eingeschaltetem Tester in der Stufe `interface-review`; eine Ablehnung
wegen Rolle, Stufe oder Schalter liest keine Datei. Das Urteil gilt nur für die Stubs, wie sie übergeben
wurden und wie es steht: `diff` muss dem Fingerabdruck der angenommenen `skeleton-done`-Zeile und dem des
aktuellen Diffs gleichen, sonst lehnt der Befehl ab; geänderte Stubs machen das Urteil also
ungültig. Sind alle Kriterien `testable` und das Urteil zu den Stubs `hollow`, wechselt der Durchlauf nach `tests`.
Sonst geht er zurück nach `skeleton`, der Entwickler überarbeitet die Stubs und meldet sie erneut mit
`skeleton-done`. Das Review darf sich so höchstens zweimal wiederholen: Das dritte gescheiterte Review
eskaliert den Durchlauf an einen Menschen (Grund `interface-review`, die Ursachen nennen die Kriterien und
`skeleton`). Die Stufe bleibt dabei stehen; `reopen` gibt einen weiteren Versuch frei, und nach der
nächsten Freigabe beurteilt der Reviewer erneut. Ändern sich die Stubs, während der Durchlauf in
`interface-review` steht (etwa weil der Entwickler nach `reopen` behebt, was das Review gefunden hat),
ist jedes Urteil auf den alten Fingerabdruck veraltet; dann übergibt der Entwickler die Stubs mit
`skeleton-done` neu. Das läuft mit denselben Prüfungen, hält den neuen Fingerabdruck fest und lässt die
Stufe stehen (oder wechselt nach `tests`, wenn das Review nicht mehr verlangt ist); es verbucht kein
Urteil und zählt nicht als Wiederholung. Die angenommene Zeile nennt Rolle und Fingerabdruck der
Stubs, jede Ablehnung steht mit Rolle im Protokoll.

#### Tests des Testers

Betritt ein Durchlauf die Stufe `tests` (nach `skeleton-done` ohne Review oder nach einem sauberen
Schnittstellen-Review), hält MergeWarden den Stand des Arbeitsbaums fest: jede Datei, die Git verfolgt
oder die nicht ignoriert ist, mit dem Fingerabdruck ihres Inhalts (`git hash-object`), in
`tester-base.json` im Laufverzeichnis. Nur das Laufverzeichnis zählt nicht mit; Konfiguration und Regeln
unter `.mergewarden/` zählen wie jede andere Datei. Eine Größengrenze je Datei gibt es nicht. Eine Datei,
die der Prozess nicht lesen darf, lässt den Übergang mit ihrem Pfad scheitern; ein Mensch korrigiert das
Leserecht.
Wäre `tester-base.json` größer als 8 MB, lehnt der Übergang nach `tests` ab, bevor der Tester beginnt.
Der Tester schreibt die Tests in eigene Dateien in einem Testpfad: ein Verzeichnis `tests`, `test`,
`__tests__` oder `spec` oder ein Name wie `test_*`, `*_test.*`, `*.test.*`, `*.spec.*` oder `*Test.java`.
Dateien, die das Projekt bauen, prüfen oder bewachen, sind nie Testpfad, auch in einem Testverzeichnis
und ohne Rücksicht auf Groß- und Kleinschreibung: Bau- und Manifestdateien wie `build.rs`, `Cargo.toml`,
`Cargo.lock`, `package.json`, `Makefile`, `CMakeLists.txt`, `go.mod`, `pom.xml`, `build.gradle`,
`requirements.txt`, `Dockerfile`, `.gitignore` und `.gitlab-ci.yml` (die vollständige Liste steht in
`NEVER_TEST_FILES`) und alles unter `.github/`, `.gitlab/`, `.circleci/`, `.buildkite/`, `.cargo/`,
`.husky/`, `.mergewarden/` oder `xtask/`. Die Liste schließt aus, was sonst wie ein Test aussähe; eine
Bau- oder CI-Datei, die sie nicht nennt, zählt in einem Testpfad als Test.
Nennt das Ticket einen Umfang (`## Umfang`), muss er die Testpfade des Testers einschließen, etwa
`tests/**`; sonst melden `review` und `finish` jede Testdatei als blockierenden Befund `SCOPE-01`
(ADR 0027).

`mergewarden tests-done -- cargo test` (MCP: `tests_done`) schließt die Stufe ab. Nur `tester` und
`human` dürfen das, und nur mit eingeschaltetem Tester in der Stufe `tests`; eine Ablehnung wegen Rolle,
Stufe oder Schalter liest nichts und führt nichts aus. Der Befehl vergleicht den Arbeitsbaum mit
`tester-base.json`: Ist eine Datei außerhalb der Testpfade neu, geändert oder gelöscht, lehnt er mit
`MW-TESTER-003` ab, nennt die Dateien und führt keinen Test aus. Ein Testmodul in einer Quelldatei zählt
dabei als Änderung am Code. Braucht der Tester eine solche Änderung (etwa eine Testabhängigkeit), nimmt
ein Mensch die Datei mit einer Ausnahme heraus; der Ort ist der Pfad, Wort für Wort:

```bash
mergewarden --role human except --rule MW-TESTER-003 --location Cargo.toml --reason "Testabhängigkeit"
```

Gibt es keine neue oder geänderte Testdatei, lehnt der Befehl ebenfalls ab, ohne Tests auszuführen.
Sonst führt MergeWarden den Testbefehl selbst aus und schreibt den Testlauf mit der Rolle des Aufrufers und
der Aktion `tests-done` ins Protokoll. Danach nimmt es den Baum noch einmal auf: Hat der Testlauf eine
vorhandene Datei geändert oder gelöscht, ob Test oder nicht, oder eine neue Datei außerhalb der
Testpfade angelegt, lehnt der Befehl mit `MW-TESTER-003` ab und nennt die Dateien; sonst könnte der
Testbefehl die Tests während des Testlaufs leeren. Die Zeile des Testlaufs bleibt im Protokoll. Eine Ausnahme
eines Menschen für den Pfad (etwa für einen Formatierer, der mit den Tests läuft) nimmt die Änderung an.
Besteht der Durchlauf vollständig, lehnt der Befehl mit `MW-TESTER-002` ab: Die Stubs enthalten dann schon
Logik, oder die Tests prüfen nichts. Ein solcher grüner Testlauf zählt nicht als Testbeleg. Scheitert der Testlauf, ist er der rote Testlauf für „rot vor grün“; MergeWarden schreibt die neuen
und geänderten Testdateien mit dem Fingerabdruck, mit dem der Tester sie übergeben hat (eine angenommene
Änderung mit dem Fingerabdruck nach dem Testlauf), dazu jede Datei, die der Testlauf neu in einen Testpfad
geschrieben hat (etwa einen Snapshot), nach `tester-tests.json`, und der Durchlauf wechselt nach `build`:

```json
{
  "files": [
    { "path": "tests/parse_rule.rs", "hash": "<Fingerabdruck des Inhalts>" }
  ]
}
```

Beide Dateien schreibt nur MergeWarden; ein Pfad darin dient nur dem Vergleich der Fingerabdrücke. Sie
liegen im Laufverzeichnis, das der Agent ebenfalls schreiben kann
(ADR 0087, Punkt 9). Deshalb versiegelt MergeWarden jeden
Schreibvorgang im Protokoll: Eine Zeile `sealed` nennt die Datei und den SHA-256-Digest dessen, was
geschrieben wurde (in `timeline`: `versiegelt: tester-tests.json (3a7bd3e2360a)`). Jedes spätere Lesen
vergleicht die Datei mit ihrem neuesten Siegel; eine Datei, die umgeschrieben, entfernt, nie versiegelt
wurde oder sich nicht lesen lässt, lässt `tests-done` und `reject-tests` ablehnen und nennt die Datei;
`review`, `finish` und das Tor vor dem Pull Request melden sie als Befund von `MW-TESTER-001`. Der Ort
nennt die Datei, den vollen Digest des neuesten Siegels und den vollen Digest der Datei, wie sie jetzt
steht, etwa `tester-tests.json@3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b..9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08` (`unsealed`, wenn niemand die Datei
versiegelt hat, `removed`, wenn sie fehlt). Wie der Durchlauf weitergeht, entscheidet ein Mensch:
`except --rule MW-TESTER-001 --location <ort>` mit genau dem Ort, den Ablehnung oder Befund nennen,
hebt den Siegel-Befund für diesen Inhalt gegen dieses Siegel auf; die versiegelten Einträge von `tester-tests.json` zählen weiter (für die beiden Befehle muss die Ausnahme außerdem nach dem
neuesten Siegel stehen), oder `abort` beendet den Durchlauf. Die Ausnahme gilt nur für diesen Inhalt: Ein
weiteres Umschreiben oder ein neues Siegel ist ein neuer Befund, den die alte Ausnahme nicht deckt. Auch das Protokoll liegt im Laufverzeichnis; das Siegel hebt die Hürde vom Bearbeiten einer
JSON-Datei auf das Fälschen des Protokolls. Die angenommene Zeile nennt Rolle und Fingerabdruck des Diffs,
jede Ablehnung steht mit Rolle im Protokoll. Grenzen: MergeWarden unterscheidet einen gescheiterten Test
nicht von einem Build, der nicht kompiliert; beides ist rot. Der Testbefehl gehört dem Agenten:
`tests-done -- false` scheitert und zählt so als „rot gegen die Stubs“ und als roter Testlauf für „rot vor
grün“, und `skeleton-done -- true` „beweist“, dass die Stubs bauen. Die Protokollzeile hält den Befehl
nicht fest, und jeder Testlauf überschreibt den Testbericht `tests.json`. Ein `run-tests`, das in `skeleton`
oder `interface-review` besteht, ist der erste bestandene Testlauf ohne roten davor; „rot vor grün“ fehlt
dann für den Rest des Durchlaufs, auch nach dem roten Testlauf von `tests-done`
(ADR 0104).

In der Stufe `build` kann der Entwickler die Tests zurückweisen: `mergewarden reject-tests "Grund"` (oder
`--reason`; MCP: `reject_tests` mit `reason`). Nur `developer` und `human` halten das Recht
`RejectTests`, und nur mit eingeschaltetem Tester in der Stufe `build`; Phase, Recht, Schalter und Stufe
werden geprüft, bevor etwas gelesen oder geschrieben wird, und jede Ablehnung steht mit Rolle im
Protokoll. Der Grund ist Pflicht (höchstens 8000 Zeichen; Steuerzeichen außer Zeilenumbruch und Tabulator
fallen weg; ein Zeilenumbruch im Grund erscheint in `timeline` als `\n`). Der Durchlauf geht zurück in die Stufe
`tests`, `test_rejections` steigt um eins, und MergeWarden nimmt den Arbeitsbaum als neue
`tester-base.json` auf. Der Befehl lehnt ab, bevor sich etwas ändert, wenn die Datei zu groß wäre, wenn
der Durchlauf keine `tester-tests.json` hat (nichts zu verwerfen), wenn der Plan nicht mehr der freigegebene
ist und wenn eine übergebene Testdatei im Baum nicht mehr ihrem Fingerabdruck entspricht (`MW-TESTER-001`,
die Dateien stehen in der Meldung, eine Ausnahme gibt es nicht): So kann der Entwickler einen geschützten
Test nicht abschwächen und dann zurückweisen. Die alte `tester-tests.json` bleibt als Vergleich liegen;
das nächste angenommene `tests-done` schreibt sie neu, behält dabei die Tests der früheren Runden (mit
dem Fingerabdruck, den sie jetzt haben, damit der Tester einen falsch verstandenen Test korrigieren kann;
eine verschwundene Datei fällt heraus) und fügt die neuen und geänderten hinzu. Nach einer Rückweisung
steht die Implementierung im Baum: Ein vollständig bestandener Testlauf lehnt `tests-done` dann nicht mehr mit
`MW-TESTER-002` ab; eine neue oder geänderte Testdatei braucht der Befehl weiterhin. Der Grund steht als
`noted`-Zeile mit Rolle und Aktion `reject-tests` im Protokoll; der Tester liest ihn mit
`mergewarden timeline` (MCP: `timeline`), und sein Startprompt sagt ihm das. Höchstens zwei Rückweisungen
gehen zurück in die Stufe `tests`: Die dritte eskaliert den Durchlauf mit dem Grund `tests-rejected`, lässt
die Stufe `build` stehen und zählt sich nicht selbst (`test_rejections` bleibt bei zwei). `reopen` senkt
`test_rejections` um eins, ein wieder geöffneter Durchlauf darf also genau einmal noch zurückweisen.

In der Stufe `build` bleiben die Tests des Testers geschützt (`MW-TESTER-001`). Der Entwickler darf Tests
in neuen Dateien anlegen, aber keine Datei aus `tester-tests.json` ändern. `review`, `finish` und die
Prüfung vor dem Pull Request halten den Arbeitsbaum gegen die Datei: Jeder übergebene Test, dessen
Fingerabdruck sich geändert hat oder der verschwunden ist, wird ein Befund der Regel `MW-TESTER-001` mit
dem Pfad als Ort. Der Befund blockiert auch, wenn der Diff die Datei nicht nennt (ein gelöschter Test
hinterlässt dort keine Zeile). Der Weg aus einem falschen Test ist `reject-tests`; stimmt ein Mensch der
Änderung zu, nimmt er sie pro Datei aus:

```bash
mergewarden --role human except --rule MW-TESTER-001 --location tests/parse_rule.rs --reason "mit dem Tester abgestimmt"
```

Ein Projekt, das die Regel in `rules.json` abschaltet (`{"id": "MW-TESTER-001", "enabled": false}`),
bekommt bei `review`, `finish` und dem Tor keinen Befund; diesen Schalter sieht ein Mensch, wenn er über
den Abschluss entscheidet. Mit ausgeschaltetem Tester wird nichts geprüft. Die Ablehnungen von
`tests-done` (`MW-TESTER-002`, `MW-TESTER-003`) und von `reject-tests` (`MW-TESTER-001`) folgen
`rules.json` nicht: Die Datei liegt im Checkout, den der Agent schreibt, und ein Abschalten dort darf die
Tests nicht schwächen lassen.

## Grenzen

- Ein Checkout führt genau einen aktiven Durchlauf; zwei Laufverzeichnisse unter einer
  Wurzel brechen den Zugriff ab.
- MergeWarden ruft kein Modell und kein Netz: Prüfungen sind deterministisch.
- Die Mutationskopie überspringt `.git`, `.mergewarden`, `target`,
  `node_modules`, `dist` und `.venv`; der erste Testlauf darin baut kalt.
- Ein Befund außerhalb der geänderten Dateien blockiert nie; einzige Ausnahme ist ein geänderter Test
  des Testers (`MW-TESTER-001`).
