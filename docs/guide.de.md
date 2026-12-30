# Nutzerhandbuch

> **Deutsch** · [English](guide.md)

> Stand: Version 0.3.2, 2026-12-30

MergeWarden führt einen Durchlauf: ein Ticket, ein Plan, Freigaben, Tests,
Review und ein Protokoll. Der Agent arbeitet, MergeWarden prüft und hält fest,
was passiert ist. Diese Seite beschreibt die Bedienung; die technische Doku steht
in arc42, die Sprachwahl in [Sprache](language.de.md), die
MCP-Werkzeuge in [MCP-Server](mcp.de.md). Wie ein Team
mehrere Tickets zugleich bearbeitet, steht in
Viele Tickets gleichzeitig; eine Empfehlung für ADR-Kennungen gibt
ADR-Benennung.

Auf dieser Seite:

<!-- toc -->
- [Einrichtung](#einrichtung)
  - [Installieren](#installieren)
  - [Aufruf und Durchlauf wählen](#aufruf-und-durchlauf-wählen)
  - [Konfiguration](#konfiguration)
  - [Pipeline-Ergebnis aufnehmen](#pipeline-ergebnis-aufnehmen)
  - [Auf die Pipeline warten](#auf-die-pipeline-warten)
  - [Merge anstoßen](#merge-anstoßen)
  - [Pipeline auf dem Basis-Branch nach dem Merge](#pipeline-auf-dem-basis-branch-nach-dem-merge)
  - [Kosten melden](#kosten-melden)
  - [Projekt einrichten und prüfen](#projekt-einrichten-und-prüfen)
  - [Sandbox einrichten](#sandbox-einrichten)
- [Ein Durchlauf](#ein-durchlauf)
- [Der Durchlauf im Branch](#der-durchlauf-im-branch)
  - [Wiederaufnehmen](#wiederaufnehmen)
  - [Ein Ticket noch einmal](#ein-ticket-noch-einmal)
  - [Statusbericht für Programme](#statusbericht-für-programme)
  - [Einen fertigen Durchlauf wieder öffnen](#einen-fertigen-durchlauf-wieder-öffnen)
  - [Pipelines bei GitLab und GitHub](#pipelines-bei-gitlab-und-github)
  - [Abgleich mit dem Host](#abgleich-mit-dem-host)
  - [Hinweise](#hinweise)
- [Artefakte](#artefakte)
- [Vorab prüfen](#vorab-prüfen)
- [Freigaben](#freigaben)
  - [Ausnahmen und Prüfbefunde](#ausnahmen-und-prüfbefunde)
  - [Planfreigabe und Zurückweisung](#planfreigabe-und-zurückweisung)
  - [Bestätigung vor dem Merge Request](#bestätigung-vor-dem-merge-request)
  - [Frist und Basis-Branch](#frist-und-basis-branch)
  - [Freigabe erneuern](#freigabe-erneuern)
- [Freigaben am Ticket](#freigaben-am-ticket)
  - [Haltepunkt vor dem Merge Request](#haltepunkt-vor-dem-merge-request)
- [Prüfunterlage](#prüfunterlage)
- [Regelentwurf aus einer Rückweisung](#regelentwurf-aus-einer-rückweisung)
- [Code-Freigabe](#code-freigabe)
  - [Freigabe am Host](#freigabe-am-host)
  - [Einstellungen](#einstellungen)
  - [Befehle der Pipeline](#befehle-der-pipeline)
  - [Freigabepflicht aus Regeln](#freigabepflicht-aus-regeln)
  - [Urteil des Prüfers](#urteil-des-prüfers)
  - [Pipeline-Vorlage](#pipeline-vorlage)
- [Kennzeichnung und Geheimnisse](#kennzeichnung-und-geheimnisse)
- [Token für den Push](#token-für-den-push)
- [GitLab](#gitlab)
- [Broker](#broker)
  - [Ohne Terminal laufen](#ohne-terminal-laufen)
  - [Claude Code als Agent](#claude-code-als-agent)
  - [OpenCode als Agent](#opencode-als-agent)
  - [Modell und Aufwand je Rolle](#modell-und-aufwand-je-rolle)
  - [Prompts je Rolle](#prompts-je-rolle)
  - [Rollen der Reihe nach](#rollen-der-reihe-nach)
- [Abhängigkeiten ändern](#abhängigkeiten-ändern)
  - [Ökosysteme einrichten](#ökosysteme-einrichten)
  - [Plan und Befehl](#plan-und-befehl)
  - [Monorepos](#monorepos)
  - [Was MergeWarden prüft](#was-mergewarden-prüft)
  - [Fehlermeldungen](#fehlermeldungen)
  - [Grenzen der Abhängigkeitsänderung](#grenzen-der-abhängigkeitsänderung)
- [Prüfungen](#prüfungen)
  - [Regelkatalog: Basis-Branch oder Arbeitsbaum](#regelkatalog-basis-branch-oder-arbeitsbaum)
  - [Neue Regeln beobachten](#neue-regeln-beobachten)
  - [Befunde nach Ursache](#befunde-nach-ursache)
  - [Befunde der vorigen Runde beantworten](#befunde-der-vorigen-runde-beantworten)
  - [Nachweispflicht](#nachweispflicht)
  - [Tester](#tester)
- [ADRs auf neue Kennungen umstellen](#adrs-auf-neue-kennungen-umstellen)
  - [Was der Befehl vorher prüft](#was-der-befehl-vorher-prüft)
  - [Was umgeschrieben wird](#was-umgeschrieben-wird)
  - [Was stehen bleibt](#was-stehen-bleibt)
  - [Nach der Umstellung](#nach-der-umstellung)
- [Grenzen](#grenzen)
<!-- /toc -->

## Einrichtung

### Installieren

Laden Sie das Archiv des neuesten Releases für Ihr System von der Seite
„Releases“ des Repositorys `mergewarden-releases` herunter. Es heißt
`mergewarden-<version>-<plattform>.tar.gz`; Plattformen sind `linux-x86_64`,
`linux-aarch64` und `macos-aarch64`. Rust oder ein Compiler ist nicht nötig.

```bash
# Archiv, SHA256SUMS und SHA256SUMS.minisig aus dem Release laden. Zuerst die
# Signatur prüfen (Programm minisign), dann die Prüfsumme, bevor etwas ausgeführt wird
# (macOS: shasum -a 256 --check --ignore-missing)
minisign -Vm SHA256SUMS -P RWRnz6Jm5mu5cS8jeIZNnbgoW608gXDYXl1u9mXqdXFhsYJe6AiwYEAc
sha256sum --check --ignore-missing SHA256SUMS

tar -xzf mergewarden-<version>-<plattform>.tar.gz
install -m 755 mergewarden-<version>-<plattform>/mergewarden \
  mergewarden-<version>-<plattform>/mergewarden-mcp ~/.local/bin/

# ~/.local/bin muss im PATH stehen; die Probe zeigt es
mergewarden --lang de status
```

Die Prüfsummen erkennen einen defekten Download, aber keinen Angreifer mit Schreibzugriff auf das Release.
Die Signatur `SHA256SUMS.minisig` schließt die Lücke: Sie gehört zu einem Schlüssel von MergeWarden, den eine
Person verwahrt, und deckt über `SHA256SUMS` beide Programme jedes Archivs ab. `minisign` meldet
`Signature and comment signature verified`, sonst gilt das Release als nicht geprüft. Der öffentliche
Schlüssel steht oben im Befehl, in den `AGENTS`-Dateien und in den Notizen jedes Releases.

### Aufruf und Durchlauf wählen

`mergewarden` ist die Kommandozeile, `mergewarden-mcp` der MCP-Server. Die Probe
läuft in einem Projektverzeichnis; ohne Durchlauf meldet `status`, dass keiner
läuft.

Ein Durchlauf liegt unter `.mergewarden/runs/<ticket>/`. `--state-file` bzw.
`MERGEWARDEN_STATE_FILE` verlegt die Wurzel; weitere Variablen braucht es nicht, solange die Vorgaben passen. `--lang de` und `--lang en` schalten die
Sprache der Texte um, `--role human` ist für Freigaben Pflicht.

Wer mergewarden aus einem anderen Programm startet und vorher geprüft hat, wohin der Worktree gehört,
gibt `--expected-git-dir` (`MERGEWARDEN_EXPECTED_GIT_DIR`) mit: Weicht das gemeinsame Git-Verzeichnis
von Projekt oder Laufwurzel ab oder ist `GIT_DIR` oder `GIT_COMMON_DIR` gesetzt, bricht der Befehl ab.
Geprüft wird beim Start des Prozesses; was danach umgeschrieben wird, bleibt unbemerkt. Der Agent von
`mergewarden agent` erbt die Variable, nicht die Option.

Liegen mehrere Durchläufe im Verzeichnis und nennt der Branch keinen davon, wählt
`--run <Durchlauf>` (oder `MERGEWARDEN_RUN`) einen: den Namen des Laufverzeichnisses
(`gitlab-mergewarden-monitor-3`) oder die Ticket-Referenz (`gitlab:gruppe/projekt#3`,
`7`). Die Wahl gilt für alle Befehle, auch für einen Durchlauf, den der Basis-Branch
schon enthält. Gibt es das Verzeichnis nicht, nennt die Meldung die vorhandenen.

### Konfiguration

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
  "gate": [
    {"name": "ci", "command": ["cargo", "xtask", "ci"]}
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
heißt unbefristet) und `draft_pull_requests`, ob ein Merge Request bzw. Pull Request als Entwurf
entsteht (Vorgabe `false`; GitHub kennt Entwürfe in privaten Repositorys nur mit einem
kostenpflichtigen Plan, ohne einen solchen lässt ein Projekt die Einstellung weg). Gelesen wird die Datei aus dem Branch, den `--base-branch`
bzw. `MERGEWARDEN_BASE_BRANCH` nennt (Vorgabe `main`); `--project` bzw.
`MERGEWARDEN_PROJECT` nennt das Projektverzeichnis (Vorgabe `.`). Die Datei wird beim
Lesen gegen das Schema geprüft; ein unbekannter
Schlüssel oder ein falscher Typ ist ein Fehler mit Ort, kein stiller Vorgabewert.
Fehlt die Datei im Branch, gelten die Vorgaben. Liegt sie dort, lässt sich aber
nicht lesen (fehlendes oder beschädigtes Objekt, ein git, das mitten im Lesen
abbricht, ein Repository, das git ablehnt), ist das ein Fehler, keine Vorgabe
(ADR 261129-180806).

#### Abschnitt adr

`adr` beschreibt, wo die ADRs des Projekts liegen und wie ein neuer benannt wird: `directory`
(Pflicht, relativ zum Projekt, nicht leer, ohne `..`), `format` (Pflicht) und `last_numbered`
(optional, die höchste vergebene laufende Nummer, nur bei `timestamp` und `date-slug` gelesen).
`format` ist `sequence` für eine laufende Nummer, `timestamp` für Datum und Uhrzeit in UTC
(`JJMMTT-HHMMSS`) oder `date-slug` für Datum und Thema (`JJJJ-MM-TT-kurzname`).
Ohne den Abschnitt ändert sich nichts. MergeWarden prüft beim Durchlauf nur den Abschnitt, nicht die
ADRs selbst. Auch [`adr migrate`](#adrs-auf-neue-kennungen-umstellen) liest den Abschnitt, allerdings
aus der Datei im Arbeitsbaum, nicht aus dem Basis-Branch.
Ältere Fassungen lehnen eine Datei mit `adr` ab
(ADR 261210-124703).

#### Abschnitt file_length

`file_length` legt die Grenze für die Länge einer Datei fest (Regel `MW-CODE-QUALITY-002`): `max_lines`
(Vorgabe 1.500, mindestens 1), `exclude` (Glob-Muster der Pfade, die nicht gemessen werden, relativ und ohne `..`)
und `exceptions` (Dateien, die über der Grenze bleiben dürfen, je mit der Länge, über die sie nicht wachsen dürfen).
Die Muster kennen `*`, `**` und `?`, mehr nicht. Das Review prüft nur Dateien, die der Diff anfasst, und zählt jede Zeile. Eine Datei, die sich nicht lesen lässt (zu groß oder fehlende Rechte), ist ein Befund, ebenso ein Pfad, den der Diff nicht als Pfad nennt. Ein Befund blockiert `finish`. Im eigenen
Repository erzwingt `cargo xtask file-length` dasselbe für alle getrackten Textdateien, und die Grenze eines Eintrags sinkt mit
seiner Datei (ADR 261212-215247).

#### Eigene Prüfungen: checks

`checks` beschreibt eigene Prüfungen: `name` (a–z, 0–9, `-`, `_`), `paths` mit
Pfadmustern (`*` je Verzeichnis, `**` über Verzeichnisse), `command` als Liste
aus Programm und Argumenten (`{files}` als eigenes Wort steht für die geänderten
Dateien) und `directory` relativ zur Projektwurzel. Geprüft wird ohne Shell. Eine
Prüfung läuft nur, wenn ein Muster auf eine geänderte Datei passt; ein
Fehlschlag wird zum Befund `MW-CHECK-01` und nennt den Befehl, der ihn wiederholt.
Jeder `name` kommt nur einmal vor und enthält einen Buchstaben. Der Ort des Befunds ist `<erste Datei>:<name>` mit dem Pfad ab der Projektwurzel; ein `except` für eine
Prüfung lässt die Befunde der anderen stehen.

#### Tests und Gate: tests, gate

`tests` nennt die Testbefehle der Teilprojekte: `name`, `paths`, `command` (Programm und
Argumente, ohne Shell), `directory` relativ zur Projektwurzel und `always` (läuft bei jeder
Änderung). `mergewarden test` ohne Befehl wählt die Teile, deren Muster auf eine geänderte Datei
passt, und führt sie nacheinander aus. Alle Teile zusammen bilden einen Testnachweis; ist ein Teil
rot, ist auch der Nachweis rot. Ist für eine geänderte Datei kein Eintrag zuständig, bricht der Aufruf ab;
für ein Teilprojekt ohne Tests legt man deshalb einen Eintrag mit `["true"]` an. Die Befehle liest MergeWarden aus
dem Basis-Branch: Wird die Datei im Branch geändert, ändern sich die Befehle für diesen Durchlauf nicht.
Sobald `tests` konfiguriert ist, wird ein Befehl im Aufruf (`test -- …`) abgelehnt.
`gate` nennt das Test-Gate, die Definition of done des Projekts (zum Beispiel `cargo xtask ci`):
`name`, `command` (Programm und Argumente, ohne Shell) und `directory`, ohne Pfadmuster. Es läuft nie
von selbst: `mergewarden test --gate` führt alle Einträge nacheinander aus, ohne die Tests aus `tests`,
und zählt als ein Testlauf mit denselben Versuchen. Nennt ein Kriterium den Befehl in Backticks,
belegt ein grüner Lauf zum aktuellen Diff dieses Kriterium (siehe [Prüfungen](#prüfungen)). Ohne `gate` lehnt `--gate`
ab; `--gate` zusammen mit einem Befehl ist ein Fehler. Gelesen wird `gate` wie `tests` aus dem Basis-Branch.
`test_timeout_seconds` (60 bis 7200, Vorgabe 900) begrenzt die Laufzeit: Ein Befehl, der zu
lange läuft, wird samt Prozessgruppe beendet; das Ergebnis gilt als nicht bestanden und verbraucht einen Versuch.
Für die Schritte aus `checks`
und `gate` gilt dasselbe Limit je Schritt; ein abgebrochener Schritt ist nicht bestanden.
`test_environment` (`{"allow": ["JAVA_HOME"], "secrets": ["INTERNAL_KEY"]}`) erweitert die
Umgebungsregeln von Testbefehl und Prüfungen: `allow` nennt weitere Variablen, die ein Befehl erbt, `secrets`
weitere Namen, deren Wert nie ankommt und im Bericht als `<REDACTED>` steht. Die Vorgaben gelten weiter: Ein Name
mit Wörtern wie `TOKEN` oder `PASSWORD` bleibt selbst dann draußen, wenn er in `allow` steht; Groß- und Kleinschreibung zählt nicht.
Gelesen wird der Schlüssel wie `tests` aus dem Basis-Branch.

#### Mutationswerkzeuge: mutation_frameworks

`mutation_frameworks` (Liste) nennt die Mutationswerkzeuge des Projekts. Ein Eintrag hat `framework`
(`cargo-mutants`, `stryker` oder `pit`), `command` (Programm und Argumente, keine Shell; Platzhalter `{diff}`,
`{files}`, `{output}` und `{mutant_timeout}`, die Frist je Mutant in ganzen Sekunden, aufgerundet, mindestens 1;
für `cargo-mutants` etwa `--timeout {mutant_timeout}`) und `paths` (Glob-Muster der Dateien, die das Werkzeug abdeckt). Optional sind
`directory` (Vorgabe `.`), `mutant_timeout_seconds` (20), `total_timeout_seconds` (3600), `max_mutants` (500),
`report` (der Berichtspfad im Baum, je Werkzeug vorbelegt) und `source_roots` (Vorgabe `["src/main/java"]`,
für PIT). `directory`, `report` und `source_roots` bleiben im Projekt. Bei einem unbekannten Werkzeug, leerem
`command`, leeren `paths`, `max_mutants` 0 oder einer Frist von 0 schlägt das Laden fehl. Das gilt auch für ein
Muster in `paths`, das nie passen kann (geschweifte Klammern wie `*.{ts,tsx}`, ein führendes `/`, `./` oder `!`,
ein `..`): Je Endung steht ein eigener Eintrag. Ein Tippfehler im Platzhalter (`{file}`) wird ebenfalls abgelehnt;
Argumente mit Leerzeichen und `${name}` bleiben unberührt. Gelesen wird der Schlüssel wie
`tests` aus dem Basis-Branch. Der Befehl läuft in `directory`; `report`, `source_roots`, die Dateinamen von
`{files}` und die Pfade im Bericht gelten relativ zu diesem Verzeichnis (eine geänderte Datei außerhalb davon
löst keinen Start des Werkzeugs aus). `{files}` als eigenes Argument wird zu einem Argument je Datei; steht es in einem
längeren Argument (`--mutate={files}`), werden die Dateien mit Komma verbunden; ein Dateiname mit Komma wird dann abgelehnt. `max_mutants` begrenzt, wie viele
Mutanten des Berichts ins Ergebnis kommen: Das Werkzeug testet alle, danach wird die Liste gekürzt. Überlebende
fallen zuletzt heraus, denn sie zeigen Lücken der Tests; bei gleichem Ausgang entscheidet die Reihenfolge nach Datei und
Zeile. Ausgabe und Protokoll nennen, wie viele Mutanten fehlen. Fehlt einem Kriterium dadurch der gefangene Mutant,
hilft ein höherer Wert. Die Kopie des
Baums lässt `.git`, `target`, `node_modules`, `dist` und `.venv` weg; ein Werkzeug, das Pakete braucht (Stryker),
braucht sie in der Kopie (Issue #136).
Beispiele für `command`: `["cargo", "mutants", "--in-diff", "{diff}", "--output", "{output}", "--timeout", "{mutant_timeout}"]` für cargo-mutants (Bericht `{output}/mutants.out/outcomes.json`), `["mvn", "test-compile", "org.pitest:pitest-maven:mutationCoverage", "-DtargetClasses=com.example.*", "-DoutputFormats=XML", "-DtimestampedReports=false"]` für PIT
(der Bericht `target/pit-reports/mutations.xml` nennt Klasse und Datei; der Pfad entsteht aus `source_roots`; gibt es eine geänderte Datei mit gleichem Pfad auch unter einer anderen Wurzel, bricht der Lauf ab, weil PIT die beiden nicht unterscheidet; dann bekommt jede Wurzel einen eigenen Eintrag) und
`["npx", "stryker", "run", "--reporters", "json", "--mutate={files}"]` für Stryker (Bericht `reports/mutation/mutation.json`; `--mutate` nimmt eine Liste mit Komma, daher die Form mit `=`).

#### Versuche und Umgebungsfehler

`max_test_attempts` (Vorgabe 5) sperrt `test` nach so vielen fehlgeschlagenen Testläufen, bis
`rework` den Durchlauf zurück in die Planung führt
(ADR 261117-115026, Nachtrag 2026-12-01). Der rote Lauf, den `tests-done` der
Tester-Stufe verlangt und annimmt, verbraucht keinen Versuch. Ein Befehl, der mit 126 oder 127 endet
oder dessen Rückgabecode und Ausgabe zu einem Eintrag aus `environment_failures` passen
(`[{"exit_code": 1, "pattern": "Cannot find module"}]`), konnte nicht laufen. Das ist kein
Testergebnis: MergeWarden schreibt keine `tests.json`, nennt Teil, Befehl und Ursache und zählt
keinen Versuch. Nach `max_test_attempts` solchen Läufen in Folge sperrt `test` trotzdem, bis ein
Mensch eingreift. Ist dennoch ein Lauf an der Umgebung gescheitert, setzt eine Person den Zähler mit
`mergewarden --role human reset-tests --reason <Text>` in der Umsetzung zurück; der Grund steht im
Protokoll (ADR 261208-230026). Hat das Projekt `tests` konfiguriert,
nehmen `skeleton-done` und `tests-done` nur noch einen dieser Befehle an.

#### Arbeitsbaum vorbereiten: setup

Abhängigkeiten, die ein frischer Arbeitsbaum nicht mitbringt (`node_modules`, eine virtuelle
Python-Umgebung), bereitet `setup` vor
(`[{"directory": "frontend", "command": ["npm", "ci"], "paths": ["node_modules"]}]`). MergeWarden
führt die Schritte selbst aus, in der Reihenfolge der Liste, ohne Shell und mit Argumentvektor,
bevor `test` seine Befehle startet; der Agent braucht dafür keinen freien Zugriff auf `npm`. Der Befehl kommt aus
der Konfiguration des Basis-Branches, nie aus dem Diff des Durchlaufs. `directory` (Vorgabe `.`)
ist relativ zum Projekt. `paths` nennt, was der Schritt hinterlässt, relativ zu `directory`: Sind
alle vorhanden, gilt der Schritt als erfüllt und läuft nicht erneut; ohne `paths` läuft er bei
jedem Aufruf. Scheitert ein Schritt oder überschreitet er `test_timeout_seconds`, ist das ein
Umgebungsfehler wie oben: keine `tests.json`, kein Versuch, die Meldung nennt Befehl, Rückgabecode
und die Ausgabe. `check` und `mutate` führen diese Vorbereitung noch nicht aus.

#### Abhängigkeiten: dependencies

`dependencies` nennt die Ökosysteme, deren Abhängigkeiten `deps` nach der Planfreigabe ändern darf; siehe
[Abhängigkeiten ändern](#abhängigkeiten-ändern).

### Pipeline-Ergebnis aufnehmen

`mergewarden pipeline-ingest` (MCP: `pipeline_ingest`) nimmt das Ergebnis der Pipeline-Prüfung des Code-Commits in
den Durchlauf auf, in der Umsetzung und im Merge Request, in der Rolle Entwickler oder Mensch. Ohne blockierenden Befund
passiert nichts. Läuft die Pipeline noch, sagt der Befehl das; ist sie gescheitert oder unbekannt und hat nichts
geschrieben, endet er mit Exit-Code 4. Ein geschlossener, nicht gemergter Pull Request eskaliert den Durchlauf.
Gibt es Befunde, entscheidet `pipeline_findings` in `.mergewarden/config.json`. Bei `rework` (Standard) schickt
MergeWarden den Durchlauf selbst zurück: als Rückfrage, wenn es nur um nicht prüfbare Kriterien geht; in die
Umsetzung, wenn es nur um Kriterien geht und mindestens eines unerfüllt ist; sonst in die Planung. Bei
`hold` behält MergeWarden das Ergebnis, `status` nennt es, und erst `rework` nimmt es zu den lokalen Befunden hinzu
(ADR 261209-110407). Unter dem Broker meldet der Befehl bis auf Weiteres
„kein Ergebnis“.

Liegt kein Ergebnis vor und läuft die Pipeline nicht mehr (gescheitert, unbekannt oder grün), zählt der Befehl jeden Aufruf zum selben
Code-Commit; nach `max_reworks` Beobachtungen eskaliert der Durchlauf in seiner Phase (`pipeline-failed`). Steht eine Zeichenfolge
aus `pipeline_environment_failures` (Liste in `.mergewarden/config.json`, Standard leer) im Log-Auszug, gilt der
Fehlschlag als Fehler der Umgebung. Er wird dann in einer eigenen Reihe gezählt (`pipeline-environment`) und verbraucht keinen Rücksprung. GitLab liefert den Auszug bisher nicht; dort zählt jeder Fehlschlag als Fehler des Codes. Ohne
Code-Commit endet der Befehl mit Exit-Code 5. `status` nennt ein unlesbares `pipeline-result.json` als Zeile.

### Auf die Pipeline warten

`mergewarden pipeline-ingest --wait` liest die Pipeline im Abstand `interval_seconds` und wartet, solange sie läuft;
danach verhält es sich wie ohne das Flag. Intervall und Zeitlimit stehen in `pipeline_polling` in
`.mergewarden/config.json` (`interval_seconds`, Standard 60; `timeout_minutes`, Standard 60). Läuft die Pipeline nach
dem Zeitlimit noch, endet der Befehl mit Exit-Code 6 und ändert den Durchlauf nicht.

Jeder kann das Warten von außen beenden: mit Strg-C oder `kill` (das Warten schreibt bis zum Ende nichts) oder mit
`mergewarden pipeline-ingest --cancel-wait` für denselben Durchlauf. Dieser Befehl legt die flüchtige Datei `wait.cancel` im
Laufverzeichnis an; das wartende `--wait` sieht sie binnen einer Sekunde, endet mit Exit-Code 7 und räumt sie auf.
So kann auch der Monitor ein Warten beenden. Der Zustand der Pipeline steht als Zeile `pipeline.state` (`<Commit>
<Zustand>`) im Protokoll des Durchlaufs, allerdings nur, wenn er sich ändert. Das MCP-Werkzeug `pipeline_ingest` wartet mit dem Parameter `wait`; es endet auch, wenn der Client die
Anfrage abbricht (ADR 261213-142617).

### Merge anstoßen

`mergewarden --role human merge` (MCP: `merge`) lässt den Host den Merge Request eines abgenommenen Durchlaufs (nach
`finish`) mergen. Das darf nur die Rolle `human`; ein Agent kann es auch über den Broker nicht. Der Merge verlangt eine
grüne Pipeline des Kopfes und einen Diff, den Tests und Review noch abdecken. MergeWarden schickt den Kopf als `sha` mit;
hat er sich geändert, wird der Merge abgelehnt. Wie `finish` vergleicht er den geprüften Diff mit dem Code am Kopf des
Merge Requests: Wer nach `open-mr` noch etwas ändert, ruft `open-mr` erneut auf, sonst lehnen beide ab. `finish`
hält außerdem den Code-Commit fest; steht beim Merge ein anderer am Kopf, etwa nach einem Rebase bei gleichem Diff,
lehnt `merge` ab. Dann folgen `reopen`, `open-mr` und `finish` neu. Bei einem früher abgenommenen Durchlauf warnt
`merge`, dass es nichts vergleichen konnte. Er nutzt ein eigenes Token je Host, getrennt vom Token zum Lesen und
Veröffentlichen: `MERGEWARDEN_GITHUB_MERGE_TOKEN` geht nur an github.com, `MERGEWARDEN_GITLAB_MERGE_TOKEN` nur an den
GitLab-Host aus `MERGEWARDEN_GITLAB_API` (ohne Angabe gitlab.com). Das frühere `MERGEWARDEN_MERGE_TOKEN` wird nicht mehr
gelesen. Die Umgebung eines Agenten enthält keines davon. Wer mergewarden-monitor nutzt, aktualisiert ihn vorher, sonst
reicht er die neuen Variablen an jede Instanz weiter. Eine Wiederholung nach dem Merge ändert nichts.
`merge` nimmt nur den Merge Request des Durchlaufs (gleiche Nummer) in den Basis-Branch. Ist ein anderer des Branches
offen oder gemergt, lehnt es ab und nennt ihn; schließe einen fremden offenen oder ändere sein Ziel.

Unmittelbar vor dem Merge fragt `merge` den Host nach dem Basis-Branch und warnt, wenn dem Branch neuere Commits davon
fehlen oder dessen Pipeline rot ist. Die Warnung hält den Merge nicht auf; sie erscheint mit dem Ergebnis und sagt, worauf
danach zu achten ist. Antwortet der Host nicht, etwa weil dem Merge-Token ein Leserecht fehlt, steht auch das da. Eine
noch laufende Pipeline ist keine Warnung. Verhindern kann einen Merge ohne aktuellen Stand nur der Host, siehe
Viele Tickets gleichzeitig. Mit
`--wait-main` folgt `main-pipeline --wait`. Auto-Merge ist nicht enthalten
(ADR 261213-205213).

### Pipeline auf dem Basis-Branch nach dem Merge

`mergewarden main-pipeline` liest die Pipeline des Commits, den der Merge auf dem Basis-Branch erzeugt hat, und hält ihren
Zustand als Zeile `main-pipeline.state` im Protokoll fest (nur bei einer Änderung). Es zählt nur der Merge Request des
Durchlaufs (gleiche Nummer) in den Basis-Branch; andere desselben Branches bleiben unbeachtet. Hat eine Person ihn von
Hand geöffnet, zählt der neueste Merge in den Basis-Branch seit dem Start des Durchlaufs. `--wait` wartet wie
`pipeline-ingest --wait` (`pipeline_polling`; Exit-Code 6 bei Zeitlimit, 7 bei Abbruch), `--cancel-wait` beendet ein
Warten. Das Laufverzeichnis liegt nach dem Merge im Basis-Branch; dann braucht der Befehl `--run <Verzeichnis oder
Ticket>`. Ein Durchlauf gilt erst als erledigt, wenn diese Pipeline grün ist; `status` nennt sonst „gemergt, aber nicht
erledigt“. Ist sie rot, schreibt MergeWarden einmal `main-pipeline.red`, ergänzt den Statuskommentar des Tickets und
endet mit Exit-Code 8. Es macht nie von selbst einen Revert und setzt nie von selbst einen neuen Durchlauf auf; das
entscheidet ein Mensch. `start` warnt bei rotem Basis-Branch (Commit und Zeitpunkt) und startet trotzdem
(ADR 261213-185726).

### Kosten melden

`mergewarden report-budget --phase <Phase> --usd <Betrag>` (MCP: `report_budget`) nimmt die Selbstauskunft eines
Agenten über den bisherigen Verbrauch einer Phase auf (`planning`, `implementation`, `merge-request`); je Phase zählt
der Höchstwert. Liegt die Summe über `run_budget_usd` (Standard 5,0, in `.mergewarden/config.json`), eskaliert der Durchlauf
(`budget-exceeded`); ab 80 Prozent der Obergrenze enthält die Antwort eine Warnung
(ADR 261209-121950).

### Projekt einrichten und prüfen

```bash
mergewarden --role human init
git add .mergewarden .claude/settings.json opencode.json && git commit -m "mergewarden: Projekt einrichten"
mergewarden --role human doctor
```

`init` legt `.mergewarden/config.json` (mit `$schema` und den Vorgaben), die Vorlage der Freigaberegeln
`.mergewarden/approval-rules.md` und die drei Labels am Host an (`plan-approved`, `merge-ready`,
`approval-required` oder die Namen, die die Konfiguration nennt). Dazu schreibt `init` den Schutz für jeden bekannten Agenten-Harness: `.claude/settings.json` für Claude Code und
`opencode.json` für OpenCode, beide mit Verboten für `WebFetch`/`webfetch`, `WebSearch`/`websearch` (bei OpenCode auch `browser`) und das Lesen von
`.env`, `.env.*` sowie von Dateien mit `token` oder `credential` im Namen. `mergewarden agent --harness claude-code` liest `.claude/settings.json` nicht, sondern übergibt denselben Schutz selbst (ADR 261212-123402); die Datei gilt für Claude Code außerhalb davon. `mergewarden init --harness opencode`
(möglich sind `claude-code` und `opencode`, mehrere Namen durch Komma getrennt) schreibt nur den Schutz der genannten Harnesse; bei einem unbekannten oder leeren Namen bricht der Befehl ab,
bevor eine Datei entsteht (dann fügt `git add` nur die Dateien hinzu, die `init` nennt); die Vorlage der Regeln hat dafür die Pfadregel `APPROVAL-06` für die
Dateien, die einem Agenten Werkzeuge oder Rechte geben. Passen Sie beide Schutzdateien an Ihr Projekt an: Die Verbote sind eine Grundlage, kein Siegel. `Bash` bleibt erlaubt (`cat .env`, `curl`), `.env` ist nur für das Wurzelverzeichnis eingetragen, und die Namensmuster `token` und `credential` verbergen auch Quelldateien wie `token.rs`. Bei OpenCode gilt dasselbe (`bash` bleibt offen), und `grep`, `glob` und `list` sind eigene Berechtigungen, die die `read`-Muster nicht erfassen: Das Werkzeug `grep` kann den Inhalt einer `.env` womöglich zeigen. Bei OpenCode gewinnt die letzte passende Regel; deshalb steht `*: allow` vor den Verboten. `*.env` trifft auch `production.env` und Unterpfade, `*.env.*` verbietet auch `.env.example`. Eine `opencode.jsonc` neben der Datei führt OpenCode selbst mit ihr zusammen; `init` liest sie nicht. Eine Datei, die es schon gibt, bleibt
unberührt (ein Verzeichnis oder ein hängender Symlink an ihrem Platz ist ein Fehler; `init` versucht, jeden Schutz anzulegen, und nennt jeden Fehler, auch wenn ein Hindernis bei `.claude` liegt). Vorhandene Labels bleiben ebenfalls unverändert; ein zweiter Aufruf ändert nichts. Lässt sich der Host nicht
abfragen (kein `origin`, kein Zugang), entstehen die Dateien trotzdem, und die Ausgabe nennt, warum
die Labels fehlen. Die Testbefehle stehen unter `tests` in der Konfiguration (`mergewarden test` ohne
Befehl); ein Projekt ohne `tests` übergibt sie bei jedem Aufruf mit
`mergewarden test -- <Programm> <Argumente>`. Konfiguration und Regeln liest MergeWarden aus dem
Basis-Branch; die Dateien müssen dort stehen, bevor sie gelten.

`doctor` ändert nichts. Der Befehl prüft die folgenden Fragen und nennt zu jeder Antwort die Abhilfe, wenn etwas fehlt:

- Lädt die Konfiguration gegen das Schema?
- Laden die Freigaberegeln und das Regelverzeichnis?
- Unterscheiden sich Plan-Label und Merge-Label?
- Führt die CI Prüfungen aus (`.gitlab-ci.yml`, `.github/workflows/*.yml`), die unter `tests` fehlen? Das ist
  eine Heuristik: `doctor` liest die Dateien zeilenweise (`script:`, `run:`) und kennt nur bekannte
  Prüfwerkzeuge (`cargo fmt|clippy|test|nextest`, `npm test` und `npm run lint|format|typecheck`,
  `npx eslint|prettier|tsc`, `eslint`, `prettier`, `ruff`, `flake8`, `mypy`, `pytest`, `go vet|test`,
  `mvn test|verify`, `gradle test|check`). Ein Skript, das die Prüfung verpackt, ein `include:` und eine
  Matrix sieht `doctor` nicht und meldet dann nichts dazu. Ein Testbefehl, der selbst ein Skript ist, deckt keine Zeile der CI ab; die Zeilen erscheinen dann als Mangel.
- Ist der Host erreichbar und nimmt er den Zugang an (`GITHUB_TOKEN`, `GITLAB_TOKEN`, auch
  `MERGEWARDEN_GITHUB_TOKEN` und `MERGEWARDEN_GITLAB_TOKEN`)?
- Darf der Zugang schreiben (GitHub `push`, GitLab ab Developer)?
- Ist der Basis-Branch geschützt?
- Verfallen Freigaben bei neuen Commits?
- Mergt der Host nur einen Branch, der den aktuellen Stand des Basis-Branches enthält? Ein Nein ist ein Hinweis, kein
  Mangel.
- Gibt es die drei Labels am Host?
- Mit eingetragenem `sandbox.image` oder `sandbox.images`: Kann der Rechner die [Sandbox](sandbox.de.md) starten, ist jedes
  Image geladen, und ist die Anmeldung dafür gesetzt? Nennt das Projekt kein Image und schaltet es die Sandbox nicht ab,
  ist das ein Hinweis.

Eine Frage, die der Host nicht beantwortet (etwa ohne Administrationsrecht), erscheint als „nicht geprüft“ und
ist kein Mangel. Bei einem Mangel endet `doctor` mit Exit-Code 1. Der Zugang erscheint nie in der Ausgabe.
Beide Befehle sind Sache einer Person (`--role human`); der MCP-Server bietet sie als `init` und `doctor`
an (ADR 261130-140218).

### Sandbox einrichten

`mergewarden agent --harness …` startet den Agenten in der [Sandbox](sandbox.de.md). Dafür richtet eine Person ihren Rechner einmal ein. Das geht unter Linux mit
KVM, wenn Ihr Benutzer `/dev/kvm` lesen und schreiben darf, und auf einem Mac mit Apple-Prozessor. Der Bau braucht rund
1,2 GB freien Platz und dazu den für das fertige Image. Den Befehl gibt es ab Version 0.3.0.

Hat das Projekt schon ein `sandbox.image` aus einer Registry, rufen Sie `sandbox-setup --image` mit diesem Wert auf und
ändern die Konfiguration nicht; sonst startet die Sandbox bei den anderen nicht mehr. Steht dort ein Name ohne Registry,
bitten Sie die Person, die das Image gebaut hat, es in eine Registry zu legen, und überschreiben die Zeile nicht.

Steht dort noch nichts, bauen Sie das Image. Das gilt auch, wenn Sie allein am Projekt arbeiten; nehmen Sie dann dasselbe
`--script` wie zuvor und ersetzen Sie die Zeile:

```bash
mergewarden sandbox-setup
```

Er lädt und prüft `msb`, baut das Image und gibt die Zeile für `sandbox.image` aus. Die Zeile tragen Sie selbst in
`.mergewarden/config.json` auf dem Basis-Branch ein. `--script <Datei>` installiert beim Bau Werkzeuge des Projekts.
`--image <Name>@sha256:<Prüfsumme>` holt stattdessen ein fertiges Image aus einer Registry.

Setzen Sie danach `CLAUDE_CODE_OAUTH_TOKEN` mit dem Token aus `claude setup-token` oder `ANTHROPIC_API_KEY`. Der Login aus
`claude auth login` gilt in der Sandbox nicht. `mergewarden --role human doctor` prüft Rechner, Image und Anmeldung.

Für OpenCode rufen Sie `sandbox-setup --harness opencode` auf, tragen die Zeile unter `sandbox.images.opencode` ein und
setzen den Schlüssel des Anbieters ([Sandbox, OpenCode](sandbox.de.md#opencode)).

Ein Agent, den MergeWarden gestartet hat, kann `sandbox-setup` nicht ausführen. Einzelheiten, private Registrys und der
Weg für Teams stehen unter [Sandbox](sandbox.de.md#einrichten).

## Ein Durchlauf

```bash
mergewarden start 42
mergewarden status
```

Eine bloße Zahl wie `42` ist ein lokales Ticket, auch in einem Repository mit Host-Origin. Ein Issue
eines Hosts geben Sie in dessen Schreibweise an: `github:<owner>/<repo>#42` für GitHub,
`gitlab:<host>/<projekt>#42` für GitLab. Geben Sie in einem Repository mit bekanntem Host-Origin
eine bloße Zahl an, schreibt `start` einen Hinweis mit der passenden Schreibweise nach stderr und startet
trotzdem das lokale Ticket. Ohne Host-Origin bleibt es still.

Ein Ticket des Clara-Boards im Repository startet mit `mergewarden start clara:CLARA-3`
(ohne Projekt, ohne Host). MergeWarden liest `.clara/tickets/CLARA-3.md` am Basis-Branch, nie
im Arbeitsbaum, übernimmt Titel, Text vor der ersten Überschrift und die Abnahmekriterien
unter „Acceptance“, „Criteria“ oder „Acceptance criteria“ und lehnt ein Board mit anderer
Formatversion als 1 ab; `status: done` gilt als geschlossen
(ADR 261206-174807).

Phasen: `Planning`, `Implementation`, `MergeRequest`, `Done`, `Escalated`,
`Aborted`. `start` legt das Laufverzeichnis an; ein zweiter Start neben einem
belegten Durchlauf ist ein Fehler. Nacharbeit (`rework`) zählt gegen das Budget und
eskaliert darüber; der letzte Nacharbeitsgrund steht in `run.json`, in der Planungsphase in der Ausgabe von
`status` und als Grund des angenommenen `rework` in `log.jsonl` und `timeline`. `reopen` gibt einem eskalierten Durchlauf genau einen weiteren Zyklus und öffnet auch einen fertigen, der noch nicht gemergt ist (siehe unten). `answer` nimmt die
Antwort eines Menschen auf und setzt die Planung mit frischem Zähler fort. Belegt
der Diff ein Abnahmekriterium weder noch widerlegt er es, folgt keine Nacharbeit: Der
Durchlauf eskaliert mit dem Grund `question`, und die Antwort nennt die fehlende
Tatsache. Was der Durchlauf
wann getan hat, steht in `log.jsonl`, der Zustand in `run.json`;
`mergewarden timeline` gibt das Protokoll als Zeitleiste aus, `mergewarden
metrics` zählt die Durchläufe des Projekts: Nacharbeiten, Dauer je Phase und Median;
`mergewarden audit` listet die Entscheidungen aller Durchläufe und wie sie ausgingen;
`mergewarden classes` zeigt die Regeln, die in mehreren Durchläufen wiederkamen, mit
ihrer Durchsetzung, und die längste Kette je Aufgabe; `mergewarden drift`
vergleicht jede Planfreigabe mit dem heutigen Stand der Basis.
`mergewarden open-mr` committet den Code, pusht und öffnet oder
aktualisiert den Merge Request bei GitHub (Token aus `GITHUB_TOKEN` oder
`MERGEWARDEN_GITHUB_TOKEN`); eine Datei außerhalb des Diffs, die nicht zum
aktuellen Durchlauf gehört, hält den Befehl an. Vorab nennt `mergewarden status` in der Umsetzung, was für
`open-mr` noch fehlt: Planfreigabe, Regelauswertung, Review und Abnahme auf dem aktuellen Diff, der freigegebene Plan,
unveränderte Regeln der Basis, blockierende Befunde und, bei einem Haltepunkt, die Bestätigung. Bei jedem Punkt steht die Rolle, die ihn liefert. Fehlt nichts, steht dort „Bereit“. Wie der Branch entsteht, steht
unter [Der Durchlauf im Branch](#der-durchlauf-im-branch). `mergewarden close` löscht den Branch eines fertigen Durchlaufs,
lokal und beim Host; das Laufverzeichnis bleibt als Beleg erhalten. Hat der Merge den Branch schon gelöscht,
gelingt `close` trotzdem und sagt, wo der Branch fehlte. Ist der Branch noch ausgecheckt, bricht `close` ab und
nennt den Befehl für den Wechsel auf den Basis-Branch. Ein Agent löscht den Branch beim Host erst, wenn der Host
seinen Merge Request als gemergt meldet und der Branch noch dort steht, wo er gemergt wurde; sonst verweigert der Broker das Löschen, und eine Person schließt den Durchlauf
(ADR 261209-061215). `mergewarden abort` schließt einen offenen Merge
Request nicht; die Ausgabe nennt ihn, damit Sie ihn am Host schließen können. Ein abgebrochener Durchlauf
blockiert `mergewarden start` nicht: `start` eröffnet danach einen neuen Durchlauf mit der nächsten
Durchlaufnummer und liest das Ticket neu; das Verzeichnis des abgebrochenen Durchlaufs bleibt unverändert.
`mergewarden discuss` legt für jeden blockierenden Befund einen
Diskussions-Thread am Pull Request an (Rolle `reviewer` oder `human`); `mergewarden finish` verweigert den
Abschluss, solange ein Thread offen ist oder der Zielbranch ungeschützt ist.
In einem GitLab-Projekt wird die Laufzeit beim Abschluss als Time Spent gebucht. Ein
Ticket auf einem Host trägt genau einen Statuskommentar, den jeder Phasenwechsel
überschreibt (ADR 261119-152933).
`mergewarden pipeline prepare --criteria <pfad>` liest die Abnahmekriterien aus
dem geprüften Stand, nicht aus dem Arbeitsbaum, und schreibt die mechanischen
Prüfschritte der Basis-Branch-Konfiguration nach `steps.json`. Der CI-Job
führt sie aus und legt je Schritt `{"name", "command", "rc"}` in
`check-steps.json` ab; `pipeline evaluate` macht aus einem fehlgeschlagenen
Schritt und aus einem Schritt ohne Ergebnis einen blockierenden Befund
`MW-CHECK-01` (ADR 261118-232519).
`mergewarden export [--redacted] [--out datei]` schreibt den Durchlauf als `tar.gz`
mit Zustand, Protokoll und Artefakten; `--redacted` ersetzt absolute Pfade und
kürzt lange Ausgaben.

## Der Durchlauf im Branch

Liegt die Laufwurzel (Standard `.mergewarden/runs`) in einem Git-Arbeitsbaum, sichert MergeWarden den
Durchlauf in Git (ADR 261207-115121). `start` legt den Branch
`mergewarden/<Laufverzeichnis>` vom neuesten Stand der Basis an (`origin/<Basis>`, sonst `<Basis>`) und
wechselt auf ihn. Nach jedem Befehl, der den Zustand ändert, committet MergeWarden die Laufakte dorthin: nur
Dateien mit festen Namen im Laufverzeichnis wie `run.json`, `log.jsonl`, `plan.md` oder `findings.json`. Eine
Person pusht den Commit gleich, ein Agent über seinen Broker. Ein Agent ohne Broker committet nur; der nächste
Push nimmt den Commit mit. Ohne `origin` bleibt der Commit lokal. MergeWarden pusht und holt nur über https und
ssh: Ist `origin` ein lokaler Pfad, `file://` oder `ext::`, würden Programme jenes Repositorys unter Ihrem
Konto laufen. Deshalb bleibt der Commit auch dann lokal, und die Ausgabe warnt, bis `origin` auf eine https- oder
ssh-Adresse zeigt. Ein gescheiterter Commit oder Push bricht den Befehl nicht ab, die Ausgabe warnt.

```bash
mergewarden start 42                 # legt mergewarden/local-42 an und committet
mergewarden --role human approve-plan  # committet und pusht den neuen Stand
mergewarden open-mr                  # Code-Commit mit den Pfaden des Diffs, dann Merge Request
mergewarden --role human finish      # erst finish ...
# ... dann am Host mergen
```

Liegt die Laufwurzel außerhalb des Baums oder gibt es kein Git, läuft alles lokal wie früher, und `start` sagt
das in einer Zeile.

**Vor dem Start.** `start` lehnt ab, wenn es den Branch schon gibt (lokal oder am `origin`), und nennt
`mergewarden resume <Ticket>`. Ebenso lehnt `start` einen Baum mit Änderungen außerhalb der Laufwurzel ab:
Committen oder verwerfen Sie diese, und starten Sie dann neu. Ein Arbeitsbaum hat einen `HEAD` und damit einen aktuellen
Durchlauf. Wer zwei Tickets zugleich bearbeitet, legt für das zweite einen eigenen Worktree an
(`git worktree add`).

**Aktueller Durchlauf und Nachweise.** Nach dem Merge liegt die Laufakte in `main`. Aktuell ist nur der
Durchlauf, dessen Verzeichnis noch nicht im Basis-Branch liegt; alle anderen sind Nachweise, die `metrics`,
`audit` und `classes` mitzählen. Auf `main` nach dem Merge ist `start` also wieder frei.
Als Basis-Branch zählt `origin/<Basis>`; die lokale Basis zählt nur, wenn es diesen nicht gibt. Wer von einem anderen Remote holt, hat unter `origin`
einen veralteten Stand: `start` nennt dann den Durchlauf, der im Weg steht, und `git fetch origin`. Die lokale Basis
liest MergeWarden nicht zusätzlich, sonst könnte ein Commit darauf einen laufenden Durchlauf ausblenden.

**Erst `finish`, dann mergen.** `finish` committet und pusht den Endstand `Done`, damit er mit dem Merge in
`main` landet. Wer zuerst mergt, kann `finish` trotzdem aufrufen (ADR 261201-194503). Dann committet MergeWarden den
Endstand nur lokal, pusht nicht (der Branch ist gemergt und vielleicht gelöscht) und warnt; in `main` steht der
Durchlauf dann in der Phase `MergeRequest`. Dort fehlt alles, was seit dem letzten Push protokolliert wurde, auch
erteilte Ausnahmen. Zum Nachreichen bringt eine Person das Laufverzeichnis aus dem genannten Commit in einem
eigenen Merge Request in den Basis-Branch.

**`open-mr`.** In einem gesicherten Durchlauf legt `open-mr` keinen Branch an. Es verlangt, dass der Branch des
Durchlaufs ausgecheckt ist, und committet nur die Pfade aus dem Diff, nie die Laufakte und nie `git add --all`. Die Laufakte committet es
davor in einem eigenen Commit, sobald die Prüfungen den Merge Request durchlassen. Der Push nimmt ihn mit:
Was bis dahin protokolliert ist, auch Ausnahmen, erreicht den Merge Request.

### Wiederaufnehmen

Liegt der Durchlauf im Baum, stellt `mergewarden resume` seinen Branch wieder her und meldet, wo er steht. Auf
einem anderen Gerät oder nach dem Wechsel auf `main` liegt er nicht im Baum; dann holt
`mergewarden resume <Ticket>` ihn aus seinem Branch: den lokalen Branch, sonst einen neuen, ohne Tracking, vom Stand auf
`origin`. Vorher muss der Baum außerhalb der Laufwurzel sauber sein. Fehlen sowohl Ticket als auch Durchlauf, nennt die
Fehlermeldung das fehlende Argument; ein anderes Ticket als das des aktuellen Durchlaufs wird abgelehnt.

```bash
mergewarden resume gitlab:gitlab.example.com/gruppe/projekt#42
```

**Migration.** Ein Durchlauf aus der Zeit vor dieser Fassung liegt meist unversioniert auf `main`. Er bleibt aktuell und
funktioniert, aber MergeWarden committet nichts, solange er keinen Branch hat, und sagt das bei jeder
Zustandsänderung. `mergewarden resume` legt einmalig den Branch am aktuellen Stand an (der Arbeitsbaum zieht
mit), committet die Laufakte und pusht. `open-mr` verlangt den Branch und verweist auf `resume`. Liegen alte,
abgeschlossene Laufverzeichnisse unversioniert unter der Wurzel, zählen sie als weitere Durchläufe. Archivieren Sie sie mit
`mergewarden export` und entfernen Sie sie dann.

### Ein Ticket noch einmal

Liegt die Laufakte eines Tickets schon im Basis-Branch, startet `start` es noch einmal mit laufender Nummer:
Verzeichnis und Branch bekommen `--<n>` angehängt, ab 2 (`local-7--2`, `mergewarden/local-7--2`). Die Anzeige
des Tickets bleibt `local:7`. `resume <Ticket>` nimmt die höchste Nummer, deren Branch es gibt und deren
Verzeichnis nicht im Basis-Branch liegt.

### Statusbericht für Programme

`mergewarden status --json` und `mergewarden resume --json` geben statt des Textes ein JSON-Dokument aus, das ein
Programm (etwa der mergewarden-monitor) ohne eigenes Fachwissen anzeigen kann. Es enthält nur Codes und Werte, keinen
Satz; `--lang` ändert es nicht (ADR 261214-113222). Für regelmäßiges Abfragen taugt
`status --json`: Es liest nur und hängt dem Protokoll nichts an. Die Schlüssel stehen alphabetisch.

```json
{"format":2,"next_step":"approve-plan","phase":"planning","phases":[{"duration_seconds":0,"phase":"planning","state":"current","waiting_seconds":0},{"duration_seconds":0,"phase":"implementation","state":"upcoming","waiting_seconds":0},{"duration_seconds":0,"phase":"merge-request","state":"upcoming","waiting_seconds":0},{"duration_seconds":0,"phase":"done","state":"upcoming","waiting_seconds":0}],"steps":[{"action":"start","actor":"developer","at":1794936000000,"outcome":{"kind":"accepted","phase":"planning","reason":null}}],"waiting_for":{"actor":"human","kind":"plan","since":1794936000000,"stage":null}}
```

- `format` ist die Version des Dokuments (2), getrennt vom Format der Laufakte; ein Feld, das seine Bedeutung ändert,
  erhöht sie, ein neues Feld nicht.
- `phases` ist die Kette `planning`, `implementation`, `merge-request`, `done` mit `state` `done`, `current` oder
  `upcoming`, dazu `duration_seconds` und `waiting_seconds` je Phase (ohne die offene Spanne der laufenden Phase). Bei
  einem eskalierten oder abgebrochenen Durchlauf kommt `escalated` oder `aborted` als `current` hinzu; in der Kette gelten dann alle Phasen bis
  einschließlich der am weitesten erreichten als `done`, denn der Durchlauf hat dort Zeit verbracht.
- `steps` sind die Zeilen des Protokolls in ihrer Reihenfolge: `at` in Unix-Millisekunden, `actor` wie im Protokoll
  (`human`, `developer`, `reviewer`, `agent` …), `action` (wie der Befehl geschrieben: `approve-plan`, `open-mr`; dieselben Namen wie `next_step`) und `outcome` mit `kind` (`accepted`, `rejected`, `reworked`,
  `reopened`, `noted` …), `phase` und `reason`, soweit vorhanden.
- `waiting_for` nennt `kind` (`plan`, `hold`, `code`, `answer`), `actor` (immer `human`), `since` (Beginn der Phase) und `stage` (Stufe der Umsetzung: `skeleton`, `interface-review`, `tests`, `build`; sonst `null`); `null`, wenn der
  Durchlauf auf nichts wartet. `next_step` ist der Befehl, der als Nächstes kommt (`approve-plan`, `finish` …), oder `null`.
- Solange in der Phase `merge-request` noch kein Merge Request offen ist (etwa weil der Host ihn abgelehnt hat), ist
  `next_step` `open-mr` und `waiting_for` `null`. Nach `finish` ist `next_step` `merge`, bis `merge` angenommen wurde.
  Den Host fragt der Bericht dabei nicht: Ein Merge auf der Weboberfläche bleibt ihm unbekannt, `merge` meldet dann, dass
  schon gemergt ist. Ohne festgehaltenen Commit (Abschluss nach dem Merge oder ohne Host) bleibt `next_step` `null`.
- `reason` ist der Text, den eine Person schrieb, oder bei `rejected` die gespeicherte Fehlermeldung des Programms.
- Ohne Durchlauf schreibt `status --json` `null`. `resume --json` fragt das Ticket nicht ab, nimmt den Durchlauf aber wie `resume` wieder auf (Branch, Protokollzeile, Commit). Hinweise dazu gehen nach stderr, ein gescheitertes Wiederherstellen des Branches als Satz in der Sprache von `--lang`; der MCP-Server hat keinen zweiten Kanal und schweigt. Er bietet beides
  als Parameter `json` von `status` und `resume`. Das Dokument steht im ersten Textblock; weitere Blöcke (etwa die Aufzeichnung des Durchlaufs bei `resume`) übergeht ein Programm.
- `waiting_for` meldet `hold` auch schon, solange der Agent in `skeleton`, `interface-review` oder `tests` arbeitet; die Person ist erst in der Stufe `build` am Zug.

### Einen fertigen Durchlauf wieder öffnen

Eine Person kann einen Durchlauf in der Phase `Done` wieder öffnen, solange sein Merge Request nicht gemergt
ist, etwa wenn am Host noch Anmerkungen kamen. Der Grund ist Pflicht:

```bash
mergewarden --role human reopen --reason "Review-Anmerkungen am Merge Request umsetzen"
mergewarden --role human reopen --from anmerkungen.md
```

Hat der Durchlauf einen Merge Request, fragt MergeWarden vorher den Host. Ist er gemergt, bleibt der Durchlauf
fertig; für weitere Arbeit startet man einen neuen. Ist der Host nicht erreichbar oder fehlt das Token, bleibt er
ebenfalls fertig, und ein zweiter Versuch mit Netzverbindung genügt. Sonst geht der Durchlauf zurück in die Planung,
behält Branch und Merge Request, verliert Planfreigabe und bestätigten Diff und zählt eine Nacharbeit, höchstens
bis zum Budget. Mit `draft_pull_requests` wird der Merge Request wieder zum Entwurf. `timeline` nennt den Schritt
„Fertig, wieder geöffnet“. Ein Agent kann einen fertigen Durchlauf nicht wieder öffnen.

Beim Wiederöffnen liest MergeWarden auch die Rückmeldung am Merge Request: die ungelösten Threads und die
Kommentare von Personen, die seit Eintritt des Durchlaufs in die Phase `MergeRequest` entstanden sind. Eigene Kommentare von MergeWarden
bleiben draußen, ebenso alles ohne Verfasser oder Zeitpunkt. Es zählt nur, wer am Projekt schreiben darf: auf
GitLab Mitglieder ab der Rolle Developer, auf GitHub Mitarbeitende mit `write`, `maintain` oder `admin`.
MergeWarden fragt das je Verfasser einmal beim Host. Kann der Host es nicht sagen, fehlt die Rückmeldung dieser
Person, und Ausgabe und `status` nennen sie. Die Momentaufnahme landet in `host-feedback.json` im Laufverzeichnis und wird mit der Laufakte
committet. Von einem Text bleiben höchstens 2 000 Zeichen, von einem Verfasser 100 und von einem Pfad 400; die Datei
enthält höchstens 50 Einträge und ist insgesamt höchstens 16 KiB groß. Ältere Einträge fallen zuerst weg, und die Datei sagt,
wie viele. Ist die Datei kaputt oder größer, startet die Planung ohne Rückmeldung und warnt. Sind Threads oder Kommentare eines fertigen Durchlaufs nicht lesbar,
bleibt er fertig. Ein eskalierter Durchlauf öffnet trotzdem, und die Ausgabe warnt, dass die Rückmeldung fehlt.
Der Entwickler bekommt die Rückmeldung in der Planung in den Prompt, nach dem Grund und den Befundgruppen, als zitierte
Daten und nicht als Anweisung. `status` nennt die Zahl der Threads und Kommentare und die ersten drei. Mit der
nächsten Planfreigabe verschwindet die Rückmeldung aus Prompt und `status`. Beim gewöhnlichen `rework` in der Phase
`MergeRequest` fehlt sie noch (Issue #50); schreiben Sie dort in den Grund, was zu tun ist.

### Pipelines bei GitLab und GitHub

Die teure Pipeline läuft einmal je Einreichung, auf beiden Hosts nach denselben Regeln:

| Wann | Protokoll-Commit | Push | Auf dem Host läuft |
| --- | --- | --- | --- |
| vor dem Merge Request | endet auf `[skip ci]` | nach jeder Zustandsänderung | nichts |
| `open-mr` | der Kopf trägt keine Marke | einmal | die volle Pipeline |
| ihre Pipeline läuft, ist rot oder fehlt | endet auf `[record]` | zurückgehalten | nichts Neues |
| ihre Pipeline ist erfolgreich | endet auf `[record]` | nach jeder Zustandsänderung | nur der Prüfjob |

Ein zurückgehaltener Commit ist kein Fehler: Die Ausgabe sagt, worauf er wartet, und der nächste Push nimmt ihn
mit. Auch nach neuem Code wartet die Laufakte, bis `open-mr` ihn eingereicht hat.

Nach dem Push fragt `open-mr` den Host bis zu fünfmal im Abstand von drei Sekunden nach der Pipeline des Kopfes (GitLab legt sie erst
nach einigen Sekunden an). Gibt es danach keine, endet `open-mr` mit Erfolg, nennt den Befund und den Weg zu einem neuen Push
(`rework`, die Änderung, `open-mr`); am MCP-Server steht `head_pipeline: missing` in der Antwort. Kann der Host es nicht sagen,
schweigt `open-mr`. Unter dem Broker fragt der Broker (Operation `host.head_pipeline`, Recht Lesen).

Ein zweiter `open-mr` bei offenem Merge Request und ohne neuen Code ändert nichts am Host: kein Commit, kein leerer
`submit`-Commit, kein Push, kein Aufruf zum Merge Request. Er endet mit Erfolg („schon offen“; am MCP-Server steht `already_open: true`
in der Antwort) und steht im Protokoll. So wird ein zurückgehaltenes Protokoll gepusht, sobald die Pipeline der Einreichung
erfolgreich ist. Neuer Code, etwa nach `rework`, wird wie beim ersten Mal gepusht (#206).

`finish`, `pipeline-status` und `pipeline retrigger` fragen nach der Pipeline der Einreichung. Das ist der neueste Commit im
Merge Request, der den neuesten Code enthält und kein Protokoll-Commit ist. `pipeline-status` nennt ihn. Hat er keine
erfolgreiche Pipeline, lehnt `finish` ab, ebenso, wenn seine Nachricht eine CI-Skip-Marke trägt (`[skip ci]`,
`[ci skip]`, `[no ci]`, `[skip actions]`, `[actions skip]`, `skip-checks: true`). Auf GitLab zählen nur Pipelines,
die ein Push oder der Merge Request gestartet hat; Merged-Results-Pipelines und Merge Trains zählen, wenn ihr
Probe-Merge genau zwei Eltern-Commits hat und der Commit der zweite davon ist. Auf GitHub bilden die Check-Runs und
Commit-Status des Commits die Pipeline; das Zugangstoken braucht Leserecht darauf. Ist die Pipeline rot, nennt `pipeline-status`
auch auf GitHub die roten Jobs und das gereinigte Ende des Protokolls der ersten drei roten Jobs von GitHub Actions
(Recht `actions: read`). Der Auszug endet an der letzten Fehlerzeile (`##[error]`) des Protokolls, weil GitHub danach nur noch
Aufräumschritte schreibt, und jeder Job bekommt denselben Anteil an der Obergrenze. Ist ein Protokoll nicht lesbar, entfällt
der Auszug; der Zustand ändert sich dadurch nicht.

#### Der Prüfjob

Damit bei `[record]` nicht alles noch einmal läuft, braucht die CI Ihres Projekts einen Prüfjob:

```bash
mergewarden pipeline record-only --branch <Quell-Branch> --sha <Kopf> --pr <Nummer>
```

Er endet nur dann erfolgreich, wenn der Kopf ein Protokoll-Commit mit `[record]` ist, seit der Einreichung nur die
Laufakte geändert wurde und die Pipeline der Einreichung erfolgreich war.

**GitLab.** Die [Vorlage](../templates/gitlab/mergewarden.gitlab-ci.yml) bringt ihn als Job `record-only` mit. In
einer eigenen Pipeline bekommt jeder teure Job diese Regel:

```yaml
rules:
  - if: $CI_COMMIT_TITLE =~ /\[record\]$/
    when: never
  - when: on_success
```

**GitHub.** Ein Job `guard` führt den Befehl aus; die teuren Jobs laufen immer, außer er hat ausdrücklich zugestimmt.
Das ist wichtig, weil GitHub einen übersprungenen Job als bestanden wertet.

```yaml
jobs:
  guard:
    runs-on: ubuntu-latest
    outputs:
      record-only: ${{ steps.check.outputs.record-only }}
    steps:
      - uses: actions/checkout@v4
        with:
          ref: ${{ github.event.pull_request.base.ref }}
          fetch-depth: 0
      # Hier das MergeWarden-Release installieren.
      - id: check
        env:
          GITHUB_TOKEN: ${{ github.token }}
          BRANCH: ${{ github.head_ref }}
          SHA: ${{ github.event.pull_request.head.sha }}
          NUMBER: ${{ github.event.pull_request.number }}
        run: |
          git fetch --quiet origin "$SHA"
          if mergewarden pipeline record-only --branch "$BRANCH" --sha "$SHA" --pr "$NUMBER"; then
            echo "record-only=true" >> "$GITHUB_OUTPUT"
          fi

  tests:
    needs: guard
    if: ${{ !cancelled() && needs.guard.outputs.record-only != 'true' }}
    runs-on: ubuntu-latest
    steps:
      - run: echo "Ihre Tests"
```

Ohne den Prüfjob läuft bei jedem `[record]`-Push die volle Pipeline: teurer, aber nie falsch grün.
„Skipped pipelines are considered successful“ braucht MergeWarden in GitLab nicht mehr.

### Abgleich mit dem Host

Bevor ein gesicherter Durchlauf abschließt oder seinen Merge Request öffnet, prüft MergeWarden, ob die Laufakte
am Host ehrlich geführt wurde (ADR 261209-061215). Es fragt den
Host nach dem Stand des Durchlaufs, bei `open-mr` nach dem Kopf des Branches, bei `finish` nach dem Kopf des
Merge Requests (auch nach dem Merge). Ein Agent fragt über seinen Broker; ohne Broker scheitert `open-mr`. Dann
liest MergeWarden die Commits des Branches seit `start` und prüft drei Regeln:

| Regel | Was sie verlangt | Ort |
| --- | --- | --- |
| `MW-RECORD-001` | Das lokale `log.jsonl` beginnt Byte für Byte mit dem Protokoll am Host. | `<Pfad von log.jsonl>@<Commit am Host>` |
| `MW-RECORD-002` | Ein Commit, der die Laufakte ändert, ändert nichts anderes. Erlaubt ist ein Code-Commit, der nur Zeilen an `log.jsonl` anhängt. | die Commit-ID |
| `MW-RECORD-003` | `log.jsonl` wächst nur: keine Zeile wird geändert oder gelöscht, die Datei verschwindet nicht. | `<Pfad von log.jsonl>@<Commit>` |

**Wann.** `finish` prüft auf jedem Host. `open-mr` prüft im Durchgang, der den Merge Request öffnet, auf
GitLab und jedem Host außer GitHub. Auf GitHub bleiben die Protokoll-Commits bis `open-mr` lokal, darum prüft
dort nur `finish`. Ohne `origin` über https oder ssh und für einen Durchlauf, der nicht im Branch liegt,
prüft MergeWarden nichts.

**Was kein Befund ist.** Lokale Commits, die noch nicht am Host liegen, etwa nach einem gescheiterten Push. Eine
Zeile eines abgelehnten Befehls oder von `except`, die der Agent mit `git add -A` in seinen Code-Commit nimmt.
Eine Historie, die eine Person am Host umgestellt hat (Rebase-Knopf, Commit im Web-Editor), solange das
Protokoll nur wächst.

**`MW-RECORD-001` heißt meist: der Klon ist zurück.** Fehlen dem lokalen `log.jsonl` Zeilen, die am Host stehen,
ist die übliche Ursache ein Klon, der hinter dem Host zurückliegt, etwa weil ein anderer Checkout gepusht hat.
Holen Sie den Branch, übernehmen Sie seinen Stand und wiederholen Sie den Befehl. Erst wenn das nicht hilft, wurde eine
gepushte Zeile geändert oder gelöscht. Steht am Host unter dem Namen von `log.jsonl` keine gewöhnliche Datei
(ein Link, eine ausführbare Datei, ein Verzeichnis), ist das ebenfalls ein Befund `MW-RECORD-001`.

**Nach dem Vergleich zählt der Commit.** Der Vergleich liest `log.jsonl` aus dem Arbeitsbaum. Bevor `finish` oder
`open-mr` den Protokoll-Commit pusht, prüft MergeWarden, dass das Protokoll in diesem Commit das am Host noch
fortsetzt. Hat ein anderer Prozess die Datei dazwischen geändert, bleibt der Commit lokal, und die Warnung nennt
die Befunde; eine Person prüft den Commit und pusht den Branch selbst, wenn er in Ordnung ist.

**Befund aufheben.** Die Ablehnung nennt je Befund Regel, Ort und den passenden Befehl. Eine Person prüft die
Abweichung; ist diese in Ordnung, hebt die Person den Befund mit einer Begründung auf:

```bash
mergewarden --role human except --rule MW-RECORD-002 --location 0123456789abcdef0123456789abcdef01234567 --reason "Datei der Akte nach dem Update umbenannt"
```

Der Ort muss wörtlich übereinstimmen, die Commit-ID also in voller Länge angegeben werden, wie die Meldung sie nennt. Ein typischer Anlass ist
ein Update von MergeWarden mitten im Durchlauf, das Dateien der Laufakte umbenennt.

**Kein Befund, sondern ein Fehler.** Ist der Host nicht erreichbar oder seine Antwort nicht lesbar, lehnt der
Befehl ab; `except` hilft hier nicht, ein neuer Versuch schon. Ebenso bricht der Vergleich ab, wenn ein Commit,
der nur über einen Merge-Commit in den Branch kam, das Laufverzeichnis ändert, etwa weil eine Person den Branch
vom Host per Merge in den lokalen geholt hat. Dann hilft nur, die Historie des Branches zu bereinigen (Rebase
statt Merge). Liegt es an einem früheren, gelöschten Durchlauf gleichen Namens in der Basis, hilft nur ein
neues Laufverzeichnis, etwa unter einer anderen Laufwurzel (`--state-file`); auch sie muss im Git-Arbeitsbaum
liegen, sonst liegt der Durchlauf nicht im Branch und MergeWarden vergleicht nichts. Einem flachen Klon fehlt die Historie; die Meldung nennt `git fetch --unshallow`. Auf GitHub
braucht `finish` dafür ein Token. Auf GitLab prüft `finish` ohne Token gegen den Kopf des Branches; ist
dieser gelöscht, prüft es nur die lokalen Commits.

**Abschalten.** Ein Projekt kann die Regeln in `rules.json` abschalten wie jede eingebaute Regel. Wir raten
davon ab: Dann kann ein Agent das Protokoll umschreiben, ohne dass es jemand merkt.

**Grenzen.** Erfundene Zeilen, die an `log.jsonl` angehängt werden, auch eine gefälschte `except`-Zeile,
erkennt der Abgleich nicht; das ist Issue #48. Ebenso wenig erkennt er eine Änderung an `run.json` oder `plan.md` in einem
reinen Protokoll-Commit. Unter Windows kann `core.autocrlf=true` ohne Attribut für das Zeilenende beim
`git switch` ein `log.jsonl` mit CRLF in den Arbeitsbaum legen, während der Commit am Host LF hält; das gibt einen
falschen Befund `MW-RECORD-001`. Das ist ein offener Punkt der Windows-Unterstützung.

### Hinweise

- **Öffentliche Repositorys:** Ticket-Text, Plan, Protokoll und Kosten werden Teil des Repositorys und liegen
  nach dem Merge in `main`. In einem öffentlichen Repository sind sie damit öffentlich.
- **Name und E-Mail-Adresse:** Ein Protokoll-Commit braucht beides. MergeWarden liest sie aus
  `GIT_AUTHOR_*`/`GIT_COMMITTER_*`, dem Checkout oder der globalen Git-Konfiguration. Fehlt eines, committet es
  nichts und warnt; der nächste Befehl, der den Zustand ändert, holt den Commit nach:

  ```bash
  git config --global user.name "Vorname Nachname"
  git config --global user.email "name@example.com"
  ```

- **Signatur:** Protokoll-Commits entstehen ohne Hooks und ohne die globale Git-Konfiguration. Eine Signatur, die
  im Checkout selbst eingerichtet ist, gilt; eine nur global eingerichtete nicht. Unsignierte Protokoll-Commits sind in
  Ordnung, etwa wenn dem Agenten der Schlüssel fehlt.
- **Push:** Ohne Token pusht MergeWarden für eine Person mit ihrer globalen Git-Konfiguration
  (`~/.gitconfig`, `~/.config/git/config`): ssh-Befehl, Credential-Helper und `insteadOf` von dort, dazu
  `GIT_SSH_COMMAND` und der ssh-Agent. Hooks, `pushurl` und Zugangsdaten aus `.git/config` des Checkouts gelten
  dafür nicht, weil der Agent sie schreiben kann. Ein `pre-push`-Hook des Teams läuft hier also nicht.
- **Push-URLs des Brokers:** Hat `origin` mehrere Push-URLs (etwa einen Spiegel), wählt der Broker bei einem
  Ticket von GitLab oder GitHub die URL, deren Host zur Herkunft des Tickets passt, nicht die erste. Passt keine,
  endet der Start mit einer Meldung, die alle Push-URLs ohne Zugangsdaten und die erwartete Herkunft nennt. Fehlt
  das Token, nennt die Meldung den Host und die Adresse, aus der er kommt.
- **`.gitignore`:** `.mergewarden/` darf in der `.gitignore` bleiben und wird empfohlen. Die Regel hält flüchtige
  Dateien wie `broker/`, Sperren und `diff.patch` aus `git status`; die Laufakte committet MergeWarden trotzdem.
- **Code des Agenten:** Der Agent darf auf demselben Branch selbst committen; seine Commits gehören zum Diff.
  MergeWarden nimmt nie eine Datei des Agenten in einen Protokoll-Commit auf. Ändert ein Commit des Agenten die
  Laufakte mehr als durch Anhängen an `log.jsonl`, ist das ein Befund `MW-RECORD-002` (siehe oben). Eine andere Datei im Laufverzeichnis
  zählt in allen Prüfungen wie Code.

## Artefakte

Der Agent schreibt, MergeWarden liest:

| Datei | Inhalt |
| --- | --- |
| `plan.md` | Schritte `- S1 (test): …` (Klassen `test`, `code`, `docs`, `reuse`, `dependency`; mit Tester auch `interface`), `- Goal:`, `- Question:` |
| `criteria.json` | Abnahmekriterien mit Verbindlichkeit und Belegart |
| `ticket.md` | Tickettext, `## Abnahmekriterien`, `## Umfang` |
| `analysis.json` | Pflicht bei `ticket.md`: Abdeckung und Rückfragen |
| `diff.patch` | die Änderung unter Review; das Werkzeug schreibt sie aus `git` (siehe unten) |
| `findings.json` | Befunde des Reviews |
| `mutation.json` | eine Mutante, die einen Test belegen soll |
| `tests.json` | Bericht des letzten Testlaufs |

## Vorab prüfen

`mergewarden status` nennt während der Planung, welche Dateien vorliegen (`ticket.md`, `analysis.json`,
`criteria.json`, `plan.md`) und was als Nächstes fehlt. `mergewarden check-plan` führt für jede
Rolle dieselben Prüfungen aus wie `approve-plan` (Plan, Kriterien, Prüfbarkeit, Ticket, Analyse,
Planaufbau) und nennt den ersten Mangel mit derselben Meldung; bei Erfolg nennt es Kriterien,
Schritte und Schritte ohne Kriterium. Der Befehl ändert nichts, schreibt kein Protokoll und gibt
nichts frei: Die Freigabe erteilt ein Mensch mit `approve-plan`
(ADR 261124-174444).

`diff.patch` schreibt MergeWarden selbst, bevor `test`, `review`, `finish`, `discuss` oder
`open-mr` es lesen: aus dem Arbeitsbaum gegen den Basis-Branch, neue Dateien eingeschlossen, das
Verzeichnis der Durchläufe ausgenommen. Ein Agent braucht dafür kein `git`; eine Datei, die er selbst
schreibt, wird überschrieben. Das Werkzeug ruft dabei nie `git add` auf, und weder Filter noch Attribute
noch die Konfiguration des Checkouts können dabei ein Programm ausführen oder Inhalte verbergen
(ADR 261124-174444, Punkt 6). Ohne `.git` gilt weiter die Datei, die der Aufrufer ablegt; in einem
Repository, dessen Basis-Branch sich nicht auflösen lässt, endet der Befehl mit einem Fehler.

## Freigaben

```bash
mergewarden --role human approve-plan
mergewarden --role human confirm-merge-ready
mergewarden --role human finish
```

Diese Befehle führt eine Person in einem eigenen Terminal oder aus dem mergewarden-monitor aus. Aus dem Inneren
eines Agentenlaufs sind sie gesperrt: Ein Prozess, den `mergewarden agent` gestartet hat, und alles, was er
startet, kann die Rolle `human` nicht annehmen, weder in der Kommandozeile noch im MCP-Server. Dasselbe gilt
für die Befehle, die MergeWarden für das Projekt startet (Tests, Prüfschritte, `mutate`, Abhängigkeitsänderung),
auch wenn Sie den Aufruf auslösen; die Meldung nennt den Grund. Wer ein Programm von Hand aus einer
Agenten-Shell startet, bleibt gesperrt. Unter macOS gibt es eine Lücke ([Funktionsweise](how-it-works.de.md),
ADR 261222-213739).

### Ausnahmen und Prüfbefunde

Ein Fehlalarm lässt sich aufheben:

```bash
mergewarden --role human except --rule MW-REVIEW-001 --location src/a.rs:12 --reason "the rule sees a test double"
```

Die Ausnahme gilt wörtlich für diese Regel und Fundstelle, steht im Protokoll und gilt für
den ganzen Durchlauf, auch nach weiteren Testläufen und Prüfrunden. `status` listet die
Ausnahmen auf und führt den Befund nicht mehr; `review`, `open-mr` und `finish` lassen ihn weg, ebenso das Review-Paket. Befunde aus dem Pipeline-Ergebnis zählen bei
`rework` und `pipeline ingest` weiterhin als Ursache.
Gesiegelte Befunde des Testers haben eigene Bedingungen (siehe dort).

`except` nimmt nur einen Ort an, an dem die Regel gerade einen blockierenden Befund hat;
sonst nennt der Befehl die bekannten Orte. Dafür liest er `findings.json`, die Abnahme und die Prüfbefunde des
letzten Reviews und führt die
mechanischen und konfigurierten Prüfungen aus. Er dauert also so lange wie diese. `MW-RECORD-*`
und `MW-TESTER-*` entstehen erst bei dem Befehl, der sie braucht; dort nimmt `except` jeden Ort an.

Die Prüfunterlage zeigt neben den Befunden aus `findings.json` auch die der mechanischen Prüfungen,
so wie das letzte Review desselben Diffs sie im Protokoll festgehalten hat. Ohne ein solches
Review fehlen sie.

`MW-CHECK-01` entsteht nur aus dem Lauf der konfigurierten Prüfungen. Einträge mit dieser
Regel in `findings.json` zählen nicht. Eine fehlgeschlagene Prüfung erscheint deshalb nur bei
`review`, `open-mr` und `finish`, nicht in den Befundgruppen von `status`.

Eine Prüfrunde verbraucht kein Budget (`--max-reviews`), wenn sich die eigene Änderung
gegenüber der neuesten Runde nicht geändert hat, also dieselben
Zeilen in denselben Dateien hinzugefügt und entfernt wurden, etwa nach einem Rebase. Das Review muss für den neuen Diff
trotzdem laufen.

### Planfreigabe und Zurückweisung

Freigaben sind Menschen vorbehalten: `approve-plan`, `revoke-plan`,
`confirm-merge-ready`, `finish`, `reopen` und `answer` lehnen einen Agenten ab. `approve-plan`
prüft Kriterien, Ticket, Analyse und Plan und bindet den Fingerabdruck von
`plan.md`; eine Änderung danach entwertet die Freigabe.

Gefällt ein Plan nicht, weist ein Mensch ihn in der Planung zurück:
`mergewarden --role human reject-plan "<Anmerkung>"` (oder `--from <DATEI>`, Markdown, wie bei `rework`).
Die Anmerkung steht im Protokoll und in der Laufakte; der Plan bleibt unfreigegeben, und weder Phase noch
Nacharbeitsbudget noch das Ergebnis von `check-plan` ändern sich. Jeder Aufruf hängt eine Anmerkung an, nichts wird
überschrieben: Der Agent liest beim nächsten Planungsaufruf alle Anmerkungen der laufenden Planung als
nummerierte Liste, die neueste zuletzt. Mit `approve-plan` sind sie erledigt, und die Liste wird geleert; im
Protokoll bleiben sie stehen. Im MCP-Server heißt das Werkzeug `reject_plan`.

Nach der Zurückweisung stammen die abgeleiteten Kriterien in `criteria.json` noch aus der verworfenen Runde.
`reject-plan` merkt sich ihren Inhalt, und solange er gleich bleibt, nennen `status` und `check-plan` (auch im
MCP-Server) ihre Kennungen: „Abgeleitete Kriterien aus der zurückgewiesenen Runde (criteria.json seither
unverändert)“. Ändert sich die Datei, verschwindet der Hinweis. Behält der Agent die Kriterien nach dem Abgleich
unverändert, bleibt er bis zur Freigabe stehen.

Scheitert das `approve-plan` eines Menschen, bleibt der Durchlauf in der Planung, und `mergewarden agent` startet wie
bisher. Er meldet auf stderr, dass der Plan nicht freigegeben ist und woran die Planprüfung jetzt scheitert; mit
`--harness` steht derselbe Befund als Auftrag im Prompt der Planung. Besteht die Prüfung inzwischen, meldet er
nur die ausstehende Freigabe. Ein `reject-plan` oder eine Freigabe danach beendet die Meldung; abgelehnte
Versuche eines Agenten zählen nicht. `plan.md` ist dabei nicht geschützt: Der Agent kann Änderungen, die
jemand von Hand vorgenommen hat, überschreiben.

### Bestätigung vor dem Merge Request

`confirm-merge-ready` ist nur mit der Einstellung `diff_review_before_mr: true` Pflicht: Dann
wartet `open-mr`, bis eine Person den Diff bestätigt hat, per Befehl, am MCP-Server oder am Ticket
mit dem Label `merge-ready` beziehungsweise dem Kommentar `/confirm-merge-ready` (ADR 261125-235734). Ohne
die Einstellung (Standard) prüft `open-mr` selbst, dass Planfreigabe, Regelauswertung, Review und
Abnahme zum aktuellen Diff passen, und wechselt die Phase von allein.

### Frist und Basis-Branch

Die Freigabe hält außerdem fest, für welchen Stand des Basis-Branches sie gilt,
und sie ist befristet: Nach 24 Stunden verweigert `finish` den Abschluss, und nach einer
Änderung der Regeldateien im Basis-Branch lehnt `confirm-merge-ready` ab
(ADR 261126-151914). Verglichen wird der Digest der Freigaberegeln,
von `.mergewarden/config.json` sowie von `rules.json` und den Dateien unter `rules/` im
Regelverzeichnis (`--rules-dir`, Vorgabe `.mergewarden`), nicht der Commit: Ein Basis-Branch, der sich ohne Regeländerung
bewegt, entwertet nichts. Ist eine Freigabe abgelaufen, muss neu freigegeben werden. Ist der Merge Request schon gemergt,
schließt `finish` den Durchlauf auch mit abgelaufener Freigabe ab. Solange kein Git
verbunden ist, vergleicht der Durchlauf nichts.

MergeWarden löst den Basis-Branch für Konfiguration, Regeln und diesen Vergleich immer gleich auf:
zuerst `origin/<Branch>`, wie ihn der Host kennt, dann den lokalen Branch, und nur über den vollen
Namen (`refs/remotes/origin/<Branch>`, `refs/heads/<Branch>`), sodass ein Tag gleichen Namens nichts
ersetzt (ADR 261129-182816). Ein veralteter lokaler
`main` versteckt damit keine Änderung mehr. `origin/<Branch>` ist der Stand des letzten `git fetch`. MergeWarden
holt den Basis-Branch nur bei `start`, vor `review` und vor dem Start eines Agenten, damit der geprüfte Diff keine
fremden Änderungen enthält; innerhalb eines Agentenlaufs holt es nichts. Ist der Server nicht erreichbar, warnt es und
nennt den Commit, gegen den es vergleicht. Das gilt für Durchläufe im Git-Arbeitsbaum mit einem `origin` über `https`
oder `ssh`. Steht der lokale Branch woanders als `origin/<Branch>`, warnt
`sync` und nennt beide Commits.

### Freigabe erneuern

Haben sich die Regeln geändert, der Plan aber nicht, kann eine Person die Freigabe erneuern, ohne
dass neu geplant werden muss: mit `mergewarden --role human approve-plan` (MCP: `approve_plan`) oder
am Ticket (siehe unten). Das geht nur in der Umsetzung; die Phase bleibt, und die Frist der
Freigabe beginnt neu. Jede Erneuerung prüft den Plan erneut nach den aktuellen Regeln, und zwar in
jedem Projekt, mit oder ohne Tester: Besteht der Plan die Planprüfung nicht mehr, wird die
Erneuerung abgelehnt. Die Erneuerung bindet den Plan, den sie geprüft hat. Ändert sich `plan.md` während
des Aufrufs, schreibt eine Erneuerung am Ticket nichts, und eine über CLI oder MCP wird abgelehnt, weil der
Plan nicht mehr der freigegebene ist. Im Stand `merge-request` gibt es nichts zu erneuern: `open-mr` vergleicht dort
keine Basis mehr.

## Freigaben am Ticket

Wer den Plan am Ticket liest, gibt ihn dort frei (ADR 261125-235734).
Wartet ein Durchlauf auf die Planfreigabe und besteht `plan.md` die Planprüfung, stellt MergeWarden einen
Kommentar am Ticket ein. Seine erste Zeile ist eine Marke mit dem Durchlauf und dem vollen SHA-256 des
Plans. Danach folgen der Plan, jede Zeile als Zitat, sowie die Kriterien, ihre Schritte und die Annahmen.
Damit am Ticket nichts verborgen bleibt, werden Zeichen ersetzt: Ein `<` wird als `&lt;` und ein `&` als
`&amp;` geschrieben, ein unsichtbares oder umordnendes Zeichen als U+FFFD, und jedes `[`
wird zu `\[`, weil eine Linkdefinition `[x]: url` sonst unsichtbar bliebe, auch hinter einem Listen-
oder Zitatzeichen und über mehrere Zeilen. Markdown-Links des Plans erscheinen am Ticket deshalb als
Klartext und sind nicht anklickbar. Ist der Kommentar
größer als `max_comment_bytes` oder steht `plan_in_comment` auf `summary`, folgt statt des Plans eine
Zusammenfassung mit einem Link auf `plan.md`; die Marke und der Link stehen vorn und überstehen jede
Kürzung. Pro Plan wird nur einmal gepostet; für einen geänderten Plan wird neu gefragt, und eine alte
Marke (auch eine mit nur 16 Zeichen des Hashs) gilt nie für den neuen Plan.

Eine neue Freigaberunde beginnt, wenn `revoke-plan`, `rework`, `answer` oder `reopen` die Freigabe
verwirft oder wenn nach einem Abbruch ein neuer Durchlauf startet (ADR 261204-233700).
MergeWarden fragt dann auch für den unveränderten Plan neu, und ein früheres Label oder ein früherer Befehl
zählt nicht.
Ein noch gesetztes Label wird entfernt und neu gesetzt.

Freigeben lässt sich auf zwei Wegen:

- das Label `plan-approved` (Einstellung `plan_label`), oder
- ein Kommentar, dessen erste Zeile genau `/approve-plan` lautet.

Beides zählt nur nach der Anfrage und nur von einer berechtigten Person. Bei GitLab ist das ein Mitglied
ab Developer laut `members/all`; bei GitHub `OWNER`, `MEMBER` oder `COLLABORATOR` mit Schreibrecht laut
`collaborators/<login>/permission`. Der Benutzer, mit dem MergeWarden selbst postet, zählt nie, und eine
Marke in einem fremden Kommentar ist keine Anfrage. Gelten Label und Befehl zugleich, gewinnt der
spätere. Ein Befehl zählt ab dem Zeitpunkt, zu dem der Kommentar erstellt wurde (`created_at`); eine
spätere Bearbeitung macht ihn nie jünger. Schreibt jemand nach einer neuen Anfrage einen alten Kommentar
zum Befehl um, wird deshalb nichts freigegeben, was die Person nie gesehen hat. Wer freigeben will, schreibt
einen neuen Kommentar. Ändert sich der Plan nach der
Anfrage, bindet die Freigabe den Stand, den die Person sah; eine neue Anfrage folgt.

Ändern sich die Regeldateien nach der Planfreigabe, der Plan aber nicht, stellt `sync` in der Umsetzung
eine Erneuerungsanfrage ein; ihre Marke trägt zusätzlich `rules=<digest>`. Ein Label oder Befehl aus der
Zeit vor dieser Anfrage erneuert nie. Danach lässt sich die Freigabe mit `/approve-plan` erneuern oder mit
dem Label `plan-approved`, das dafür entfernt und erneut gesetzt wird: Ein Label, das noch von der ersten
Freigabe stammt, zählt nicht. Ändern sich die Regeln danach noch einmal, erneuert die Antwort nichts, und
eine neue Anfrage folgt. Stand die Erneuerungsanfrage am Ticket, gilt nach der Erneuerung ein altes
`merge-ready` oder `/confirm-merge-ready` nicht mehr als Bestätigung. Kam die Erneuerung dagegen per CLI
oder MCP, bevor ein `sync` die Anfrage einstellte, bestätigt ein altes `merge-ready` weiterhin. Ist die Basis
nicht lesbar, scheitert `sync` mit einem
Fehler; der Thread des Brokers fragt im nächsten Takt erneut.

Erkannt wird die Freigabe auf zwei Arten:

```bash
mergewarden --role human sync
```

`sync` (MCP: `sync`) fragt das Ticket einmal, übernimmt eine Freigabe über denselben Eingang wie
`approve-plan` (das Protokoll trägt `source` `ticket-label` oder `ticket-command` und die Person) und
stellt eine fehlende Anfrage ein. Bei einem lokalen Ticket gibt es keinen Host; `sync` sagt das und
endet mit Erfolg. Der Broker eines Agentenlaufs (`mergewarden agent`) fragt das Ticket in einem eigenen
Thread alle `approval_polling.interval_seconds` ab; das Zeitlimit `timeout_minutes` zählt nur, solange eine Anfrage am
Ticket auf eine Entscheidung wartet, nicht während der Umsetzung. Läuft es ab, meldet der Thread das auf
stderr; danach lässt sich mit `sync` von Hand weiter nachfragen. Ein Agent hat dafür keine Operation und kann weder ein Label
setzen noch einen Befehl schreiben.

### Haltepunkt vor dem Merge Request

Mit `diff_review_before_mr: true` bleibt ein Durchlauf nach Review und Abnahme in `implementation`.
`open-mr` veröffentlicht nichts, nennt, was fehlt, und endet mit Exit-Code 3, wie jede Pause an einem Gate
(ADR 261123-072648); am MCP-Server ist es ein Ergebnis mit `waiting_for`. Die Person prüft den Diff (siehe
Prüfunterlage) und bestätigt ihn mit dem Label `merge-ready` (Einstellung `merge_label`), mit einem
Kommentar `/confirm-merge-ready` als erster Zeile, an der CLI oder am MCP-Server. Die Anfrage dafür enthält
die Marke `merge-ready-request` mit dem Fingerabdruck des Diffs, die geänderten Dateien, eine
Zusammenfassung von Befunden und Abnahme und den Pfad `review/index.html` im Durchlauf; sie entsteht erst, wenn
Review und Abnahme den Diff abdecken. Jede Bestätigung bindet den Fingerabdruck eines Diffs: am Ticket den,
den die Person gesehen hat, an CLI und MCP-Server den aktuellen. `open-mr` vergleicht den Fingerabdruck vor dem
Veröffentlichen mit dem Diff, den es einliest;
ändert der Agent danach eine Datei, lehnt `open-mr` ab und veröffentlicht nichts. Das ist keine harte Garantie:
Den Commit selbst prüft MergeWarden nicht gegen den Fingerabdruck, `git commit` führt Hooks und Filter aus,
die der Agent in `.git` anlegen kann, und zwischen dem Einlesen des Diffs und `git add` samt Commit bleibt ein
schmales Zeitfenster. Als Härtung bleibt offen, mit `-c core.hooksPath=/dev/null` und ohne Filter zu committen
oder den Diff `base...HEAD` nach dem Commit gegen den bestätigten Fingerabdruck zu prüfen. Dann stellt man den
bestätigten Stand wieder her oder schickt den Durchlauf mit `rework` zurück, und der neue Diff braucht eine neue
Bestätigung. Hat sich der Diff nach der Bestätigung absichtlich geändert (etwa nach einem Merge von `main` in den
Branch), bestätigt ihn eine Person erneut mit `confirm-merge-ready`, solange der Durchlauf in `merge-request`
steht: Der Durchlauf behält Phase, Planfreigabe und Nacharbeitsbudget und bindet den neuen Fingerabdruck. Ein
Agent kann das nicht. Ohne die Einstellung (Standard) prüft `open-mr` selbst und braucht keine Bestätigung; auch dann
veröffentlicht es nur den Diff, den die Prüfung abgedeckt hat.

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
65000, weil GitHub längere Kommentare mit 422 ablehnt) ist die Obergrenze eines Kommentars; die
Polling-Werte gelten für Code-Freigabe und Ticket gleichermaßen.

Einschränkungen: Der Ablauf ist bisher in einem Probelauf gegen GitLab und in einem Lauf gegen GitHub erprobt
(das öffentliche Beispiel-Repository `HenryJobst/mergewarden-example`, Release 0.2.0). Sonst ist die GitHub-Anbindung
nur gegen Testserver auf dem eigenen Rechner geprüft. Zugangsdaten einer
GitHub-App scheitern an `/user` mit 403: MergeWarden kennt dann den eigenen Benutzer nicht und liest
keine Freigabe am Ticket (im Zweifel bleibt das Gate zu, statt zu raten); dafür braucht es Zugangsdaten
einer Person oder eines Maschinenkontos. Das Protokoll im
Laufverzeichnis ist für einen Agenten beschreibbar: Eine gefälschte Zeile der Rolle `human` bestünde die
Prüfung des Brokers, wie schon bei der Planfreigabe. Dasselbe gilt für einen gefälschten Fingerabdruck in
`run.json`: Der Broker prüft, dass der Zustand in `merge-request` steht und einen bestätigten Fingerabdruck
trägt, rechnet den Diff aber nicht selbst nach; das tut `open-mr` mit dem Diff, den es veröffentlicht.
Zwischen dem Einlesen dieses Diffs und dem Commit bleibt ein kurzes Fenster. Der Broker liest die Einstellung aus dem `--config-branch`, den die Person
beim Start von `mergewarden agent` angibt, und gibt sie dem Agenten als `MERGEWARDEN_BROKER_HOLD` mit;
`open-mr` an der CLI und am MCP-Server eines Agenten unter dem Broker richtet sich danach, nicht nach dem
eigenen `--config-branch`. Ein Broker, der von Hand mit `mergewarden broker start` läuft, gibt nichts mit:
Dann muss der Agent denselben `--config-branch` nennen. Das Laufverzeichnis selbst wird beim Schreiben der
Prüfunterlage über seinen Pfad geöffnet. Hier besteht noch eine Lücke: Ein Link an dieser Stelle ist
dabei nicht ausgeschlossen.

## Prüfunterlage

```bash
mergewarden review-package
```

`review-package` (MCP: `review_package`) schreibt `review/index.html` in das Laufverzeichnis: eine einzelne
HTML-Seite ohne Skript, Schrift oder Verweis nach außen, mit dem Diff je Datei, dem Weg von Ticket und
Plan zu den Abnahmekriterien, den Befunden je Datei und Zeile, dem Testbeleg und den Hinweisen. Texte aus
Diff, Befunden, Ticket und Plan erscheinen maskiert, auch Zeichen, die Text umordnen. Die Seite
entsteht auch automatisch, sobald ein Durchlauf am Haltepunkt wartet. Der Befehl nennt Pfad und Basis.

Den Diff kann man auch mit einem eigenen Werkzeug prüfen. Bis `open-mr` den Branch `mergewarden/<laufverzeichnis>`
angelegt hat, liegt der Diff als `diff.patch` im Durchlauf (`git apply --check diff.patch` prüft ihn gegen den
Basis-Stand); danach öffnet `git difftool <Basis-Branch>...mergewarden/<laufverzeichnis>` oder ein Werkzeug wie
Codiff denselben Branch. Die Kommentare des Werkzeugs gehen als Nacharbeit zurück:

```bash
mergewarden rework --from review-comments.md
```

`rework --from <Datei>` (MCP: `rework` mit `from`) nimmt den Text einer Markdown-Datei als Grund, bis
8000 Zeichen (für einen Grund auf der Befehlszeile bleibt es bei 500). Gibt man Grund und `--from`
zugleich oder keins von beiden an, lehnt der Befehl ab. Für eine Agentenrolle lesen CLI und MCP-Server die
Datei auf dieselbe Weise: nur als reguläre Datei unterhalb von Projekt oder Laufverzeichnis (Links werden
aufgelöst, beim Öffnen wird keinem gefolgt, auf ein FIFO wird nicht gewartet), mit Prüfung auf Geheimnisse
und mit demselben Satz bei jeder Ablehnung. Eine
Person (`--role human`) liest jede Datei, die sie nennt.
Der nächste Entwickleraufruf in der Planungsphase erhält den Grund im Startprompt, auch wenn das
Projekt einen eigenen Entwicklerprompt festgelegt hat; der bisherige Plan wird anhand des Grunds
überarbeitet.

## Regelentwurf aus einer Rückweisung

Eine Rückweisung steht mit ihrem Grund im Protokoll und im Startprompt des nächsten Entwicklers. Das
schließt den Fehler für künftige Durchläufe nicht aus. Darum legt MergeWarden bei jeder erfolgreichen
Rückweisung einen **Regelentwurf** an: nach `rework` (auch über den MCP-Server) und nach `reject-tests`
(ADR 261213-071724, #131).

Der Entwurf steht als Abschnitt in `rule-drafts.md` im Laufverzeichnis. Die Datei gehört mit festem Namen
zur Laufakte; der Entwurf wandert also mit dem Branch des Durchlaufs in den Merge Request. Jeder neue Entwurf wird
hinten angehängt. Er entsteht aus einer festen Vorlage, MergeWarden ruft dafür kein Modell auf. Er nennt:

- die Fundstelle: Befehl, Durchlauf und Zeitpunkt der Rückweisung,
- den Grund der Rückweisung im zitierten Wortlaut, von dem die Regel ausgeht,
- die Prüfart als offene Frage (`mechanical` oder `judgment`),
- als Beleg die Dateien des Diffs (bis zu 20, der Rest wird gezählt) und den Verweis auf `diff.patch`.

Der Entwurf setzt keine Regel in Kraft: Keine Prüfung liest die Datei, und sie liegt nie unter
`.mergewarden/rules/`. Eine Person entscheidet, ob daraus eine Regel wird, und schreibt sie in einem
eigenen Merge Request nach `.mergewarden/rules/`; wie jede Regeländerung braucht dieser die Freigaben von
Plan und Code. Das Protokoll hält pro Entwurf eine Zeile `rule.draft` mit Datei und Nummer (`rule-drafts.md#2`).
Lässt sich der Entwurf nicht schreiben, bleibt die Rückweisung gültig, und die Zeile sagt `not written`
mit der Ursache. Ein Befund des Reviews ohne Regel löst noch keinen Entwurf aus: Das Review lehnt eine
unbekannte Regelkennung heute als Fehler ab.

## Code-Freigabe

Manche Änderungen brauchen die Freigabe einer zweiten Person am Merge Request: ein Approve, das für
genau den aktuellen Stand gilt, nach der Anfrage von MergeWarden kommt und von einer berechtigten Person
stammt, die nicht selbst Autorin oder Autor ist
(ADR 261125-171148). Die Freigabe ist vom Entwurfsstatus unabhängig.

### Freigabe am Host

Die zweite Person gibt am Host mit dem eigenen Konto frei; MergeWarden hat dafür keinen
Befehl, und ein Agent kann kein Approve geben. Ob ein gültiges Approve vorliegt, erfährt ein Agent nur indirekt:
`pipeline.retry job=approval` wird ohne gültiges Approve verweigert (Verweigerungen zählen nicht zur
Grenze der Neustarts, stehen aber im Protokoll).

- GitHub: Pull Request, „Files changed“, „Review changes“, „Approve“, oder `gh pr review --approve`.
  Berechtigt sind `OWNER`, `MEMBER` und `COLLABORATOR`; zusätzlich muss die Person Schreibrecht
  haben: MergeWarden fragt für jede Person mit einem Approve für den aktuellen Stand (höchstens einmal
  je Aufruf) `GET repos/<repo>/collaborators/<login>/permission` und lässt `write`, `maintain` und
  `admin` zu (Feld `permission` oder `role_name`), denn ein `COLLABORATOR` kann nur lesen dürfen und
  ein `MEMBER` ist jedes Mitglied der Organisation. Voraussetzung ist ein Token, das Berechtigungen
  lesen darf (Recht zum Lesen der Mitarbeitenden des Repositorys, bei einem fein abgestuften Token
  `Metadata: read`, bei einem klassischen `repo`); schlägt die Abfrage fehl (401, 403, 404 oder
  unlesbar), zählt das Approve nicht. Für Anfragen bleibt es bei `author_association`. Den eigenen
  Pull Request kann man bei GitHub nicht freigeben.
- GitLab: Merge Request, Schaltfläche „Approve“. MergeWarden liest die Systemnotiz „approved this merge
  request“; berechtigt sind Mitglieder ab Developer, und ein Approve zählt nur, wenn es erteilt wurde,
  nachdem der Stand zum Kopf dieses Merge Requests geworden war. Diesen Zeitpunkt liefert die Version des
  Merge Requests mit diesem Stand, sonst dessen älteste Pipeline zu diesem Stand; ohne beides zählt kein Approve.

Ein neuer Push entwertet das Approve, und die Anfrage wird für den neuen Stand einmal neu gestellt.
Verlangt eine berechtigte Person Änderungen, lehnt die Prüfung ab, bis diese Person das zurücknimmt. Bei
jedem anderen Mangel (keine Anfrage, kein Approve, ein Approve für einen älteren Stand) wird gewartet.

### Einstellungen

Drei Schlüssel in `.mergewarden/config.json` stellen das ein. Sie werden aus dem Basis-Branch gelesen,
ein Agent kann sie in seinem Branch nicht lockern, und das Schema prüft sie:

- `code_approval`: `critical` (Vorgabe), `always` oder `off`. `always` verlangt das Approve für jeden
  Merge Request. `critical` verlangt es, wenn eine Quelle der Freigabepflicht trifft (siehe
  [Freigabepflicht aus Regeln](#freigabepflicht-aus-regeln)): kritische Pfade, eine Änderung der
  Konfiguration, das Label, eine Regel der Regeldatei, ein Urteil des Prüfers. Ebenso, wenn der Merge Request
  nicht von einem Branch eines Durchlaufs kommt (`mergewarden/<herkunft>-<ticket>`; ein Ad-hoc-Branch hat keinen
  Durchlauf), wenn die Abnahme entfällt (die Kriterien des Stands fehlen) oder wenn ein Kriterium als Bestand
  akzeptiert ist. `off` schaltet die Pflicht ab.
- `approval_polling`: `enabled` (Vorgabe `true`), `interval_seconds` (Vorgabe 60) und `timeout_minutes`
  (Vorgabe 60), je mindestens 1. Es bestimmt, ob der Broker eines Agentenlaufs (`mergewarden agent`)
  von selbst nach dem Approve fragt und den Job `approval` dann einmal neu startet. Das Polling endet mit
  dem Broker und belegt nie einen Runner. Bei `code_approval: off` fragt er nicht.
- `agent_pipeline_retry`: `enabled` (Vorgabe `true`), `max_per_head` (Vorgabe 3) und `jobs` (Vorgabe
  leer, also jeder fehlgeschlagene Job). Es begrenzt, was ein Agent über den Broker (`pipeline.retry`)
  in der Pipeline seines eigenen Merge Requests neu starten darf: nur fehlgeschlagene oder abgebrochene
  Jobs des aktuellen Stands, je Stand höchstens `max_per_head`-mal. Eine gefüllte Liste
  `{ "name": …, "max": … }` erlaubt nur diese Jobs, jeden höchstens `max`-mal. Den Job `approval` startet
  der Broker nur mit gültigem Approve. Kann der Host die bisherigen Versuche nicht nennen, verweigert der
  Broker den Neustart.

```json
{
  "code_approval": "critical",
  "approval_polling": { "enabled": true, "interval_seconds": 60, "timeout_minutes": 60 },
  "agent_pipeline_retry": { "enabled": true, "max_per_head": 3, "jobs": [{ "name": "tests", "max": 2 }] },
  "test_evidence": { "red_first": "warn", "mutation": "warn" }
}
```

Der vierte Schlüssel, `test_evidence`, gehört nicht zur Code-Freigabe: `red_first` und `mutation`, je
`off`, `warn` (Vorgabe) oder `block`, bestimmen, ob `finish` die Nachweispflicht durchsetzt (siehe
[Prüfungen](#prüfungen)).

### Befehle der Pipeline

Die Befehle der Pipeline (alle mit `--pr`, bei GitHub und bei GitLab):

```bash
mergewarden pipeline approval --pr 7
mergewarden pipeline gate --pr 7
mergewarden --role human pipeline retrigger --pr 7 --wait
```

`pipeline approval` ist die erste Stufe. Der Befehl liest die Einstellung und die Regeln aus dem Basis-Branch und
die berührten Pfade aus dem Diff, den `pipeline prepare` abgelegt hat, und postet die Anfrage einmal je
Stand. Er endet nur dann mit Erfolg, wenn keine Freigabe nötig ist oder ein gültiges Approve vorliegt; muss
gewartet werden oder wird abgelehnt, endet er mit Fehlerstatus und einem festen Satz, der den Grund nennt.
`pipeline gate` fällt weiterhin das Endurteil: Es liest die Freigabe ebenfalls und postet die Anfrage für
den Stand einmal, wenn die Pflicht besteht und keine Anfrage vorliegt (etwa weil erst das Gate die Lücke
sieht). Besteht die Pflicht, nennt es den Grund (kein Durchlauf, die Abnahme entfällt, Bestand akzeptiert).
Ohne `--pr` überspringt `pipeline gate` die Freigabeprüfung; die Vorlage muss `--pr` deshalb immer angeben.
Eine rote Pipeline hält `finish` auf; einen eigenen Schalter dafür gibt es nicht. Ein bereits gemergter
Merge Request hält `finish` nicht auf, wenn es der des Durchlaufs ist (gleiche Nummer) und er in den
Basis-Branch ging; ein anderer zählt nicht. Hat eine Person ihn von Hand geöffnet, kennt der Durchlauf keine
Nummer; dann muss der Merge nach dem Start des Durchlaufs liegen. Auch ein offener Merge Request muss der des
Durchlaufs sein und in den Basis-Branch zielen, sonst lehnt `finish` ab. Ein Branch ohne offenen und ohne gemergten
Merge Request hält `finish` ebenfalls auf (ADR 261201-194503). Vorgesehen ist trotzdem, erst `finish` auszuführen und dann zu mergen. Bei einem
gesicherten Durchlauf auf GitLab zählt die Pipeline des Code-Commits, nicht die des Kopfs; ändert der
Branch nur die Laufakte, lehnt `finish` ab (ADR 261207-115121).

Der Host startet bei einem Approve keine Pipeline, der Job `approval` bliebe also rot.
`mergewarden pipeline retrigger` startet nur diesen Job neu, und nur, wenn für den Stand ein gültiges
Approve vorliegt; sonst tut es nichts und sagt es. Die späteren Jobs laufen von selbst weiter, weil sie
von ihm abhängen. Ohne `--pr` nimmt der Befehl den Pull Request des Durchlaufs. Er ist Personen
vorbehalten (`--role human`, ebenso das MCP-Werkzeug `pipeline_retrigger`); ein Agent bittet seinen Broker.
Mit `--wait` fragt er im Abstand von `approval_polling` bis zum Zeitlimit nach, auch bei `enabled: false`; eine
Änderungsanforderung beendet das Warten sofort. Das Warten läuft lokal, nie auf einem Runner. Der Befehl
endet mit Erfolg, wenn er den Job gestartet hat oder nichts zu starten war, sonst mit Fehlerstatus. Bei
GitHub braucht das Token dafür das Recht für Actions; fehlt es, meldet das ein fester Satz mit dem Status
des Hosts.

Jeder Neustart steht im Protokoll `log.jsonl` des Durchlaufs als Zeile `pipeline.retry` mit Rolle, Job,
Stand, Nummer des Versuchs, Quelle (`agent`, `person`, `polling`) und Ergebnis (`restarted`, `refused`
mit Grund, `not_available`); Zeitleiste, Audit und Kennzahlen zeigen die Neustarts je Job und Stand. Ein
Neustart ohne Durchlauf (zum Beispiel für einen fremden Pull Request mit `--pr`) wird nicht protokolliert.

### Freigabepflicht aus Regeln

Im Modus `critical` ist die Code-Freigabe Pflicht, sobald mindestens eine dieser Quellen greift
(ADR 261126-104955). Innerhalb einer Auswertung und über die `update`-Aufrufe der Domäne hinweg kann
die Pflicht nur wachsen: Ein späterer Schritt senkt sie nie. Jeder CI-Job rechnet aber neu. Ein milderes Urteil
bei einer Wiederholung des Review-Jobs oder ein zwischen zwei Jobs entferntes Label kann die Pflicht
senken; der Anfragekommentar, den ein früherer Job für den Stand gepostet hat, bleibt stehen. Jeder Grund
nennt seine Quelle.

- Eingebaute kritische Pfade (dazu gehören `AGENTS.md`, `CLAUDE.md` und `CONTRIBUTING.md` samt ihren
  Sprachfassungen wie `AGENTS.de.md` in jedem Verzeichnis; außerdem `.vscode/tasks.json` (ein Task mit `runOn: folderOpen` startet beim Öffnen des Ordners ein Programm), `.devcontainer/`, `.gemini/`, `GEMINI.md`, `.codex/`, `.windsurf/`, `.windsurfrules`, `.continue/`, `.roo/`, `.roomodes`, `.clinerules`, `.cline/`, `.kiro/`, `.cursorrules` und `.zed/`; `.vscode/launch.json` zählt nicht, weil es erst läuft, wenn jemand das Debuggen startet) und `critical_paths` in `.mergewarden/config.json`: eine Liste von Mustern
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
Den Pfad `.workflow/freigabe.md` der Vorlage liest MergeWarden nicht. Fehlt die Datei, gibt es keine Regeln;
eine ungültige Zeile mit Kennung führt zu einem Fehler mit Ortsangabe. Jede Zeile hat die Form
`- <ID> (<Merkmale>): <Text>`; die Merkmale stehen durch Semikolon getrennt in der Klammer:

- `Plan`, `Code` (durch Komma getrennt): wann die Regel gilt; ohne Angabe für beides.
- `Paths: <Muster>, …`: Die Regel greift mechanisch und ohne Urteil, sobald eine geänderte Datei passt.
- `Exempt from <ID>: <Muster>, …` (statt `Plan` und `Code`): nimmt Pfade von der benannten Pfadregel aus. Eine
  Freistellung gilt nie gegen eingebaute Pfade, `critical_paths`, Label, Konfigurationsänderung, Größe,
  Budget, Binärdatei oder ein Urteil.
- `Mode: observe` oder `Mode: enforce` (Vorgabe `enforce`): Eine beobachtete Regel nennt ihre Treffer und verlangt nie eine Freigabe, siehe [Neue Regeln beobachten](#neue-regeln-beobachten).
- Eine Regel ohne `Paths` und ohne `Exempt from` ist eine verbale Regel und braucht das Urteil des Prüfers.

```markdown
- APPROVAL-01 (Plan, Code): Authentifizierung, Sitzungen, Tokens
- APPROVAL-02 (Code; Paths: db/migrations/**): Datenbank-Migrationen
- APPROVAL-03 (Code; Paths: src/auth/**): Auth-Code
- EXEMPT-01 (Exempt from APPROVAL-03: src/auth/generated/**): erzeugter Code
```

Hier ist APPROVAL-01 verbal, APPROVAL-02 und APPROVAL-03 sind Pfadregeln, und EXEMPT-01 nimmt erzeugten Code von APPROVAL-03
aus, nicht aber von APPROVAL-02. Eine Regel mit `Paths` bekommt kein Urteil; soll der Prüfer den Auth-Code
zusätzlich beurteilen, steht dafür eine eigene verbale Regel ohne `Paths` in der Datei.

`mergewarden approval-evaluate [--kind plan|diff] [--judgement <Datei>]` (MCP: `approval_evaluate`) zeigt
nur lesend, was die Änderung verlangt: Freigabe nötig, nicht nötig oder Urteil fehlt, mit den Gründen je Quelle
(Pfadregeln mit Kennung und höchstens zehn Pfaden) und den Konflikten. Regeln und Einstellungen kommen vom
Basis-Branch, die Dateien aus dem Diff. `--kind plan` ist eine reine Vorschau für den Plan; die Pipeline
wertet den Plan nicht aus, maßgeblich ist der Diff. Eine Urteilsdatei gilt nur für diesen Befehl; eine
Agentenrolle darf nur Dateien im Projekt oder im Laufverzeichnis angeben. Der Exit-Code ist 0, wenn die Auswertung
gelang, auch mit Konflikten; ein Fehler (ungültige Regeldatei, unlesbares Urteil, unbekannter Stand) endet
mit Fehlerstatus. Bei `code_approval: off` wird nichts gelesen.

Konflikte meldet MergeWarden selbst und ohne Modell, als Befund, der nicht blockiert: `MW-APPROVAL-001`
(Regeln untereinander: doppelte Kennung, gleiches Muster), `MW-APPROVAL-002` (eine Freistellung überschneidet
eine Regel, die sie nicht nennt; die Anforderung gilt) und `MW-APPROVAL-003` (das Urteil widerspricht der
Mechanik; die strengere Seite gilt). Ändert ein Diff die Regeldatei, prüft das Gate auch die neue Fassung aus
dem vorbereiteten Stand. Dafür braucht es das Revisionsobjekt lokal; ein flacher Checkout ohne den Commit
scheitert (als Abhilfe genügt `GIT_DEPTH: "0"`).

Der Anfragekommentar am Merge Request nennt die Gründe, einmal je Stand. `pipeline approval` und
`pipeline gate` enden mit Fehlerstatus, solange die Freigabe fehlt oder abgelehnt ist; sie enden mit
Erfolg, wenn keine Freigabe nötig ist oder ein gültiges Approve vorliegt. Das Urteil liest nur das Gate
(Stufe Final): Fehlt es oder gehört es zu einem anderen Stand, endet das Gate ohne Erfolg und nennt die
Regeln. Der Job `approval` (Stufe BeforeReview) liest es nicht und kennt nur die mechanischen Quellen.
Das Gate endet außerdem ohne Erfolg, wenn kein vorbereiteter Stand vorliegt. Eine geänderte
Binärdatei löst die Pflicht aus (`MANUAL-REVIEW-01`), weil niemand ihren Diff liest. Dasselbe gilt für
einen Symlink oder Submodul-Zeiger, der neu ist, sich ändert oder verschwindet (`MW-MODE-01`): Worauf er zeigt,
steht nicht im Diff. Dafür braucht `diff.patch` die Optionen aus der Vorlage unten. Farbe, ein externes Diff-Werkzeug oder `diff.relative`
würden den Diff für MergeWarden leer machen; ein Text ohne `diff --git`-Zeile bricht den Job ab. Ohne
`--submodule=short` und `--ignore-submodules=none` kann eine git-Einstellung die Änderung an einem Submodul
weglassen oder anders darstellen. Ohne `--no-renames` fehlt bei einem umbenannten Symlink die Angabe, dass
es ein Symlink ist.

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

- `fingerprint` muss mit dem vorbereiteten Stand übereinstimmen, also dem Wert, den `pipeline prepare --sha` bekam
  (GitHub: der Kopf-Commit des Pull Requests; GitLab: `CI_COMMIT_SHA`). Ein Urteil für einen anderen Stand
  zählt nicht.
- Jede verbale Regel braucht einen Eintrag, `applies` ist `true` oder `false`. Unbekannte Schlüssel sind ein
  Fehler; die Datei darf höchstens 1 MiB groß und kein Link sein. `reason` ist nur für Leser gedacht;
  MergeWarden wertet ihn nicht aus.
- Das Pipeline-Verzeichnis muss aus den Artefakten der früheren Jobs kommen, nie aus dem Branch. Eine Datei
  im Branch kann den Hash ihres eigenen Commits nicht tragen, und `.mergewarden/pipeline/` im Diff wäre
  ohnehin eine Konfigurationsänderung.
- Ein Projekt mit verbalen Regeln und ohne Erzeuger scheitert am Gate im Modus `critical` (fail-closed), bis
  es einen Review-Job ergänzt, der diese Datei schreibt, oder die verbalen Regeln streicht. Projekte, die nur
  Pfadregeln oder gar keine Regeln haben, sind nicht betroffen.

Der folgende Ausschnitt ist nur eine Skizze: Das Skript `./scripts/judge-approval-rules.sh` gibt es nicht.
Das Skript und die Namen der Stufen sind Platzhalter, die das Projekt durch seinen eigenen Erzeuger ersetzt.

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

Für GitLab liegt eine fertige Datei bei: [`templates/gitlab/mergewarden.gitlab-ci.yml`](../templates/gitlab/mergewarden.gitlab-ci.yml).
Damit wird jeder Merge Request ohne Agentenlauf geprüft. Ihre Jobs:

| Job | Aufgabe |
|-----|---------|
| `prepare` | Diff gegen den Ziel-Branch, Prüfziele, bei einem Branch `mergewarden/<Lauf>` die Abnahmekriterien |
| `approval` | bleibt rot, solange ein nötiges Approve fehlt; die teuren Jobs laufen dann nicht |
| `tests` | die Befehle aus `tests` und `checks` der Konfiguration des Ziel-Branches |
| `review` | je Prüfziel ein Aufruf von Claude Code |
| `evaluate` | fasst alles zum Kommentar am Merge Request zusammen |
| `gate` | entscheidet über die Freigabe |

Einrichtung:

1. Die Datei kopieren, am besten in ein eigenes CI-Projekt, auf das Ihr Projekt unter Einstellungen → CI/CD →
   „CI/CD-Konfigurationsdatei“ verweist. So kann ein Merge Request sie nicht ändern.
2. In der Datei `MERGEWARDEN_VERSION` und `MERGEWARDEN_SHA256` eintragen: eine Version nach 0.1.1 aus
   [mergewarden-releases](https://github.com/HenryJobst/mergewarden-releases/releases) und die Prüfsumme des Archivs `linux-x86_64` aus
   `SHA256SUMS`; die Signatur von `SHA256SUMS` prüfen Sie vorher (Abschnitt Einrichtung). Ohne beides bricht jeder Job mit einer Meldung ab.
3. Zwei maskierte CI-Variablen setzen: `MERGEWARDEN_GITLAB_TOKEN` (Project Access Token, Rolle Developer, Scope `api`; `CI_JOB_TOKEN`
   genügt nicht) und `CLAUDE_CODE_OAUTH_TOKEN`. Beide bekommen den Umgebungs-Scope `mergewarden` statt `*`: Dann erhalten nur die
   Jobs die Variablen, die sie brauchen. Der Job `tests` bricht ab, wenn er eines der beiden, `GITLAB_TOKEN`,
   `MERGEWARDEN_GITHUB_MERGE_TOKEN`,
   `MERGEWARDEN_GITLAB_MERGE_TOKEN`, `MERGEWARDEN_MERGE_TOKEN` oder `ANTHROPIC_API_KEY` sieht. Beschränken Sie auch Ihre übrigen geheimen Variablen
   so, dass `tests` sie nicht erhält; diese prüft die Vorlage nicht.
4. `MERGEWARDEN_TEST_IMAGE` auf ein Image setzen, in dem Ihre Tests laufen. `MERGEWARDEN_MODEL` und `MERGEWARDEN_EFFORT` bestimmen den
   Prüfer.

Nur der Job `tests` führt Code des Merge Requests aus: ohne `.git`, ohne Variablen außer `PATH`, `HOME` und `LANG`, mit Befehlen vom
Ziel-Branch. Leer ist dabei nur die Umgebung der Befehle: Die Variablen der Shell des Runners kann der Code über `/proc` lesen, deshalb
der Scope in Schritt 3. Er führt alle Befehle aus, unabhängig von `paths`. Ein roter Prüfschritt oder Test macht den Job rot, auch wenn späterer
Code die Ergebnisdatei überschreibt. Ein Prüfschritt, der selbst Code des Merge Requests lädt (Build-Skripte, Konfiguration eines
Linters), kann dennoch dazu gebracht werden, zu bestehen; dagegen hilft das Approve einer Person. Ohne
`CLAUDE_CODE_OAUTH_TOKEN` oder nach einem gescheiterten Prüfer bleibt das Gate zu.
Bei einem Branch ohne Abnahmekriterien verlangt der Standardmodus `critical` das Approve einer Person.

Nach dem Approve muss der Job `approval` neu starten; GitLab tut das nicht von selbst. Das übernimmt
`mergewarden --role human pipeline retrigger --pr <nummer>` (von Hand oder mit `--wait`) oder bei einem
Agentenlauf das Polling des Brokers. Für GitHub gibt es noch keine fertige Datei. Der Ausschnitt für GitHub
Actions enthält zwei Workflows: einen
für Pull Requests und einen, der auf Reviews reagiert (`pull_request_review`) und den Job neu startet:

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
      # mergewarden hier aus dem Release-Archiv installieren (siehe Einrichtung)
      - run: |
          git diff --submodule=short --ignore-submodules=none --no-renames --no-color --no-ext-diff --no-textconv --no-relative "origin/${{ github.base_ref }}...${{ github.event.pull_request.head.sha }}" > diff.patch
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

Der Trigger `pull_request_review` startet bei jedem eingereichten Review einen eigenen Workflow-Lauf; der
Workflow prüft über `retrigger` dasselbe Approve wie der Job und startet im Pipeline-Lauf zum Stand nur den
Job `approval` neu. Bei GitHub braucht das Token dafür das Recht `actions: write`. Der Ausschnitt ist eine
Vorlage und nicht gegen einen Runner erprobt. Für das Posten der Anfrage verwendet sie
`GITHUB_TOKEN`; ob eine Anfrage zählt, die ein Bot so postet, ist ungeprüft (Risiko: Bei GitHub
zählt nur ein Kommentar einer Person mit `author_association` `OWNER`, `MEMBER` oder `COLLABORATOR`).
Bis ein Durchlauf das belegt, verwendet man dafür das Token einer Person mit Schreibrecht. Beim Ausschnitt
für GitHub sind Installation von `mergewarden`, Caches und weitere Jobs (Prüfer, `pipeline evaluate`) Sache
des Projekts.

## Kennzeichnung und Geheimnisse

Jeder Text, den MergeWarden veröffentlicht, trägt in der ersten sichtbaren Zeile
den Hinweis, dass ein Agent ihn erzeugt hat:

```
> *Erzeugt von MergeWarden (KI-Agent) mit claude-sonnet-5.*
```

Den Modellnamen setzt MergeWarden nur, wenn er ihn kennt. Quelle ist die
Umgebungsvariable `MERGEWARDEN_MODEL`; ohne sie bleibt der Satz ohne Modellteil.
Ein geratenes Modell wäre schlimmer als ein fehlendes, weil Befunde danach
sortiert werden (ADR 261119-232955).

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
(ADR 261120-022552). Ohne Token, bei einer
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
`write_repository` und mit Ablaufdatum; ein Token einer Person macht sie zur Autorin des Merge
Requests und gewährt Zugriff auf ihr ganzes Konto. Beim Start prüft der Broker neben dem
Git-Zugang (`git ls-remote`) auch die API: Antwortet sie unter der genannten Adresse, und hat das
Token mindestens die Rolle Developer im Projekt oder in seiner Gruppe? Sonst bricht der
Start mit einem festen Satz ab, ohne Adresse und ohne Token.

```bash
export MERGEWARDEN_GITLAB_API=https://gitlab.example.com/api/v4
read -rs GITLAB_TOKEN
GITLAB_TOKEN=$GITLAB_TOKEN mergewarden agent gitlab:gitlab.example.com/gruppe/projekt#1 --role developer --non-interactive --time-limit 30 --harness claude-code --budget 2
```

**Grenze unter Linux und macOS:** Der Agent läuft unter derselben Benutzerkennung wie `mergewarden agent`.
`ps -E` (macOS) und `/proc/<pid>/environ` (Linux) zeigen die Umgebung, mit der ein Prozess gestartet wurde;
die Variable nachträglich im Prozess zu entfernen, hilft nicht. Deshalb startet sich `mergewarden agent` (ebenso
`broker start`) einmal neu, mit derselben Prozesskennung und ohne die Token-Variablen in der Umgebung. Das
Token wird über eine Datei ohne Namen übergeben, deren Nummer in `MERGEWARDEN_RELAUNCH_DESCRIPTOR` steht. Der neue
Start liest sie und leert sie; der Agent erbt nur eine leere Datei. Unter Linux verbietet MergeWarden dem
Agenten außerdem, den Speicher zu lesen. Unter macOS gibt es dafür keinen Schalter; dort verweigert das
Betriebssystem einem Prozess desselben Benutzers ohne root und ohne Debug-Berechtigung den Zugriff auf den
Speicher (`task_for_pid` schlägt fehl, geprüft auf macOS 27.0). Offen bleibt die Shell, die den Befehl gestartet hat: Hat sie das
Token mit `export` gesetzt, zeigt `ps -E` es dort weiterhin. Wer den Agenten laufen lässt, setzt das Token
deshalb nur für den einen Aufruf (`GITLAB_TOKEN=… mergewarden agent …`), nimmt ein Token mit kleinem Umfang
und Ablaufdatum und lässt den Agenten in einer Sandbox laufen, wenn er ihm nicht traut
(ADR 261122-104410, Nachtrag 2026-12-12).

**Grenze unter Windows:** Auch unter Windows schützt MergeWarden den Speicher nicht. Ein Prozess desselben
Benutzers, also auch der Agent, kann das Token aus der Shell lesen, die `mergewarden agent` gestartet hat, und
aus dem Startprozess selbst. Auch unter Windows steht das Token weder in der Befehlszeile noch in der
Umgebung, die der Agent erbt; für `git` liegt es in einer temporären Datei, die nur der Benutzer lesen kann.
Nehmen Sie ein Token mit möglichst wenigen Rechten und kurzer
Laufzeit, zum Beispiel ein Project Access Token der Rolle Developer mit Ablaufdatum in wenigen Tagen
(Architektur, Sicherheitszusagen je Betriebssystem).

Bei GitLab bedient der Broker Push, Merge Request (anlegen, finden, aktualisieren),
Löschen des Branches, Pipeline, Zeiterfassung, Statuskommentar, GitLab-Tickets sowie Kommentare am
Merge Request, Diskussions-Threads und den Schutz des Zielbranches; `finish` hat dort dasselbe
Thread- und Schutz-Gate wie bei GitHub. Ein Thread ist eine allgemeine Diskussion ohne Position
im Diff. Ein Merge Request eines Forks mit gleichem Branch-Namen zählt nicht als der des Durchlaufs.
Die Pipeline-Befehle mit `--pr` funktionieren nur mit GitHub, außer `pipeline approval`, `pipeline gate` und
`pipeline retrigger`, die auch mit GitLab funktionieren (siehe „Code-Freigabe“).

Mit `draft_pull_requests: true` in der Konfiguration entsteht ein Merge Request als Entwurf
(`Draft: ` im Titel; bei GitHub das Feld `draft`), und jeder neue Stand von `open-mr` macht ihn
wieder zum Entwurf. Der Entwurf ist eine Merge-Sperre am Host: Solange er besteht, lässt der Host das
Mergen nicht zu. Aufheben darf ihn nur eine Person: `finish` hebt den Entwurf auf, nachdem das
Gate bestanden ist, und `confirm-merge-ready` tut es, wenn der Merge Request schon besteht. Ein Agent
hat dafür weder das Recht noch eine Operation. Misslingt das Aufheben, bleibt der Durchlauf abgeschlossen, ein
fester Satz meldet es, und die Person hebt den Entwurf am Host auf
(ADR 261125-140435). Die Code-Freigabe durch ein Approve am Host
ist davon unabhängig (siehe „Code-Freigabe“). In einem Probelauf gegen GitLab waren Push, Merge Request und
das Löschen des Branches erfolgreich; das Löschen schloss den offenen Merge Request. Das Token
hatte `api` und `write_repository`; ob `api` allein reicht, ist offen
(ADR 261123-234907). Die Dateien des aktuellen
Durchlaufs behandelt `open-mr` nicht als fremd. Liegen unter der Laufwurzel weitere, unversionierte
Laufverzeichnisse, bricht `open-mr` mit `UNEXPECTED-FILES-01` und „im Arbeitsbaum liegen Dateien, die der Durchlauf nicht
geschrieben hat“ ab, es sei denn, das Projekt ignoriert sie (`.mergewarden/` in `.gitignore` oder
`.git/info/exclude`).

## Broker

`mergewarden broker start <ticket>` startet den Broker einer Aufgabe: den einzigen
Prozess, der das Token halten soll. Er prüft Durchlauf, `origin` und die Variable des
Tokens, bevor er etwas anlegt, und meldet jeden Mangel in einer Zeile ohne Token
und ohne Adresse. Danach sperrt er die Aufgabe, schreibt „Broker läuft.“ und
beantwortet die Anfragen aus `broker/requests/` im Laufverzeichnis, bis
`broker.stop` kommt. Ein zweiter Broker für denselben Durchlauf scheitert mit einer
Zeile, die den Prozess aus der Sperrdatei als ungeprüft nennt. Welche Operationen
es gibt und wie die Dokumente aussehen, steht in
ADR 261121-003753 und im Schema
`docs/schema/broker.schema.json`.

`mergewarden agent <ticket> --role <rolle> -- <befehl…>` startet Broker und
Agent zusammen: Der Befehl prüft dasselbe wie `broker start`, fragt den Host mit
`git ls-remote`, ob er die Anmeldung annimmt, und startet den Befehl ohne
`GITHUB_TOKEN`, `GITLAB_TOKEN`, `GH_TOKEN`, `GIT_ASKPASS`, `SSH_AUTH_SOCK`,
`GIT_CONFIG_*` und die Askpass-Variablen in der Umgebung; gesetzt sind
`MERGEWARDEN_ROLE` und `MERGEWARDEN_STATE_FILE`. Mit dem gestarteten Befehl enden auch
der Broker und die Prozessgruppe des Agenten. Die Rolle ist Pflicht
(`--role` oder `MERGEWARDEN_ROLE`), auch für `broker start`. Erlaubt sind
`analyst`, `developer`, `reviewer` und `tester`; ein Analyst liest nur, ein Reviewer
schreibt Threads und Kommentare, ein Tester schreibt Tests und führt sie aus, ein Entwickler pusht und veröffentlicht
(ADR 261122-104410).

Das Ticket lässt sich weglassen: Dann gilt der Durchlauf, den `status` an derselben Stelle zeigt, also der aus
`--run`, der des Branches oder der einzige im Verzeichnis. `agent` nennt ihn vor dem Start auf stderr. Gibt es keinen
oder mehrere, startet nichts.

Mit `--start` legt `agent` den Durchlauf vorher an, mit denselben Prüfungen und Hinweisen wie der Befehl `start`:

```bash
mergewarden agent --start github:owner/repo#42 --role developer -- <befehl…>
mergewarden agent --role reviewer -- <befehl…>
```

`--start` braucht das Ticket. Gibt es zu diesem Ticket schon einen offenen Durchlauf, hat der Schalter keine Wirkung, und
der Agent arbeitet in diesem weiter; derselbe Aufruf lässt sich also wiederholen. Nach einem abgebrochenen Durchlauf legt
`--start` einen neuen an, wie `start`. Rolle, Limits, Harness und Zugang zum Host prüft `agent` zuerst: Scheitert eine
dieser Prüfungen, entstehen weder Branch noch Laufakte. Liegt der Durchlauf in einem Branch, der nicht ausgecheckt ist,
lehnt `--start` ab wie `start` und nennt `mergewarden resume <Ticket>`.

Eine Agentenrolle erreicht den Host nur über diesen Broker: `open-mr`, `close`
und `pipeline-status` brechen ohne laufenden Broker mit einem Satz ab, der
`mergewarden agent` nennt, und Threads, Branch-Schutz, Zeit und
Statuskommentar gehen ebenfalls über ihn. Wer als Person arbeitet, gibt
`--role human` an; ohne `--role` gilt `developer`
(ADR 261122-162820).

Arbeitet ein Agent mit `MERGEWARDEN_STATE=broker`, führt der Broker dessen Befehle auf dem Host aus, und git startet
dabei keine Programme aus der Konfiguration des Projekts: weder Hooks noch `fsmonitor` noch Filter. Das gilt auch für
einen von Hand gestarteten Broker ohne Sandbox. In der Sandbox führt der Klon den `pre-commit` vor `open-mr` aus
([Hooks und Filter](sandbox.de.md#hooks-und-filter-des-projekts)); ohne Sandbox läuft er auf diesem Weg nicht. Ohne die
Variable laufen Hooks wie bei jedem `git commit`.

Projekte mit Git-Filtern wie Git LFS sollten diesen Weg deshalb nicht nutzen: Der Commit entstünde ohne den Filter. Die
Sandbox lehnt solche Projekte beim Start ab, ein Broker von Hand nicht.

### Ohne Terminal laufen

Ein Skript, ein Cron-Job oder ein CI-Runner startet einen Durchlauf mit
`--non-interactive`; der Exit-Code zeigt, was geschehen ist:

`mergewarden agent <ticket> --role developer --non-interactive --time-limit 120 -- <befehl…>`

`--time-limit` ist Pflicht: ganze Minuten von 1 bis 1440, ohne Standardwert. Ohne
Limit, mit einem Limit außerhalb der Grenzen und mit einem Limit ohne
`--non-interactive` bricht der Befehl ab, bevor etwas startet. Der Befehl des Agenten
bekommt kein Terminal (`stdin` kommt aus `/dev/null`); ist die Zeit um, wird er
beendet. Den Ausgang liest MergeWarden aus der Phase des Durchlaufs, nicht aus dem, was der
Agent ausgibt.

| Code | Bedeutung |
| --- | --- |
| 0 | Der Merge Request ist veröffentlicht (oder der Durchlauf ist abgeschlossen) |
| 1 | Fehlgeschlagen: Der Befehl endete mit einem Fehler, auch wenn der Durchlauf den Merge Request erreicht hat, der Durchlauf ist nicht lesbar, oder er steht in der Phase `merge-request` ohne veröffentlichten Merge Request (etwa nach abgelehntem `open-mr`) |
| 3 | An einem Gate pausiert: Ein Mensch muss den Plan freigeben, eine Eskalation entscheiden oder am Haltepunkt den Diff bestätigen |
| 4 | Das Limit (Zeit oder Budget) ist erschöpft, ohne dass der Durchlauf ein Gate oder den Merge Request erreicht hat |

Der Code 2 bleibt der Argumentprüfung vorbehalten. Eine Zeile auf `stderr` nennt Ausgang, Phase und
wie der Befehl geendet hat. Der Schalter gibt nichts frei: Freigaben bleiben Handlungen
eines Menschen, und `--role human` bleibt für `agent` verboten. Ohne
`--non-interactive` gilt wie bisher der Exit-Code des Befehls
(ADR 261123-072648).

### Claude Code als Agent

Statt eines eigenen Befehls startet MergeWarden Claude Code selbst:

`mergewarden agent <ticket> --role developer --non-interactive --time-limit 120 --harness claude-code --budget 5`

`--harness` ersetzt den Befehl hinter `--` (beides zusammen ist ein Fehler),
verlangt `--non-interactive` und `--budget` (Dollar, größer als 0) und kennt
`claude-code` und [`opencode`](#opencode-als-agent); `pi-dev` und `aider-desk` lehnt der Befehl ab. Beide laufen in der
[Sandbox](sandbox.de.md), die Sie einmal [einrichten](#sandbox-einrichten). Schaltet das Projekt sie für Claude Code ab,
prüft der Befehl vor dem Start, dass `claude` im `PATH` steht und dass eine Anmeldung da ist
(`CLAUDE_CODE_OAUTH_TOKEN`, `ANTHROPIC_API_KEY` oder `~/.claude/.credentials.json`; unter
macOS liegt sie in der Keychain und wird nicht geprüft); fehlt etwas, benennt eine Zeile
das Fehlende, ohne einen Wert, und nichts wird angelegt. Der Aufruf ist `claude -p` mit
`--permission-mode acceptEdits`, dem Budget und den erlaubten Werkzeugen `Bash(mergewarden:*)`, `Bash(mv *)`,
`Grep` und `Glob`. Mit `mv` verschiebt der Agent Dateien und benennt sie um; Claude Code lehnt es weiterhin ab,
eine Datei zu verschieben, deren Lesen verboten ist, oder auf eine Einstellungsdatei zu verschieben
(ADR 261212-171142). `Grep` und `Glob` sind eine lesende Suche ohne Shell
(ADR 261123-092214). `acceptEdits` erlaubt dem Agenten Änderungen an Dateien im Arbeitsordner (er legt
den Plan und die Änderung selbst an) und verweigert den Rest; `--permission-mode dont-ask`
verweigert auch das, `--permission-mode auto` lässt Claude Code selbst entscheiden.
Der Aufruf übernimmt nichts aus den Dateien und Erweiterungen des Aufrufers (Umgebungsvariablen von Claude Code
und verwaltete Einstellungen des Systems bleiben unberührt): `--strict-mcp-config` (keine MCP-Server,
auch keine claude.ai-Connectors), `--setting-sources ""` (keine Einstellungsdateien, auch nicht die des
Repositorys, weil der Agent sie ändern kann), `--disable-slash-commands` (keine Skills) und
`--settings` mit dem Schutz aus `init` als JSON. Außerdem ist Auto-Memory abgeschaltet
(`CLAUDE_CODE_DISABLE_AUTO_MEMORY=1`), und eine `CLAUDE.md` wird ohne Einstellungsquellen nicht geladen. Keine
Option lockert das; im Protokoll steht vor dem Start
der Eintrag `agent.config` (ADR 261212-123402).
`--model <NAME>` wählt das Modell (`--model haiku`), `--effort <STUFE>` den Aufwand (`low`, `medium`,
`high`, `xhigh`, `max`); ohne die Schalter gilt die Modellkategorie der Rolle (siehe „Modell und
Aufwand je Rolle“ unten). Das Verzeichnis des `mergewarden`-Binaries steht beim Agenten vorn im `PATH`,
und der Startprompt gibt ihm den Auftrag seiner Rolle, nennt Werkzeuge, Arbeitsordner und
Laufverzeichnis (siehe „Prompts je Rolle“ unten). Das Ergebnis von
`claude` geht unverändert auf `stdout`, auf `stderr` stehen der Ausgang des Durchlaufs, die
Kosten und die Aktionen, die Claude Code nicht ausführen durfte.

Den Exit-Code bestimmt weiter die Phase des Durchlaufs. Ein Fehler des Aufrufs oder ein
Ergebnis, das sich nicht lesen lässt, ergibt 1; ein erschöpftes Budget ergibt 4, es sei
denn, der Durchlauf steht am Merge Request (0) oder an einem Gate (3). Verweigert Claude
Code auch nur eine Aktion (Blockade), endet der Befehl mit 1, selbst am Merge Request;
die Zeile auf `stderr` nennt die Aktionen. Blockade und erschöpftes Budget zusammen
ergeben 1.

**Risiken.**

- Der Modus verweigert, was nicht erlaubt ist. Er schützt aber nicht davor, dass ein Text im
  Ticket oder im Code den Agenten zu etwas Erlaubtem überredet. Mit `acceptEdits`
  gehört dazu, Dateien im Arbeitsordner zu ändern und Dateibefehle der Shell dort
  auszuführen (geprüft: `echo > datei` läuft, `curl` und `git` nicht). Der Agent kann
  alle `mergewarden`-Befehle seiner Rolle ausführen.
- `bypassPermissions` wird nicht verwendet und lässt sich nicht wählen.
- Der Agent läuft mit der Markierung `MERGEWARDEN_AGENT_RUN=1` und kann die Rolle `human` nicht annehmen
  (siehe „Freigaben“). `agent` nimmt Prozesse auf, die sich vom Agenten lösen, und beendet sie am Ende des
  Laufs (Linux: Subreaper; Windows: benannter Job). Unter macOS gibt es dafür keinen Weg.
- Der Agent läuft in einer virtuellen Maschine; Einrichtung und Grenzen stehen unter [Sandbox](sandbox.de.md). Schaltet
  das Projekt sie mit `sandbox.off` ab, läuft er mit dem `HOME` des Aufrufers, mit dessen Dateien und Keychain. Die
  gefilterte Umgebung hält dann nur Tokens des Hosts fern.
- Das Budget kann überschritten werden: Claude Code bricht erst nach Abschluss eines Zugs ab
  und der Aufruf kostet dann mehr als angegeben.
- Probelauf mit einem kleinen Modell und knappem Budget (`mergewarden agent` für Analyse und Plan,
  Umsetzung, Review, Merge Request und `close`): Die Agenten hielten die
  Regeln ihrer Rolle ein. Ein gemischter Bash-Befehl (`ls && git …`) wurde jedes Mal verweigert und
  kostete Züge. Ein Durchlauf mit einer `criteria.json` ohne Verbindlichkeit blieb stehen, weil der
  Prompt vorhandene Dateien nicht ändert; ein Mensch muss die Datei ersetzen
  (ADR 261123-092214, ADR 261124-213406).

### OpenCode als Agent

Mit `--harness opencode` startet MergeWarden OpenCode, und zwar nur in der Sandbox:

`mergewarden agent <ticket> --role developer --non-interactive --time-limit 120 --harness opencode --model openrouter/deepseek/deepseek-v4.1-flash-1214 --budget 2`

Sie wählen Anbieter und Modell: OpenRouter, Anthropic oder DeepSeek mit dem eigenen API-Schlüssel oder, über
`--harness-config`, einen anderen Anbieter, ein Gateway wie LiteLLM oder ein Modell im lokalen Netz. Vorher richten Sie das
Image mit `mergewarden sandbox-setup --harness opencode` ein. Exit-Codes und Gates sind dieselben wie bei Claude Code. Bei
OpenRouter bleiben Anbieter gesperrt, die mit Ihren Eingaben trainieren, bis das Projekt auf dem Basis-Branch
`openrouter.allow_training` auf `true` setzt. Einrichtung, Konfigurationsdatei, Kosten und Grenzen stehen unter
[Sandbox, OpenCode](sandbox.de.md#opencode).

### Modell und Aufwand je Rolle

Eine Rolle verweist auf eine Modellkategorie, nie direkt auf ein Modell; welches Modell und welcher
Aufwand dahinterstehen, legt eine Tabelle fest. Eingebaut sind drei Kategorien: `fast`
(`haiku`/`low`), `standard` (`sonnet`/`medium`) und `thorough` (`sonnet`/`high`). Jede Rolle nutzt
`standard`, solange das Projekt nichts anderes sagt. Ein Projekt ändert das im Schlüssel `agents` von
`.mergewarden/config.json`, gelesen aus dem Basis-Branch:

```json
{
  "agents": {
    "categories": {
      "standard": { "model": "sonnet", "effort": "medium" },
      "thorough": { "model": "opus", "effort": "high",
                      "by_harness": { "claude-code": { "model": "claude-opus-5" } } }
    },
    "roles": { "reviewer": "thorough" }
  }
}
```

- `categories` ersetzt die eingebaute Tabelle vollständig; was dort fehlt, gibt es nicht. Ohne
  `standard` muss `roles` alle vier Rollen nennen, sonst bricht das Lesen der Konfiguration ab.
- `roles` kennt `analyst`, `developer`, `reviewer` und `tester` und nennt nur Kategorien der geltenden Tabelle;
  ein anderer Schlüssel oder eine unbekannte Kategorie bricht das Lesen der Konfiguration ab.
- `model` ist ein Alias oder eine feste ID. Geprüft wird nur, dass der Name nicht leer ist, nicht mit
  `-` beginnt und weder Leerraum noch Steuerzeichen enthält. Ein Alias kann vom Anbieter neu zugeordnet werden. `effort`
  ist `low`, `medium`, `high`, `xhigh` oder `max`.
- `by_harness` gibt je Harness (`claude-code`, `opencode`, `pi-dev`, `aider-desk`) einen eigenen
  Modellnamen und, wenn gewünscht, einen eigenen Aufwand (`effort`); ohne Eintrag gilt `model`.

Vorrang: `--model` und `--effort` (jeder für sich) gehen der Kategorie der Rolle vor, und diese geht der
eingebauten Tabelle vor. Für OpenCode gilt die eingebaute Tabelle nicht: Das Modell kommt aus `--model` oder aus der
Tabelle des Projekts und heißt `<Anbieter>/<Modell>`, und einen Aufwand bekommt OpenCode nur aus `--effort` oder
`by_harness.opencode.effort`. Eine Änderung unter `.mergewarden/`
braucht die Code-Freigabe (`CONFIG-CHANGE`) (ADR 261201-084415). Der Agent
bekommt das gewählte Modell als `MERGEWARDEN_MODEL`, und ein veröffentlichter Text nennt es.

### Prompts je Rolle

Der Startprompt hängt von der Rolle (`--role analyst|developer|reviewer|tester`) und der
Ausgabesprache des Projekts (`prompts.output_language`, nicht `--lang`) ab. Er enthält den Auftrag der Rolle in
den Formaten und Befehlen von
MergeWarden (ADR 261124-213406):

| Rolle | Auftrag |
| --- | --- |
| `analyst` | `analysis.json` und `criteria.json` anhand des Tickets; keine Fragen an den Menschen, sondern `questions` in der Analyse |
| `developer` | Plan (`plan.md`), Umsetzung test-getrieben, Tests mit `mergewarden test`, Veröffentlichen mit `open-mr`; fehlen Analyse oder Kriterien, schreibt er sie zuerst; mit Tester zuerst Stubs und `interfaces.json`, Abschluss mit `skeleton-done` |
| `reviewer` | Review (`findings.json`, `mergewarden review`) und Abnahme (`acceptance.json`), ohne Code zu ändern; in der Stufe `interface-review` das Schnittstellen-Review (`interface-review.json`, `mergewarden interface-review`) |
| `tester` | Tests zu den Kriterien in eigenen Dateien gegen die Stubs, ohne Stubs oder Produktionscode zu ändern; Abschluss mit `tests-done` |

Alle vier prüfen ihre Dateien vorab (`status`, `check-plan`), halten an den Gates an und
schließen mit einem Ergebnisbericht. Die Beispiele in den Prompts sind die des Parsers: Ein Test
liest sie aus den Standardtexten und lässt die echten Adapter sie prüfen.
Nach einer Nacharbeit ergänzt MergeWarden beim Entwickler den gespeicherten Grund als zitierten
Text; Analyst und Reviewer erhalten diesen Zusatz nicht.

**Prompts je Projekt.** Ein Projekt kann den Standardtext einer Rolle ergänzen oder ganz ersetzen.
Alle Dateien liegen unter `<rules-dir>/prompts/` (standardmäßig `.mergewarden/prompts/`) und werden aus dem
Basis-Branch gelesen (`--config-branch`), nie aus dem Arbeitsbaum: Ein Agent, der unter `acceptEdits`
Dateien schreibt, ändert damit nicht den Prompt späterer Durchläufe. Seine Änderung gilt erst nach dem
Merge.

| Datei | Wirkung |
| --- | --- |
| `append.md` | Ergänzung für jede Rolle |
| `<rolle>.append.md` | Ergänzung nur für diese Rolle, zusätzlich zur ersten |
| `<rolle>.md` | ersetzt den Standardtext der Rolle ganz |
| `--prompt-append <TEXT\|@DATEI>` | Ergänzung nur für diesen Start von `mergewarden agent`; wird nicht gespeichert |

Der Prompt entsteht in dieser Reihenfolge: Standardtext (oder Ersetzung), ein Satz zur Ausgabesprache,
`append.md`, `<rolle>.append.md`, der Zusatz des Aufrufs, dann die Schlussregeln des Standardtexts (an den
Gates anhalten, Ergebnisbericht). Die Ergänzungen stehen also vor den Schlussregeln, und diese behalten das
letzte Wort. Jede Ergänzung steht unter einer festen Überschrift („Projektvorgaben“, „Projektvorgaben der
Rolle“, „Zusatz für diesen Lauf“) mit dem Hinweis, dass sie die Regeln ergänzt und nicht ersetzt.
Widerspricht ein späterer Text einem früheren, gilt der spätere. Die Ergänzungen gelten auch dann, wenn ein
Projekt den Standardtext ersetzt. Pflichtschritte erzwingt weiter die Zustandsmaschine; eine Ergänzung
kann sie nicht umgehen, wohl aber den Agenten falsch anleiten.

Zu jeder Datei kann es eine Fassung je Sprache geben: `append.fr.md`, `developer.fr.append.md`,
`developer.fr.md`. Für jede Ebene gilt: Gibt es `<name>.<tag>.md`, gilt diese Datei, sonst `<name>.md`,
sonst bei Ergänzungen nichts und bei der Ersetzung der Standardtext. Die Datei für die Sprache
ersetzt die neutrale; beide werden nie zusammen eingefügt. Wer nur einen Satz Prompts pflegen will, legt
nur die neutralen Dateien an. Ein Fehler in der gewählten Datei beendet den Start auch dann, wenn die
andere Fassung gültig wäre. Eine Datei `<name>.append.md`, deren `<name>` keine Rolle ist, wird nicht
gelesen; der Start nennt sie in einer Hinweiszeile.

Platzhalter: In einer Ersetzung sind `{ticket}`, `{role}` und `{directory}` Pflicht, `{request}` und
`{language}` sind erlaubt. In einer Ergänzung sind `{ticket}`, `{role}`, `{directory}` und `{request}`
erlaubt, keiner ist Pflicht. Ein unbekannter Platzhalter, ein fehlender Pflichtplatzhalter, mehr als
10 KB je Datei oder Option und ein Text, der kein gültiges UTF-8 ist, beenden den Start mit einer Zeile, die die Quelle
nennt, bevor ein Token gelesen oder ein Prozess gestartet wird. Beim Zusatz des Aufrufs gilt ein Wert, der
mit `@` beginnt, als Dateiname. Den Zusatz kann nur setzen, wer den Start auslöst, nicht der Agent. Im Protokoll
(`log.jsonl`) und in der Prüfunterlage steht nur seine Größe und Prüfsumme, nie der
Text. Der MCP-Server hat dafür keinen Parameter, weil er keinen Agenten startet; die Projektdateien
wirken bei CLI und MCP-Server gleich.

**Ausgabesprache.** Die Sprache, in der der Agent Plan, Befunde, Abnahme, Schnittstellen-Review,
Ergebnisbericht und Commit-Texte schreibt, steht in der Projektkonfiguration, nicht in `--lang`:

```json
{ "prompts": { "output_language": "de" } }
```

Vorgabe ist `en`. Erlaubt ist jedes Sprach-Tag (`en`, `de`, `fr`, `pt-BR`, …). Jeder Prompt enthält einen
festen Satz, der diese Sprache nennt, auch bei einer Ersetzung; eine Ersetzung kann ihn mit `{language}` an
eine eigene Stelle setzen. Den Standardtext gibt es auf Deutsch und Englisch: Bei `de` (und `de-AT`
usw.) gilt der deutsche, bei jedem anderen Tag der englische. Das Tag ist auch die `<sprache>` in den
Dateinamen. `--lang` und `MERGEWARDEN_LANG` bestimmen nur noch die Ausgaben von MergeWarden selbst (Hilfe,
Status, Fehler).

**Achtung, geänderte Vorgabe:** Projekte, die bisher mit `--lang de` liefen, bekommen ohne Konfiguration
jetzt englische Prompts und englische Artefakte. `"output_language": "de"` stellt das bisherige Verhalten wieder her.

Zum Anpassen genügt meist eine Ergänzung. Wer einen Standardtext trotzdem ersetzen will, kopiert ihn aus
`crates/mergewarden_adapters/src/harness_claude_code/prompts/` (Bausteine `head`, `analysis`, `plan`,
`skeleton`, `reviewer`, `interface-review`, `tail` je Sprache) und ändert ihn.

### Rollen der Reihe nach

`mergewarden agent` startet genau eine Rolle. Nach jedem Agentenlauf ruft ein Host `mergewarden advance`
auf (MCP: `advance`). Der Befehl tut den nächsten Schritt, den die aufrufende Rolle darf, oder sagt, wer dran ist:

- In der Umsetzung, wenn nichts fehlt und die Rolle das Recht zum Veröffentlichen hat (Entwickler, Mensch):
  derselbe Weg wie `open-mr`, mit denselben Prüfungen und demselben Ergebnis.
- Fehlt etwas, nennt er alle Punkte mit der Rolle je Punkt, wie `status`. Mit `diff_review_before_mr` steht
  nur die Bestätigung durch einen Menschen aus; `advance` veröffentlicht dann nie.
- In den übrigen Phasen nennt er den nächsten Befehl und die Rolle, die ihn geben darf (Planfreigabe,
  `finish`, `answer`, die Abschlussbefehle der Tester-Stufen), und führt nichts aus.
- Meldet er nur, schreibt er nichts ins Protokoll.

Der Exit-Code ist 0, wenn `advance` einen Schritt ausgeführt hat oder nichts mehr zu tun ist. Er ist 3,
wenn der Durchlauf auf einen Schritt wartet, den `advance` nicht selbst ausführt, und 1 bei einem Fehler. Ein Host
ruft die Rollen also in dieser Schleife auf, bis der Code nicht mehr 0 ist:

```bash
mergewarden agent --start 42 --role developer --non-interactive --time-limit 60 --harness claude-code --budget 5
mergewarden agent --role reviewer --non-interactive --time-limit 60 --harness claude-code --budget 5
mergewarden --role developer advance
```

`advance` führt `mutate` nicht aus: Der Nachweis steht standardmäßig auf `warn` und blockiert nichts; mit
`block` schreibt der Entwickler (oder ein Mensch) die Mutante und ruft `mutate` selbst auf. Der Reviewer darf
`mutate` nicht aufrufen.

## Abhängigkeiten ändern

Ein Plan kann ein Paket hinzufügen, entfernen oder auf eine andere Version setzen. Der Agent braucht dafür
kein freies `npm` oder `cargo`: Er ruft `mergewarden deps` auf, und MergeWarden führt den Paketmanager aus,
nur für die Pakete, die der freigegebene Plan nennt (ADR 261212-160628).

### Ökosysteme einrichten

Die Ökosysteme stehen unter `dependencies` in `.mergewarden/config.json`. MergeWarden liest sie, wie auch
`tests`, aus dem Basis-Branch; eine Änderung im Branch des Durchlaufs gilt für diesen Durchlauf nicht. Das
Beispiel nutzt für `frontend` das Preset `npm` und beschreibt für `tools/intern` ein eigenes Ökosystem mit
einer privaten Registry:

```json
{
  "dependencies": [
    {"name": "npm", "preset": "npm", "directory": "frontend"},
    {
      "name": "intern",
      "directory": "tools/intern",
      "manifest": "package.json",
      "lockfile": "package-lock.json",
      "add": ["npm", "install", "--ignore-scripts", "--allow-git=none", "--save-exact", "{package}@{version}"],
      "remove": ["npm", "uninstall", "--ignore-scripts", "--allow-git=none", "{package}"],
      "update": ["npm", "install", "--ignore-scripts", "--allow-git=none", "--save-exact", "{package}@{version}"],
      "registries": ["npm.example.com"],
      "name_chars": "abcdefghijklmnopqrstuvwxyz0123456789-._~@/",
      "env": ["NPM_TOKEN"],
      "lock_has_urls": true,
      "lock_url_keys": ["resolved"],
      "lock_link_key": "link",
      "lock_entries_key": "packages",
      "config_files": [".npmrc"]
    }
  ]
}
```

Für `intern` steht in `tools/intern/.npmrc` im Basis-Branch `registry=https://npm.example.com/` und
`//npm.example.com/:_authToken=${NPM_TOKEN}`; npm setzt den Wert der Variablen selbst ein. Kürzer geht es mit
dem Preset: `{"name": "intern", "preset": "npm", "directory": "tools/intern", "registries": ["npm.example.com"],
"env": ["NPM_TOKEN"]}`. Jedes Feld, das ein Eintrag selbst nennt, ersetzt den Wert des Presets.

#### Felder

Die Felder:

- `name`: der Name in der Planzeile, aus `a`–`z`, `0`–`9`, `-` und `_`, je Datei nur einmal.
- `preset`: `npm`, `pnpm`, `yarn`, `cargo` oder `go`. Ein unbekannter Name ist ein Fehler, der die bekannten nennt.
- `directory`: wo die Befehle laufen, relativ zur Projektwurzel (Vorgabe `.`).
- `manifest` und `lockfile`: relativ zu `directory`. `manifest` ist Pflicht. Ohne `lockfile` genügt ein
  geändertes Manifest, und die Host-Prüfung entfällt; die Ausgabe sagt das.
- `add`, `remove`, `update`: Programm und Argumente mit den Platzhaltern `{package}` und `{version}`, ohne
  Shell. Eine leere Liste heißt: Diese Aktion gibt es nicht. Ein Platzhalter an der Stelle des Programms ist
  ein Fehler.
- `registries`: die Hosts, auf die jede geprüfte Quelle im Lockfile zeigen muss. Ein Eintrag darf einen Pfad
  tragen (`github.com/rust-lang/crates.io-index`) und lässt dann nur diesen Pfad und was darunter liegt zu.
  Schema, Port, `@`, `%` und `..` gehören nicht hinein.
- `name_chars`: die Zeichen, die Paketname und Version enthalten dürfen; Pflicht. Dazu gelten feste Regeln:
  Ein Name beginnt mit einem ASCII-Buchstaben, einer Ziffer oder `@`, hat danach kein `@` und nirgends `:`.
  Ein Bereich als Version wird abgelehnt, eine Teilversion nicht (siehe [Plan und Befehl](#plan-und-befehl)).
- `name_form`: `package` (Vorgabe) oder `path`. `package` ist ein Paketname aus einer Registry (`serde`,
  `@types/node`), `path` ein Pfad aus Segmenten mit einem Host davor, wie der Modulpfad von Go
  (`golang.org/x/text`): Er hat mindestens zwei Segmente, und das erste enthält einen Punkt. Kein Segment ist leer,
  enthält `:` oder `@` oder endet auf `.`. `..`, ein Anfang mit `/` und eine URL sind nie ein Name.
- `set_env`: Variablen, die der Befehl mit genau diesem Wert bekommt, was auch immer der Host oder das Projekt
  sagt (Name: Wert). Damit legt ein Preset die Quelle fest, wenn das Lockfile keine URLs hat (`GOPROXY` bei go).
  Ein Name darf nicht zugleich unter `env` stehen. Ein eigenes `set_env` ersetzt das des Presets als Ganzes.
- `env`: die Variablen, die der Befehl vom Host bekommt, zusätzlich zu denen eines Testbefehls. Die Liste
  nennt nur ihre Namen. Werte ab 8 Zeichen erscheinen in der Ausgabe als `<REDACTED>`. `HOME` und die übrigen
  Home-Variablen zeigen immer auf ein frisches, leeres Verzeichnis, was auch immer die Liste nennt.
- `lock_has_urls`: `false` erklärt, dass das Lockfile keine URLs enthält; dann entfällt die Host-Prüfung, und
  die Ausgabe sagt das (Vorgabe `true`).
- `lock_url_keys`: die Schlüssel eines Lockfiles in JSON, YAML oder im Format von yarn 1, deren Werte als einzige
  Quellen zählen (npm: `resolved`, pnpm: `tarball` und `repo`, yarn: `resolved`). Jeder Wert muss ein Text und als
  Ganzes eine URL sein; der übrige Text der Datei zählt nicht. Ein Lockfile, das nicht das Format von `lock_format`
  hat, scheitert. Ohne das Feld zählt jede URL im Lockfile. Eine leere Liste ist ein Fehler; wer die Schlüssel
  des Presets behalten will, lässt das Feld weg.
- `lock_format`: `json` (Vorgabe), `yaml` oder `yarn`, das Format des Lockfiles, wenn `lock_url_keys` Schlüssel nennt.
  Bei `yaml` liest ein YAML-Parser die Datei und prüft die Werte der Schlüssel in jeder Tiefe und
  Schreibweise. Er lehnt Anker, Aliase, Tags, den Schlüssel `<<`, einen doppelten Schlüssel, ein zweites
  Dokument, eine Quelle, die kein Text ist, und Zeichen ab, die YAML 1.1 und 1.2 verschieden lesen
  (ADR 261213-000319). Mit `yarn` liest der Parser `yarn-lock-parser` die Datei `yarn.lock` von
  yarn 1; MergeWarden zählt Kopfzeilen und `resolved`-Zeilen im Text nach und lehnt die Datei ab, wenn der Parser eine
  andere Zahl sah, ein Eintrag keine `resolved`-Zeile hat oder eine solche Zeile an anderer Stelle steht
  (ADR 261215-081434). Berry (yarn 2 und neuer) und bun lehnt der Leser ab. Mit `yaml` und `yarn` gibt es
  kein `lock_link_key`, mit `yarn` kein `lock_entries_key`, und `lock_url_keys` ist genau `["resolved"]`.
- `lock_link_key`: der Schlüssel, der mit dem Wert `true` einen Eintrag als Link in ein Verzeichnis des
  Projekts markiert (npm: `link`, für Arbeitsbereiche). In einem solchen Eintrag darf ein Schlüssel aus
  `lock_url_keys` einen relativen Pfad tragen. Braucht `lock_url_keys`.
- `lock_entries_key`: der Schlüssel, der oben im Lockfile ein Objekt tragen muss (npm: `packages`). Fehlt er,
  gilt die Datei als Lockfile der Version 1 und wird abgelehnt. In YAML muss der Schlüssel oben nur stehen
  (pnpm: `lockfileVersion`). Braucht `lock_url_keys`.
- `lock_url_ignore`: feste Textstücke einer Zeile, etwa `homepage =`; eine URL direkt dahinter prüft
  MergeWarden nicht. Wirkt nur ohne `lock_url_keys`.
- `config_files`: die Konfigurationsdateien des Paketmanagers, relativ zu `directory`. Vor dem Start muss jede
  davon im Verzeichnis und in jedem Verzeichnis darüber bis zur Projektwurzel genau dem Stand im Basis-Commit
  entsprechen: Eine neue, fehlende oder geänderte Datei oder ein symbolischer Link auf dem Weg hält den Befehl an.

#### Voreinstellungen

| Preset | Manifest und Lockfile | `add` und `update` | `registries` | `config_files` |
| --- | --- | --- | --- | --- |
| `npm` | `package.json`, `package-lock.json` | `npm install --ignore-scripts --allow-git=none --save-exact {package}@{version}` | `registry.npmjs.org` | `.npmrc` |
| `pnpm` | `package.json`, `pnpm-lock.yaml` | `pnpm add --ignore-scripts --ignore-pnpmfile --save-exact {package}@{version}` | `registry.npmjs.org` | `.npmrc`, `pnpm-workspace.yaml`, `.pnpmfile.cjs`, `.pnpmfile.mjs` |
| `yarn` | `package.json`, `yarn.lock` | `yarn add --ignore-scripts --no-default-rc --exact {package}@{version}` | `registry.yarnpkg.com`, `registry.npmjs.org` | `.yarnrc`, `.npmrc` |
| `go` | `go.mod`, `go.sum` | `go get {package}@{version}` | `proxy.golang.org`, `sum.golang.org` (keine Host-Prüfung, siehe unten) | `go.work`, `go.env`, `.config/go/env` |
| `cargo` | `Cargo.toml`, `Cargo.lock` | `cargo add {package}@={version}` | `github.com/rust-lang/crates.io-index`, `index.crates.io`, `static.crates.io` | `.cargo/config.toml`, `.cargo/config`, `rust-toolchain.toml`, `rust-toolchain` |

`remove` ist `npm uninstall --ignore-scripts --allow-git=none {package}`, `pnpm remove --ignore-scripts --ignore-pnpmfile {package}`, `yarn remove --ignore-scripts --no-default-rc {package}` und
`cargo remove {package}`. Bei pnpm lenkt auch `registry` in `pnpm-workspace.yaml` die Registry um, deshalb steht
die Datei unter `config_files`. `--ignore-scripts` unterbindet bei pnpm nur die Skripte der Pakete; die Hook-Datei `.pnpmfile.cjs` führt pnpm trotzdem aus, und `--ignore-pnpmfile` unterbindet das (mit pnpm 12.4.2 belegt, auch wenn `.npmrc` oder `pnpm-workspace.yaml` einen anderen Pfad nennen). Ein Projekt, das eine `.pnpmfile.cjs` für `readPackage` braucht, bekommt mit dem Preset eine Auflösung ohne diesen Hook. Bei yarn 1 führt `yarn-path` in einer `.yarnrc` ein Programm aus, auch mit `--ignore-scripts`, und `registry` in `.yarnrc` oder `.npmrc` lenkt die Registry um; `--no-default-rc` lässt yarn beide Dateien nicht lesen (mit yarn 1.22.22 belegt, `scripts/check-yarnrc.sh`). Ein Projekt, das sich auf Einstellungen dieser Dateien verlässt, bekommt mit dem Preset ein anderes Ergebnis. `go.sum` enthält keine URL (nur `Modul Version h1:Hash`), deshalb entfällt die Host-Prüfung, und die Ausgabe sagt das. Stattdessen legt das Preset die Quelle fest: `GOPROXY=https://proxy.golang.org` ohne `direct`, `GOSUMDB`, `GOTOOLCHAIN=local` (keine nachgeladene Toolchain), `GOWORK=off` (keine `go.work`), `GOENV=off`, `GOVCS=*:off` und `GOFLAGS=-mod=mod -modcacherw` (mit go 1.27.3 belegt, `scripts/check-go.sh`). `remove` ist `go get {package}@none`. Private Module funktionieren damit nicht; ein eigener Eintrag mit eigenem `set_env` (ein eigener Proxy, `GOPRIVATE`) ersetzt die Werte (ADR 261215-102129). Für uv, pip, maven und gradle gibt es kein Preset, weil die Prüfungen dort nicht halten; die Gründe stehen im ADR. Ein
eigener Eintrag ist möglich. Prüfen Sie vorher, ob der Manager Dateien des Projekts ausführt (Interpreter,
Build-Backend, Build-Skripte): Dann führt der Broker Code aus, den der Agent geschrieben hat.

#### Manager ohne Voreinstellung

Warum sich für diese Manager auch ein eigener Eintrag nicht lohnt:

- **maven und gradle:** Beide führen beim Aufruf Build-Skripte oder Plugins aus dem Projekt aus. Maven hat kein
  Lockfile, und gradle kennt keinen Befehl, der eine Abhängigkeit hinzufügt.
- **uv:** uv startet Dateien, die der Agent schreiben kann (Interpreter, Build-Backend aus `pyproject.toml`).
- **pip:** Kein Befehl ändert `requirements.txt`, und ohne Lockfile prüft der Host nichts.

### Plan und Befehl

Eine Abhängigkeit steht im Plan als Schritt der Klasse `dependency`:

```markdown
- S9 (dependency): add npm vite@7.1.0
- S10 (dependency): remove npm left-pad
- S11 (dependency): update cargo serde@1.0.228
```

Der Schritt nennt genau Aktion, Ökosystem und Paket, für `add` und `update` mit Version. Einen Bereich (`^7`,
`~7.1`, `>=7`, `*`, `latest`) lehnt die Planprüfung mit `MW-PLAN-015` ab. Eine Teilversion (`vite@7`, `7.1`, `7.x`)
geht durch. Dann legt die Freigabe die Version nur grob fest, und der Paketmanager wählt die neueste passende
Version. npm trägt diese genau in Manifest und Lockfile ein, cargo nur ins Lockfile (`cargo add serde@=1` schreibt
`serde = "=1"` ins Manifest). Wer eine feste Version will, nennt im Plan die volle Version. Ein Name mit Scope
(`@scope/paket@1.2.3`) wird am letzten `@` getrennt.

Manifest und Lockfile (`package.json` und `package-lock.json`, `Cargo.toml` und `Cargo.lock`) müssen im
Umfang des Tickets stehen (`## Umfang`) oder als Umfang des Tickets genannt sein; sonst meldet das Review sie
als `SCOPE-01`-Befunde, obwohl der Plan die Änderung freigegeben hat. Nach der Freigabe ruft der Agent in der
Umsetzung Folgendes auf:

```bash
mergewarden deps add npm vite@7.1.0 --reason "S9: Vite für den neuen Build"
mergewarden deps remove npm left-pad --reason "S10: wird nicht mehr gebraucht"
```

Ohne Version gilt die des Plans. `--reason` ist Pflicht und steht im Protokoll. `deps` dürfen nur die Rollen
`developer` und `human` aufrufen, und nur in der Umsetzung. Unter einer Agentenrolle geht die Anfrage an den Broker
von `mergewarden agent`; ohne Broker lehnt der Befehl ab. Eine Person (`--role human`) führt den Paketmanager im
eigenen Prozess aus, mit der Konfiguration des Basis-Branches. Das MCP-Werkzeug heißt `deps`
([MCP-Server](mcp.de.md#werkzeuge)).

Gelingt die Änderung, nennt die Ausgabe Planzeile und Rückgabecode, den Hash des Lockfiles vorher und
nachher, einen Hinweis, wenn keine Hosts geprüft wurden, und die Ausgabe des Paketmanagers. Das Protokoll
bekommt eine Zeile `dependency` mit Aktion, Ökosystem, Paket, Version, Grund, Planschritt, beiden Hashes,
`hosts_checked` und Rückgabecode; `timeline` und `audit` zeigen sie. Die Ausgabe des Paketmanagers steht
nicht im Protokoll.

### Monorepos

In einem Arbeitsbereich (npm-`workspaces`, cargo-`[workspace]`) liegt das Lockfile in der Wurzel. Ein Eintrag,
dessen `directory` auf ein Mitglied zeigt, scheitert deshalb. Richten Sie das Ökosystem in der Wurzel ein und nennen Sie das
Mitglied in `manifest` und in den Befehlen:

```json
{
  "name": "web",
  "preset": "npm",
  "manifest": "packages/web/package.json",
  "add": ["npm", "install", "--ignore-scripts", "--allow-git=none", "--save-exact", "-w", "packages/web", "{package}@{version}"],
  "remove": ["npm", "uninstall", "--ignore-scripts", "--allow-git=none", "-w", "packages/web", "{package}"],
  "update": ["npm", "install", "--ignore-scripts", "--allow-git=none", "--save-exact", "-w", "packages/web", "{package}@{version}"]
}
```

Für cargo gilt dasselbe mit `"manifest": "crates/web/Cargo.toml"` und `-p web` in den Befehlen
(`["cargo", "add", "-p", "web", "{package}@={version}"]`). `directory` bleibt `.`, und es gilt das Lockfile der
Wurzel.

### Was MergeWarden prüft

1. `plan.md` hat den Hash der Freigabe. Unter dem Broker muss das die Freigabe sein, die der Broker beim
   Start gelesen hat.
2. Genau eine Planzeile passt auf Aktion, Ökosystem, Paket und Version.
3. Das Ökosystem ist konfiguriert und nimmt Name und Version an.
4. Die Dateien aus `config_files` entsprechen dem Stand im Basis-Commit.
5. MergeWarden hält die Bytes von Manifest und Lockfile fest. Ein Pfad, der das Projekt verlässt oder über einen
   symbolischen Link führt, hält den Befehl an.
6. Der Befehl läuft ohne Shell in `directory`, mit der bereinigten Umgebung eines Testbefehls, den Variablen aus
   `env` und einem frischen, leeren Home, höchstens 600 Sekunden.
7. Danach müssen sich Manifest und Lockfile geändert haben, und jede Quelle im Lockfile muss auf einen Eintrag
   aus `registries` zeigen.

Scheitert einer der Schritte 5 bis 7, stellt MergeWarden Manifest und Lockfile wieder her; eine Datei, die
vorher fehlte, löscht es wieder. `node_modules` und andere installierte Ordner bleiben, wie der Befehl sie
hinterließ.

### Fehlermeldungen

| Meldung | Bedeutung und Abhilfe |
| --- | --- |
| Die Änderung der Abhängigkeit passt nicht zum freigegebenen Plan: … | Keine oder mehr als eine Planzeile passt; die Meldung nennt die Zeilen des Plans. Plan ändern und neu freigeben lassen. |
| plan.md ist nicht der freigegebene Plan. … | `plan.md` hat sich nach der Freigabe geändert. Stand der Freigabe herstellen oder mit `rework` neu planen. |
| Der Broker fand beim Start keine Planfreigabe. … | Der Agent lief schon vor der Freigabe. Den Agenten neu starten. |
| Die Planfreigabe in run.json ist nicht mehr die, die der Broker beim Start gelesen hat. … | Neue Freigabe während der Sitzung. Den Agenten neu starten. |
| Das Ökosystem … ist nicht konfiguriert. … | Der Eintrag unter `dependencies` fehlt im Basis-Branch. |
| Das Ökosystem lehnt Name oder Version von … ab. | Ein Zeichen fehlt in `name_chars`, oder der Name verletzt eine feste Regel. |
| Das Ökosystem ist dafür nicht eingerichtet; … | Für die Aktion fehlt ein Befehl (`add`, `remove` oder `update` leer). |
| Die Konfigurationsdatei … des Paketmanagers ist nicht wie im Basis-Commit: … | Die Datei auf den Stand des Basis-Commits bringen oder sie über den Basis-Branch ändern. |
| Die Konfigurationsdateien des Paketmanagers lassen sich nicht mit dem Basis-Commit vergleichen; … | Dem Aufruf fehlt der Vergleich mit dem Basis-Commit; ein Fehler der Einrichtung, nicht des Plans. |
| Die Änderung einer Abhängigkeit braucht einen Grund (--reason); … | `--reason` angeben. |
| Die Abhängigkeit konnte nicht geändert werden; Manifest und Lockfile stehen wieder auf dem Stand davor. Andere Dateien … setzt MergeWarden nicht zurück; … | Andere Dateien, die der Paketmanager geschrieben hat (`node_modules`, ein Lockfile in einem anderen Verzeichnis), prüfen (als Person etwa mit `git status`). Der Grund folgt auf Englisch, bei einem Fehler des Paketmanagers mit seiner Ausgabe (siehe unten). |
| Achtung: Manifest und Lockfile konnten NICHT zurückgesetzt werden … | Beide Dateien von Hand prüfen, bevor es weitergeht. |
| Der Planpunkt S… (dependency) ist ungültig: … | Die Planzeile ist nicht `<Aktion> <Ökosystem> <Paket>[@<Version>]` oder hat keine genaue Version (`MW-PLAN-015`). |
| Der Planpunkt S… (deferred) ist ungültig: … | Die Zeile nennt nicht genau ein Kriterium und ein Folgeticket; schreiben Sie `- S5 (deferred): CRITERION-4 -> #190, Grund` (`MW-PLAN-016`). |

Die Gründe hinter „konnte nicht geändert werden“:

- `the package manager ended with exit code …` oder `ran over its time limit`: Der Paketmanager scheiterte
  oder lief zu lange; die Meldung nennt die erlaubten Registries und die geschwärzte Ausgabe. Auch eine nicht
  erreichbare Registry zeigt sich hier.
- `the command left the manifest … as it was`: Nichts hat sich geändert, etwa weil die Version schon eingetragen ist.
- `the command changed the manifest but not the lock file …`: Nur das Manifest hat sich geändert.
- `the lock file points at the host …`: Eine Quelle im Lockfile liegt nicht auf einer erlaubten Registry.
  Statt eines Hosts stehen dort auch `<no URL>` (ein Wert, der keine URL ist), `<no JSON>`, `<invalid
  authority>`, `<invalid escape>` oder `<lockfile version 1>`.
- `cannot change …`: Ein Pfad verlässt das Projekt, führt über einen Link, oder der Befehl hat eine Datei
  gelöscht. Mit `the command wrote no lock file here` hat er das Lockfile woanders geschrieben, meist in der
  Wurzel eines Arbeitsbereichs (siehe [Monorepos](#monorepos)).
- `npm error code EALLOWGIT` in der Ausgabe: Das Manifest oder ein Paket nennt eine git-Abhängigkeit; das
  Preset npm lässt keine zu.
- `cannot start …`: Das Programm fehlt, oder das frische Home war vor dem Start nicht mehr leer.

### Grenzen der Abhängigkeitsänderung

- Es gibt keine Sandbox. Der Paketmanager läuft auf dem Host und erreicht das Netz und jede Datei, die der
  Benutzer schreiben kann. `--ignore-scripts` unterbindet die Skripte von npm, hindert aber keinen Manager daran,
  Dateien des Projekts auszuführen.
- Transitive Pakete prüft niemand einzeln. Die Host-Prüfung stellt nur sicher, dass sie von einer erlaubten
  Registry kommen.
- Private Registries und git-Quellen funktionieren nur über `env` und die `config_files` des Basis-Commits; das Preset
  npm lehnt git-Abhängigkeiten ganz ab (`--allow-git=none`, ab npm 11.9.0). Ältere Versionen ignorieren den
  Schalter mit der Warnung `Unknown cli config "--allow-git"`; dort bleibt der Weg offen, und eine
  git-Abhängigkeit im Manifest kann ein Programm ausführen. Nutzen Sie npm ab 11.9.0. Den Inhalt von `~/.npmrc`, `~/.cargo/credentials.toml`, `~/.ssh` und `~/.gitconfig` sieht der Befehl
  nicht. Die Caches im Home sind bei jedem Lauf leer; ist `npm_config_cache` gesetzt, nutzt npm diesen Cache des
  Hosts.
- Die Prüfungen gelten nur für den Weg über `deps`. Schreibt ein Agent Manifest und Lockfile von Hand, bleibt
  nur das Review des Diffs.
- Endet der Broker, während der Paketmanager läuft, stellt nichts die Dateien wieder her.
- `file:`-Abhängigkeiten und npm-Lockfiles der Version 1 lehnt die Prüfung ab. `http://` zu einer erlaubten
  Registry lässt sie durch.
- Der Broker wartet bis zu 600 Sekunden auf den Paketmanager und beantwortet so lange keine andere Anfrage.
  Bricht das Werkzeug des Agenten vorher ab (bei Claude Code nach 120 Sekunden, höchstens nach 600), läuft die
  Änderung weiter. Ein zweiter Aufruf derselben Zeile meldet dann ein unverändertes Manifest; ob die Änderung
  gelang, zeigt `mergewarden timeline`.
- Die Werte aus `env` nimmt der Broker aus der Umgebung des Agenten. Je nach Betriebssystem kann derselbe
  Benutzer die Umgebung des Brokers trotzdem lesen. Die übrigen Restrisiken stehen im ADR.

## Prüfungen

```bash
mergewarden test
mergewarden test --gate
mergewarden test -- cargo test
mergewarden mutate -- cargo test
mergewarden mutate --framework
mergewarden evidence
mergewarden --role reviewer review
mergewarden check
mergewarden rules --language rust
```

`test` führt den Befehl (oder die konfigurierten Teile) ohne Shell aus und legt `tests.json` ab; ein roter Test
ist kein Fehler. Das Protokoll nennt außerdem die Befehlszeile jedes Teils (`commands`). Ein Kriterium, das in Backticks nur Befehle nennt („`cargo xtask ci` ist grün“), gilt als bewiesen, wenn ein grüner Lauf von `test` zum aktuellen Diff genau diese Befehlszeile enthält; der Prüfer urteilt darüber nicht. Ein roter Lauf, ein fehlender oder einer zu einem älteren Diff beweist nichts; dann urteilt der Prüfer wie bisher (`ACCEPTANCE-04` ohne Urteil). Ein Projekt mit konfigurierten Tests führt den Befehl als konfigurierten Teil aus; ein Befehl im Aufruf ist dort nicht erlaubt. Die Definition of done, etwa `cargo xtask ci`, steht deshalb unter `gate`; `test --gate` führt sie aus, und das Protokoll nennt ihre Befehlszeile wie die eines Teils. Der Befehl bekommt nur `PATH`, `HOME`, die Locale-Variablen,
`TMPDIR`, `TZ`, `TERM`, `USER`, `LOGNAME`, `SHELL` und die Toolchain-Orte `RUSTUP_HOME`, `CARGO_HOME`, `RUSTUP_TOOLCHAIN`; der Wert eines Geheimnisses
(Namen wie `*_TOKEN`, ab 8 Zeichen) steht als `<REDACTED>` in Ausgabe und Bericht.
Legt der Durchlauf Dateien an, die `.gitignore` nicht kennt, nennt `test` sie als Hinweis
(`new_files` in `tests.json`). Das schützt vor Versehen und ist keine Sandbox. `mutate` wendet `mutation.json` in einer Kopie des Baums an:
Schlagen die Tests dort fehl, ist die Garantie belegt, sonst hat die Mutante
überlebt. `evidence` liest aus dem Protokoll, ob ein Test erst rot und dann grün
war. Ein Diff-Stand mit Fehlschlag und Erfolg gilt als unzuverlässig und belegt die Reihenfolge nicht; `evidence`
und die Prüfunterlage nennen ihn. Eine Prüfrunde halten nur die Rollen `reviewer` und `human` fest; jede andere lehnt `review` ab, auch die Vorgabe `developer`. `review` bindet eine Runde an den Diff und nennt jeden bindenden Befund mit Regel, Ort und Beschreibung,
bei einer konfigurierten Prüfung auch den Befehl zum Nachstellen; `rules` zeigt den Regelkatalog.
Blockierende Befunde stoppen `finish` erst beim Abschluss (Meilenstein 5). Lehnen `open-mr` oder `finish`
wegen blockierender Befunde ab, nennt die Meldung dieselben Befunde wie `review`. Ein Befund MW-CHECK-01 nennt
nur Prüfung und Befehl, damit derselbe Diff denselben Befund ergibt; `check` führt die konfigurierten Prüfungen
auf dem Diff aus und zeigt die Ausgabe jeder fehlgeschlagenen (stdout und stderr, je Prüfung höchstens 200
Zeilen, Steuerzeichen maskiert). So erfährt auch ein Agent, der nur `mergewarden` aufrufen darf, was die Prüfung
bemängelt. `check` ändert nichts und schreibt nichts ins Protokoll. Weil eine Prüfung Code des Diffs ausführen kann
(etwa ein Build-Skript), starten die Prüfungen in `review` und `check` wie `test` nur mit den erlaubten Variablen;
der Wert eines Geheimnisses steht als `<REDACTED>` in der Ausgabe. Die Ausgabe wird nach 64 KiB abgeschnitten.

Die Mutante steht in `mutation.json` im Laufverzeichnis, mit genau diesen Schlüsseln und keinen anderen:

```json
{"criterion": "CRITERION-1", "path": "src/add.rs", "line": 3, "from": "a < b", "to": "a <= b"}
```

`criterion` ist das Kriterium, das die Mutante belegen soll, `path` eine Datei im Diff, `line` die Zeile (ab 1),
`from` der Text in dieser Zeile und `to` sein Ersatz. Ein unbekannter oder fehlender Schlüssel macht die Datei
unlesbar; die Meldung und `mergewarden mutate --help` nennen das Format.

`mutate --framework` nimmt statt `mutation.json` das Mutationswerkzeug aus `mutation_frameworks` (Basis-Branch) und lässt es den
geänderten Code selbst mutieren; ein Befehl dahinter ist ein Fehler. Die Ausgabe nennt je Kriterium, wie viele Mutanten die Tests
gefangen haben und wie viele überlebt haben, und die Zeitüberschreitungen (sie zählen als gefangen) je Kriterium und gesamt, dazu die nicht
zugeordneten Mutanten und die wegen `max_mutants` fehlenden; das Protokoll hält je Mutante einen Eintrag.

### Regelkatalog: Basis-Branch oder Arbeitsbaum

`review` und `finish` lesen den Regelkatalog (`rules.json` und `rules/` im Regelverzeichnis) vom
Basis-Branch, nicht aus dem Arbeitsbaum. So kann ein Agent keine Befunde des lokalen Reviews
ausblenden, indem er im eigenen Arbeitsbaum eine Regel auf `enabled: false` oder `mode: observe` stellt oder
ihre Schwere senkt; eine Änderung am Katalog gilt erst nach dem Merge. Dasselbe gilt für den MCP-Server und den
Befehl `rules`.

Zwei Fälle lesen den Arbeitsbaum, und beide stehen im Protokoll des Durchlaufs als Zeile `rules.source`:

- Der Basis-Branch hat noch keinen Katalog (oder das Projekt ist kein Repository, oder das
  Regelverzeichnis liegt außerhalb).
- Sie übergeben `--rules-from-worktree`, um eine neue Regel vor dem Merge auszuprobieren. Die Pipeline
  kennt den Schalter nicht; der MCP-Server auch nicht.

Ändert ein Branch den Katalog so, dass er nicht mehr lesbar oder ungültig ist, meldet `review` das als
`MW-RULES-001`, und `finish` blockiert, bis die Datei stimmt. Ist der Katalog auf dem Basis-Branch schon
kaputt, scheitert jeder Durchlauf am Lesen der Regeln. Reparieren Sie ihn dann in einem Durchlauf auf der
Kommandozeile und geben Sie bei jedem Befehl `--rules-from-worktree` an.

(ADR 261212-080013)

### Neue Regeln beobachten

Eine neue Regel kann viele Fehlalarme erzeugen. Ohne Vorlauf zeigt sich das erst an einem blockierten
Durchlauf. Darum läuft eine neue Regel oder Freigabepflicht zuerst einzeln im Beobachtungsmodus
und wird erst scharf gestellt, wenn das Protokoll zeigt, dass sie ruhig genug ist
(ADR 261207-073109). Der Modus gilt immer für genau eine Regel, nie für eine Regelgruppe.

In `rules.json` und in den JSON-Dateien unter `rules/` steht `mode` (`observe` oder `enforce`, Vorgabe
`enforce`) an der Regel. Eine Regel, die eine frühere überschreibt, behält deren Modus, solange sie keinen
nennt. In den Freigaberegeln steht das Merkmal `Mode: observe` oder `Mode: enforce` hinter dem ersten
Merkmal; eine Freistellung hat keinen Modus.

```json
{"rules": [
  {"id": "MW-REVIEW-002", "mode": "observe"},
  {"id": "MW-PROJ-001", "title": "kein unsafe-Block", "target": "review", "severity": "must", "mode": "observe"}
]}
```

```markdown
- APPROVAL-04 (Code; Paths: src/billing/**; Mode: observe): Abrechnungscode
```

Eine beobachtete Regel arbeitet wie sonst. Ihre Befunde behalten Schwere und Fundstelle, aber sie binden nicht:

- Sie stehen im Protokoll (`timeline` nennt die beobachteten Regeln einer Prüfrunde), in `status` (eine Zeile
  unter der Durchlaufzeile) und in `metrics` (eigene Zeile „Beobachtete Regeln“, getrennt von den gezählten
  Regeln; eine beobachtete Regel ist keine Fehlerklasse). `rules` führt sie als „beobachtend“.
- Sie blockieren `finish` nie und eröffnen keinen Diskussions-Thread am Merge Request.
- Sie lösen keine Nacharbeit aus: Sie zählen nicht zu den Ursachen einer Nacharbeit, bilden also auch keinen
  Stillstand, und verbrauchen keinen Versuch.
- MergeWarden zeigt sie dem Entwickler nicht: Die Befundzahl von `review`, die Prüfunterlage und der Kommentar
  der Pipeline lassen sie weg. Im Kommentar des Merge Requests steht der JSON-Block des Protokolls; er führt
  sie mit `"observed": true`.
- Eine beobachtete Freigabepflicht verlangt keine Freigabe und keine Anfrage am Merge Request.
  `approval-evaluate`, `pipeline approval` und `pipeline gate` nennen den Treffer in einer Zeile
  „beobachtet, verlangt keine Freigabe“. Eine beobachtete verbale Regel hält das Gate nicht an, wenn ihr Urteil
  fehlt; nennt das Urteil sie, wird ein Treffer gemeldet. `approval-rules.json` trägt bei ihr `"mode": "observe"`.

Eine Person stellt die Regel scharf, indem sie `mode` entfernt oder auf `enforce` setzt. Das ist eine Änderung
der Konfiguration: Sie liegt unter `.mergewarden/`, verlangt im Modus `critical` die Code-Freigabe einer zweiten
Person (`CONFIG-CHANGE`) und ändert die Prüfsumme der Regeldateien, sodass eine Planfreigabe erneuert wird
(ADR 261126-151914). Die Freigaberegeln liest MergeWarden vom Basis-Branch, nie
aus dem Arbeitsbaum. `rules.json` liegt im Checkout, in den der Agent schreibt; dort gilt derselbe Schutz wie
bei Schwere und `enabled: false`, und ein Mensch sieht die Änderung, bevor er über den Abschluss entscheidet.
Ein Nachspielen früherer Durchläufe (Replay) gibt es nicht: Die Datenbasis ist das Protokoll.

### Befunde nach Ursache

Prüfer melden denselben Fehler oft mehrfach, an verschiedenen Zeilen derselben Datei. Darum fasst MergeWarden
die blockierenden Befunde aus `findings.json` nach Regel und Datei zusammen, ohne Modell und immer gleich
(ADR 261207-090903). Als Datei zählt der Ort ohne Zeilenangabe (`:12` oder `:12-40`). Ein
Ort ohne Zeile, etwa `plan.md:S2`, bildet eine eigene Gruppe. Beobachtete Befunde stehen in keiner Gruppe.

`status` zeigt die Gruppen unter der Durchlaufzeile, an der CLI und im MCP-Server gleich:

```text
Blockierende Befunde nach Regel und Datei:
- CQ-01 in src/a.rs (3): src/a.rs:4, src/a.rs:9-12, src/a.rs:40
- PLAN-01 in plan.md:S2 (1): plan.md:S2
```

Nach einer Nacharbeit bekommt der Entwickler die Gruppen im Prompt, direkt nach dem Grund der Person und in
der Ausgabesprache des Projekts. Er soll jede Gruppe als eine Ursache behandeln. Die Befunde selbst bleiben
einzeln: Das Protokoll führt jeden Befund, und die Stillstandserkennung vergleicht weiter jeden Befund einzeln.

### Befunde der vorigen Runde beantworten

Ein blockierender Befund des Reviewers endet erst mit einer Antwort
(ADR 261224-182340). Der Reviewer meldet ihn in `findings.json` mit derselben Regel und
Fundstelle noch einmal:

| `verdict` | Bedeutung | Wirkung |
|---|---|---|
| `closed` | behoben, mit Begründung in `ground` | endet |
| `refuted` | war unbegründet, mit Begründung in `ground` | endet |
| `confirmed` | besteht noch | blockiert weiter |
| `open` | noch nicht geklärt | blockiert weiter |

Lässt der Reviewer den Befund weg, blockiert er ebenfalls weiter. `review` nennt dann die Befunde ohne Antwort, und
`status` führt sie in den Gruppen. Was MergeWarden selbst prüft und die Abnahme brauchen keine Antwort, weil jede Runde
beides neu ermittelt. Ein Mensch kann einen Befund auch mit `except` aufheben.

### Nachweispflicht

`finish` prüft nach dem letzten Testlauf zwei Nachweise, jeden mit eigenem Schalter unter
`test_evidence` in `.mergewarden/config.json` (siehe [Konfiguration](#code-freigabe)):

- `red_first`: Ein Testlauf ist fehlgeschlagen, bevor der erste bestand (maßgeblich ist das ganze Protokoll des
  Durchlaufs; der Nachweis bleibt auch nach einer Nacharbeit gültig). Ein Fehlschlag auf einem Diff-Stand, der auch
  einen Erfolg hat, zählt nicht.
- `mutation`: Jedes Kriterium mit der Belegart `test` und der Stärke `must` hat eine gefangene Mutante
  (`mutate`), die zum aktuellen Diff gehört. Ändert sich der Diff danach, muss `mutate` erneut laufen;
  eine Zeile ohne Fingerabdruck aus einem alten Protokoll gilt als veraltet.

Mit `off` läuft die Prüfung nicht, mit `warn` (Vorgabe) endet `finish` erfolgreich und nennt den Mangel
als Hinweis (einmal je Mangel und Diff im Protokoll; `evidence` und die Prüfunterlage zeigen ihn immer),
mit `block` lehnt `finish` ab und nennt Nachweis und Kriterien. Ein Durchlauf ohne Kriterium mit der Belegart
`test` hat nichts zu belegen. Schaltet `rules.json` die Regel `MW-TEST-001` oder `MW-TEST-005` ab, gilt
der zugehörige Nachweis als `off`. `finish` führt `mutate` nie selbst aus. Grenze: `pipeline gate` und
der Job `approval` prüfen den Nachweis nicht, weil sie das Protokoll nicht lesen
(ADR 261201-004505).

### Tester

Ein Projekt kann einschalten, dass ein eigener Agent in der Rolle `tester` die Tests schreibt. Der
Schlüssel dafür steht in `.mergewarden/config.json` und wird wie alle anderen aus dem Basis-Branch gelesen:

```json
{
  "tester": { "mode": "off", "interface_review": "auto" }
}
```

`mode` ist `off` (Vorgabe) oder `on`. `interface_review` ist `off`, `auto` (Vorgabe) oder `always` und
bestimmt, wann der Prüfer die Schnittstellen der Stubs beurteilt: `auto` verlangt es, wenn der
Entwickler die Schnittstellen ganz oder teilweise selbst entworfen hat. Ein unbekannter Wert oder
Schlüssel bricht das Lesen der Konfiguration ab. Die Entscheidungen dahinter stehen in
ADR 261201-174332 (Rolle), ADR 261201-174333 (Stufen),
ADR 261201-174334 (Vertrag und Review) und
ADR 261201-174335 (Schutz der Tests, mit den bekannten Grenzen).

Mit eingeschaltetem Tester führt die erste Planfreigabe eines Durchlaufs in die Stufe `skeleton` der Phase
`Implementation`; die Stufen `interface-review`, `tests` und `build` folgen. Eine spätere Freigabe (nach `rework`,
`revoke-plan` oder `answer`) behält die Stufe, die der Durchlauf schon hat, und beginnt nicht wieder mit neuen
Stubs. Ohne Tester steht ein Durchlauf immer in `build`; ein Durchlauf, den eine ältere Fassung geschrieben hat,
betritt seine erste Stufe mit der nächsten Freigabe. Außerhalb von `Implementation` gilt die Stufe als `build`. Mit
eingeschaltetem Tester lehnen `open-mr` und `confirm-merge-ready` ab, solange der Durchlauf nicht in `build` steht;
ist der Tester aus, zählt eine gespeicherte Stufe nicht. `rework` und `reopen` ändern die Stufe nicht: Eine
unfertige Stufe bleibt und wird nicht übersprungen, die Tests des Testers bleiben, und ein wieder geöffneter
Durchlauf setzt nach der nächsten Freigabe die Stufe fort, in der er eskalierte. Außerdem gibt `reopen` je einen
weiteren Versuch für die Wiederholung des Schnittstellen-Reviews und für die Rückweisung der Tests frei.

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
64 KB groß sein. Das Schema steht in `docs/schema/interfaces.schema.json`.

`mergewarden skeleton-done -- cargo test` (MCP: `skeleton_done`) schließt die Stufe ab. Nur `developer` und `human`
dürfen das, und nur mit eingeschaltetem Tester in der Stufe `skeleton` oder `interface-review`; mit `mode: off`
lehnt der Befehl ab. In `interface-review` übergibt er geänderte Stubs neu (siehe unten). Er prüft den Vertrag:
Jedes Kriterium mit dem Nachweis `test` braucht mindestens einen Eintrag, sonst nennt die Ablehnung alle Kriterien
ohne Eintrag. Ohne `criteria.json` lehnt der Befehl ab, weil es nichts gibt, woran der Vertrag zu messen wäre.
Danach führt MergeWarden den Testbefehl selbst aus; der Testlauf muss bestehen, denn er zeigt, dass sich die Stubs
bauen lassen. Einen gescheiterten Testlauf lehnt der Befehl ab und nennt den Exit-Status. Der Testlauf steht mit der
Aktion `skeleton-done` im Protokoll, zählt aber nicht als Testbeleg, denn er belegt nur, dass sich die Stubs bauen lassen. Er
zählt weder für „rot vor grün“ noch für die Abdeckung des Diffs bei Abschluss und Veröffentlichung noch in der
Prüfunterlage. Die angenommene Zeile von `skeleton-done` nennt Rolle und Fingerabdruck des Diffs; das ist der Fingerabdruck
der Stubs. Dann wechselt der Durchlauf nach `interface-review`, wenn `interface_review` es verlangt (`always`
immer, `auto` bei `developer` und `mixed`, `off` nie), sonst direkt nach `tests`. Jede Ablehnung steht im
Protokoll.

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
Kriterium, ein unbekannter Schlüssel oder Wert ist ein Fehler; die Datei darf höchstens 64 KB groß sein. Das Schema steht in
`docs/schema/interface-review.schema.json`.
`diff` ist der Fingerabdruck der Stubs aus der angenommenen Zeile von `skeleton-done` im Protokoll.

`mergewarden interface-review` (MCP: `interface_review`) verbucht das Urteil. Nur `reviewer` und `human` dürfen
das, und nur mit eingeschaltetem Tester in der Stufe `interface-review`; bei einer Ablehnung wegen Rolle, Stufe oder
Schalter wird keine Datei gelesen. Das Urteil gilt nur für die Stubs in genau dem Stand, in dem sie übergeben wurden und
jetzt vorliegen: `diff` muss dem Fingerabdruck der angenommenen `skeleton-done`-Zeile und dem des aktuellen Diffs
gleichen, sonst lehnt der Befehl ab; geänderte Stubs machen das Urteil also ungültig. Sind alle Kriterien
`testable` und lautet das Urteil zu den Stubs `hollow`, wechselt der Durchlauf nach `tests`. Sonst geht er zurück
nach `skeleton`; der Entwickler überarbeitet die Stubs und meldet sie erneut mit `skeleton-done`. Auf diese Weise
darf sich das Review höchstens zweimal wiederholen: Das dritte gescheiterte Review eskaliert den Durchlauf an einen
Menschen (Grund `interface-review`, die Ursachen nennen die Kriterien und `skeleton`). Die Stufe bleibt dabei
stehen; `reopen` gibt einen weiteren Versuch frei, und nach der nächsten Freigabe beurteilt der Reviewer erneut.
Ändern sich die Stubs, während der Durchlauf in `interface-review` steht (etwa weil der Entwickler nach `reopen`
behebt, was das Review gefunden hat), ist jedes Urteil zum alten Fingerabdruck veraltet; dann übergibt der
Entwickler die Stubs mit `skeleton-done` neu. Dabei laufen dieselben Prüfungen; der Befehl hält den neuen
Fingerabdruck fest und lässt die Stufe stehen (oder wechselt nach `tests`, wenn das Review nicht mehr verlangt
ist); er verbucht kein Urteil und zählt nicht als Wiederholung. Die angenommene Zeile nennt Rolle und Fingerabdruck
der Stubs, jede Ablehnung steht mit Rolle im Protokoll.

#### Tests des Testers

Betritt ein Durchlauf die Stufe `tests` (nach `skeleton-done` ohne Review oder nach einem Schnittstellen-Review
ohne Beanstandung), hält MergeWarden den Stand des Arbeitsbaums fest: jede Datei, die Git verfolgt oder die nicht
ignoriert ist, mit dem Fingerabdruck ihres Inhalts (`git hash-object`), in `tester-base.json` im Laufverzeichnis.
Nur das Laufverzeichnis zählt nicht mit; Konfiguration und Regeln unter `.mergewarden/` zählen wie jede andere
Datei. Eine Größengrenze je Datei gibt es nicht. Eine Datei, die der Prozess nicht lesen darf, lässt den Übergang
scheitern, und die Meldung nennt ihren Pfad; ein Mensch korrigiert das Leserecht. Wäre `tester-base.json` größer
als 8 MB, wird der Übergang nach `tests` abgelehnt, bevor der Tester beginnt. Der Tester schreibt die Tests in
eigene Dateien in einem Testpfad: ein Verzeichnis `tests`, `test`, `__tests__` oder `spec` oder ein Name wie
`test_*`, `*_test.*`, `*.test.*`, `*.spec.*` oder `*Test.java`. Dateien, die das Projekt bauen, prüfen oder
bewachen, gelten nie als Testpfad, auch nicht in einem Testverzeichnis; Groß- und Kleinschreibung spielt dabei
keine Rolle. Dazu gehören Bau- und Manifestdateien wie `build.rs`, `Cargo.toml`, `Cargo.lock`, `package.json`,
`Makefile`, `CMakeLists.txt`, `go.mod`, `pom.xml`, `build.gradle`, `requirements.txt`, `Dockerfile`, `.gitignore`
und `.gitlab-ci.yml` (die vollständige Liste steht in `NEVER_TEST_FILES`) und alles unter `.github/`, `.gitlab/`,
`.circleci/`, `.buildkite/`, `.cargo/`, `.husky/`, `.mergewarden/` oder `xtask/`. Die Liste schließt aus, was sonst
wie ein Test aussähe; eine Bau- oder CI-Datei, die sie nicht nennt, zählt in einem Testpfad als Test. Nennt das
Ticket einen Umfang (`## Umfang`), muss er die Testpfade des Testers einschließen, etwa `tests/**`; sonst melden
`review` und `finish` jede Testdatei als blockierenden Befund `SCOPE-01` (ADR 261117-154717).

##### Stufe abschließen

`mergewarden tests-done -- cargo test` (MCP: `tests_done`) schließt die Stufe ab. Nur `tester` und
`human` dürfen das, und nur mit eingeschaltetem Tester in der Stufe `tests`; bei einer Ablehnung wegen Rolle,
Stufe oder Schalter wird nichts gelesen und nichts ausgeführt. Der Befehl vergleicht den Arbeitsbaum mit
`tester-base.json`: Ist eine Datei außerhalb der Testpfade neu, geändert oder gelöscht, lehnt er mit
`MW-TESTER-003` ab, nennt die Dateien und führt keinen Test aus. Ein Testmodul in einer Quelldatei zählt
dabei als Änderung am Code. Braucht der Tester eine solche Änderung (etwa eine Testabhängigkeit), nimmt
ein Mensch die Datei mit einer Ausnahme heraus; der Ort ist der Pfad, Wort für Wort:

```bash
mergewarden --role human except --rule MW-TESTER-003 --location Cargo.toml --reason "Testabhängigkeit"
```

Gibt es keine neue oder geänderte Testdatei, lehnt der Befehl ebenfalls ab, ohne Tests auszuführen. Sonst führt
MergeWarden den Testbefehl selbst aus und schreibt den Testlauf mit der Rolle des Aufrufers und der Aktion
`tests-done` ins Protokoll. Danach erfasst es den Baum noch einmal: Hat der Testlauf eine vorhandene Datei geändert
oder gelöscht, ob Test oder nicht, oder eine neue Datei außerhalb der Testpfade angelegt, lehnt der Befehl mit
`MW-TESTER-003` ab und nennt die Dateien; sonst könnte der Testbefehl die Tests während des Testlaufs leeren. Die
Zeile des Testlaufs bleibt im Protokoll. Gewährt ein Mensch eine Ausnahme für den Pfad (etwa für einen Formatierer,
der mit den Tests läuft), wird die Änderung angenommen. Besteht der Testlauf vollständig, lehnt der Befehl mit
`MW-TESTER-002` ab: Die Stubs enthalten dann schon Logik, oder die Tests prüfen nichts. Ein solcher grüner Testlauf
zählt nicht als Testbeleg. Scheitert der Testlauf, ist er der rote Testlauf für „rot vor grün“; MergeWarden trägt
dann die neuen und geänderten Testdateien in `tester-tests.json` ein, jeweils mit dem Fingerabdruck, mit dem der
Tester sie übergeben hat (eine angenommene Änderung mit dem Fingerabdruck nach dem Testlauf). Dazu kommt jede
Datei, die der Testlauf neu in einen Testpfad geschrieben hat (etwa ein Snapshot). Der Durchlauf wechselt nach
`build`:

```json
{
  "files": [
    { "path": "tests/parse_rule.rs", "hash": "<Fingerabdruck des Inhalts>" }
  ]
}
```

Das Schema von `tester-tests.json` steht in `docs/schema/tester-tests.schema.json`.

Beide Dateien schreibt nur MergeWarden; ein Pfad darin dient nur dem Vergleich der Fingerabdrücke. Sie liegen im
Laufverzeichnis, das der Agent ebenfalls schreiben kann (ADR 261125-235734, Punkt 9). Deshalb versiegelt
MergeWarden jeden Schreibvorgang im Protokoll: Eine Zeile `sealed` nennt die Datei und den SHA-256-Digest dessen,
was geschrieben wurde (in `timeline`: `versiegelt: tester-tests.json (3a7bd3e2360a)`). Jedes spätere Lesen
vergleicht die Datei mit ihrem neuesten Siegel. Wurde eine Datei umgeschrieben, entfernt oder nie versiegelt oder
lässt sie sich nicht lesen, lehnen `tests-done` und `reject-tests` ab und nennen die Datei; `review`, `finish` und
das Gate vor dem Pull Request melden sie als Befund von `MW-TESTER-001`. Der Ort nennt die Datei, den vollen Digest
des neuesten Siegels und den vollen Digest der Datei, wie sie jetzt steht, etwa
`tester-tests.json@3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b..9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08`
(`unsealed`, wenn niemand die Datei versiegelt hat, `removed`, wenn sie fehlt). Wie der Durchlauf weitergeht,
entscheidet ein Mensch: `except --rule MW-TESTER-001 --location <ort>` mit genau dem Ort, den Ablehnung oder Befund
nennen, hebt den Siegel-Befund für diesen Inhalt gegen dieses Siegel auf; die versiegelten Einträge von
`tester-tests.json` zählen weiter (für die beiden Befehle muss die Ausnahme außerdem nach dem neuesten Siegel
stehen). Die Alternative ist `abort`, das den Durchlauf beendet. Die Ausnahme gilt nur für diesen Inhalt: Ein
weiteres Umschreiben oder ein neues Siegel ist ein neuer Befund, den die alte Ausnahme nicht deckt. Auch das
Protokoll liegt im Laufverzeichnis; das Siegel erhöht die Hürde: Statt nur eine JSON-Datei zu bearbeiten, müsste
man das Protokoll fälschen. Die angenommene Zeile nennt Rolle und Fingerabdruck des Diffs, jede Ablehnung steht mit
Rolle im Protokoll. Grenzen: MergeWarden unterscheidet einen gescheiterten Test nicht von einem Build, der nicht
kompiliert; beides ist rot. Ohne konfigurierte `tests` gehört der Testbefehl dem Agenten: `tests-done -- false`
scheitert und zählt damit als „rot gegen die Stubs“ und als roter Testlauf für „rot vor grün“, und
`skeleton-done -- true` „beweist“, dass sich die Stubs bauen lassen. Die Protokollzeile hält den Befehl nicht fest, und jeder
Testlauf überschreibt den Testbericht `tests.json`. Das gilt nur ohne konfigurierte `tests`; mit ihnen lehnen beide
Befehle jeden anderen Befehl ab. Ein `run-tests`, das in `skeleton` oder `interface-review` besteht, ist der erste
bestandene Testlauf ohne roten davor; „rot vor grün“ fehlt dann für den Rest des Durchlaufs, auch nach dem roten
Testlauf von `tests-done` (ADR 261201-174335).

##### Tests zurückweisen

In der Stufe `build` kann der Entwickler die Tests zurückweisen: `mergewarden reject-tests "Grund"` (oder
`--reason`; MCP: `reject_tests` mit `reason`). Nur `developer` und `human` haben das Recht
`RejectTests`, und nur mit eingeschaltetem Tester in der Stufe `build`; Phase, Recht, Schalter und Stufe
werden geprüft, bevor etwas gelesen oder geschrieben wird, und jede Ablehnung steht mit Rolle im
Protokoll. Der Grund ist Pflicht (höchstens 8000 Zeichen; Steuerzeichen außer Zeilenumbruch und Tabulator
werden entfernt; ein Zeilenumbruch im Grund erscheint in `timeline` als `\n`). Der Durchlauf geht zurück in die Stufe
`tests`, `test_rejections` steigt um eins, und MergeWarden erfasst den Arbeitsbaum als neue
`tester-base.json`. Der Befehl lehnt ab, bevor sich etwas ändert, wenn die Datei zu groß wäre, wenn
der Durchlauf keine `tester-tests.json` hat (nichts zu verwerfen), wenn der Plan nicht mehr der freigegebene
ist und wenn eine übergebene Testdatei im Baum nicht mehr ihrem Fingerabdruck entspricht (`MW-TESTER-001`,
die Dateien stehen in der Meldung, eine Ausnahme gibt es nicht). So kann der Entwickler einen geschützten
Test nicht abschwächen und dann zurückweisen. Die alte `tester-tests.json` bleibt als Vergleich liegen;
das nächste angenommene `tests-done` schreibt sie neu, behält dabei die Tests der früheren Runden (mit
dem Fingerabdruck, den sie jetzt haben, damit der Tester einen falsch verstandenen Test korrigieren kann;
eine verschwundene Datei fällt heraus) und fügt die neuen und geänderten hinzu. Nach einer Rückweisung
steht die Implementierung im Baum: `tests-done` lehnt einen vollständig bestandenen Testlauf dann nicht mehr mit
`MW-TESTER-002` ab; eine neue oder geänderte Testdatei braucht der Befehl aber weiterhin. Der Grund steht als
`noted`-Zeile mit Rolle und Aktion `reject-tests` im Protokoll; der Tester liest ihn mit
`mergewarden timeline` (MCP: `timeline`), und sein Startprompt sagt ihm das. Höchstens zwei Rückweisungen
gehen zurück in die Stufe `tests`: Die dritte eskaliert den Durchlauf mit dem Grund `tests-rejected`, lässt
die Stufe `build` stehen und wird selbst nicht mitgezählt (`test_rejections` bleibt bei zwei). `reopen` senkt
`test_rejections` um eins, ein wieder geöffneter Durchlauf erlaubt also genau eine weitere Rückweisung.

##### Schutz in der Stufe build

In der Stufe `build` bleiben die Tests des Testers geschützt (`MW-TESTER-001`). Der Entwickler darf Tests
in neuen Dateien anlegen, aber keine Datei aus `tester-tests.json` ändern. `review`, `finish` und die
Prüfung vor dem Pull Request vergleichen den Arbeitsbaum mit dieser Datei: Jeder übergebene Test, dessen
Fingerabdruck sich geändert hat oder der verschwunden ist, wird ein Befund der Regel `MW-TESTER-001` mit
dem Pfad als Ort. Der Befund blockiert auch, wenn der Diff die Datei nicht nennt (ein gelöschter Test
hinterlässt dort keine Zeile). Gegen einen falschen Test hilft `reject-tests`; stimmt ein Mensch einer
Änderung zu, erteilt er pro Datei eine Ausnahme:

```bash
mergewarden --role human except --rule MW-TESTER-001 --location tests/parse_rule.rs --reason "mit dem Tester abgestimmt"
```

Ein Projekt, das die Regel in `rules.json` abschaltet (`{"id": "MW-TESTER-001", "enabled": false}`),
bekommt bei `review`, `finish` und dem Gate keinen Befund; diesen Schalter sieht ein Mensch, wenn er über
den Abschluss entscheidet. Mit ausgeschaltetem Tester wird nichts geprüft. Die Ablehnungen von
`tests-done` (`MW-TESTER-002`, `MW-TESTER-003`) und von `reject-tests` (`MW-TESTER-001`) folgen
`rules.json` nicht: Die Datei liegt im Checkout, in den der Agent schreibt, und eine dort
abgeschaltete Regel darf die Tests nicht schwächen.

## ADRs auf neue Kennungen umstellen

Zwei Branches, die gleichzeitig einen ADR anlegen, vergeben leicht dieselbe laufende Nummer.
`mergewarden adr migrate` stellt die nummerierten ADRs eines Projekts auf Kennungen um, bei denen
das nicht passiert, und passt die Verweise an. Sehen Sie sich zuerst an, was sich ändert, und starten Sie dann
die Umstellung:

```bash
mergewarden adr migrate --dry-run --format timestamp --directory docs/adr
mergewarden --role human adr migrate --format timestamp --directory docs/adr
```

- `--format timestamp` macht aus `9001-erstes-thema.md` die Datei `261117-054425.md`, nach Datum und
  Uhrzeit des ersten Commits in UTC. `--format date-slug` macht daraus
  `2026-11-17-erstes-thema.md`.
- `--directory` nennt das Verzeichnis der ADRs. Stehen beide Angaben im Abschnitt `adr` der Konfiguration (gelesen
  aus dem Arbeitsbaum), können Sie `--format` und `--directory` weglassen. `sequence` ist kein Ziel.
- `--exclude <Pfad>`, auch mehrfach, lässt den Inhalt einer Datei oder eines Verzeichnisses
  unverändert. Das hilft bei Testdaten, die absichtlich alte Nummern enthalten. Ein ADR darunter
  wird trotzdem umbenannt, bekommt aber keine Alias-Zeile. In ausgeschlossenen Dateien listet der
  Befehl auch keine Reste und keine Bereiche auf. Passt ein Pfad zu keiner Datei, die Git
  verfolgt, weist der Befehl darauf hin. Er merkt sich die Ausnahmen nicht: Geben Sie bei jedem
  späteren Lauf dieselben wieder an.

Wann ein ADR entstanden ist, liest der Befehl aus der Git-Geschichte und folgt dabei den
Umbenennungen, die Git erkennt. Git erkennt sie an der Ähnlichkeit der Inhalte und kann sich irren.
Prüfen Sie deshalb im Probelauf die Daten in den neuen Kennungen.

Der Probelauf (`--dry-run`) ändert nichts und braucht keine Rolle. Die Umstellung selbst braucht
`--role human` und einen Arbeitsbaum ohne Änderungen und ohne neue Dateien. Der Befehl committet nicht:
Prüfen Sie das Ergebnis mit `git diff HEAD`, nehmen Sie die Änderungen mit `git add -u` auf und
committen Sie sie dann mit `git commit`. Ohne `git add -u` enthielte der Commit nur die Umbenennungen mit dem alten
Inhalt und `aliases.json`. Bricht der Befehl mittendrin ab, stellt
`git reset --hard && git clean -fd` den alten Stand wieder her.

### Was der Befehl vorher prüft

Noch bevor er etwas ändert, bricht der Befehl ab (auch im Probelauf), wenn

- die Konfigurationsdatei im Arbeitsbaum nicht lesbar oder fehlerhaft ist, auch wenn Sie `--format`
  und `--directory` angeben,
- Zielform oder Verzeichnis weder im Aufruf noch in der Konfiguration stehen,
- das Projekt kein Git-Repository oder ein flacher Klon ist, weil dann die Geschichte fehlt,
- das ADR-Verzeichnis fehlt oder keine Dateien enthält,
- `--directory` oder `--exclude` aus dem Projekt hinausführen oder das Projekt selbst nennen,
- eine Datei, die Git verfolgt, nicht gelesen werden kann, etwa wegen fehlender Rechte,
- ein nummerierter ADR noch nicht committet ist,
- eine Nummer mit verschiedenen Kurznamen vorkommt (`9001-thema.md` und `9001-thema.en.md` sind
  dagegen ein ADR in zwei Sprachen),
- `aliases.json` im ADR-Verzeichnis nicht lesbar oder ungültig ist,
- ein ADR eine Nummer trägt, die schon ein Alias ist,
- bei `date-slug` der neue Dateiname schon vergeben ist,
- ein ADR, der nicht unter `--exclude` steht, keine lesbare Textdatei ist, etwa ein symbolischer
  Link.

### Was umgeschrieben wird

Der Befehl ändert nur Textdateien in UTF-8, die Git verfolgt. Dateien in anderer Kodierung und
Binärdateien bleiben, wie sie sind, und er listet darin nichts auf. Unverändert bleiben auch die
Laufakten unter `.mergewarden/runs/` und unter dem mit `--state-file` genannten Verzeichnis. In den
übrigen Dateien schreibt er Folgendes um:

- den Dateinamen eines ADR, also auch in Links,
- die Nummer nach „ADR“, zum Beispiel „ADR 9001“ oder „ADR-9001“,
- Aufzählungen dahinter, zum Beispiel „ADR 9001, 9002 und 9003“,
- Linktexte, die nur aus der Nummer bestehen und auf diesen ADR zeigen.

### Was stehen bleibt

Nicht umgeschrieben werden Bereiche wie „ADRs 9001 bis 9003“ und einzeln stehende Nummern ohne
„ADR“ davor. Die Schreibweise mit Bindestrich, „ADR-9001“, bleibt außerdem stehen, wenn

- eine Dateiendung folgt, etwa in `ADR-9001.pdf`, `ADR-9001.md` oder `ADR-9001-context.png`,
- sie in einem Pfad oder einer Adresse steht: Das zusammenhängende Stück Text um sie herum, begrenzt
  durch Leerraum, Klammern, Anführungszeichen, Backticks, `|` oder Gedankenstriche, enthält `/`,
  `\`, `?`, `=` oder `#`, zum Beispiel `ADR-9001/diagram.png`,
  `https://wiki.example.com/?q=ADR-9001` oder `//ADR-9001` ohne Leerzeichen,
- sie das Ziel eines Markdown-Links ist, wie in `[x](ADR-9001)`.

Aufzählungen mit Schrägstrich wie „ADR-9001/9002“ oder „ADR-9001/ADR-9002“ schreibt er trotzdem um,
ebenso den Dateinamen eines ADR, auch mit Verzeichnis davor und `#anker` dahinter. Der Befehl listet
alles, was stehen bleibt, mit Datei und Zeile auf, damit Sie es bei Bedarf von Hand ändern können.

Lesen Sie die Liste der nicht ersetzten Nummern ganz. Neben Zahlen, die etwas anderes meinen, etwa eine
Jahreszahl, stehen darin echte Verweise: Formulierungen wie „statt 9001“, „ADR“ mit einer Nummer, zu
der es keinen ADR gibt, und Bereiche ohne „ADR“ davor wie „9001 bis 9003“, die als einzelne Nummern
erscheinen. Nummern, an denen Buchstaben hängen, wie „ADR9001“ oder „9001er“, schreibt der Befehl
weder um noch listet er sie auf. Suchen Sie selbst nach ihnen.

### Nach der Umstellung

Die alte Nummer bleibt auffindbar: Jeder ADR bekommt die Zeile `- **Alias:** ADR 9001`, und
`aliases.json` im ADR-Verzeichnis ordnet jeder alten Nummer die neue Kennung zu. Nennt der Abschnitt
`adr` dasselbe Verzeichnis, setzt der Befehl dort `format` auf die neue Form und entfernt
`last_numbered`. Dabei schreibt er die Datei neu und formatiert sie einheitlich; die Reihenfolge
der Schlüssel bleibt. Sonst bleibt die Konfiguration, wie sie ist.

Der Befehl ändert nur Dateien im Projekt. In Issues, Merge Requests, Commit-Nachrichten und an
anderen Orten außerhalb steht weiter die alte Nummer. Welcher ADR dort gemeint ist, erfahren Sie
aus `aliases.json`.

Bringt ein Branch später noch einen nummerierten ADR oder alte Verweise mit, starten Sie den Befehl
nach dem Merge noch einmal, mit denselben `--exclude`. Er stellt dann nur das Neue um. Ein neuer ADR darf keine
Nummer tragen, die schon ein Alias ist.

Erzeugen Sie aus den ADRs eine Übersicht, steht sie nach der Umstellung noch in der alten
Reihenfolge. Erzeugen Sie sie neu. Im Repository von MergeWarden macht das `cargo xtask adr`, aber nur
nach einer Umstellung auf `timestamp`; nach einer auf `date-slug` bricht es mit einem Fehler ab.

Den Befehl gibt es nur in der CLI, nicht als MCP-Werkzeug.

## Grenzen

- Ein Checkout führt genau einen aktiven Durchlauf. Liegen unter einer Wurzel zwei
  Laufverzeichnisse, die beide nicht im Basis-Branch sind, bricht der Zugriff ab. Ein zweiter
  Durchlauf zur selben Zeit braucht einen eigenen Worktree.
- Die Prüfungen rufen kein Modell auf und sind deterministisch. Ins Netz geht MergeWarden nur, um mit dem Host zu
  sprechen: für Push und Fetch, für Ticket, Pipeline und Freigaben und für den Abgleich der Laufakte bei `open-mr`
  und `finish`.
- Die Mutationskopie überspringt `.git`, `.mergewarden/runs`, `target`,
  `node_modules`, `dist` und `.venv`; der erste Testlauf darin baut ohne Cache. Regeln und Konfiguration
  unter `.mergewarden` werden mitkopiert, ein Test darf sie lesen, und eine Regeldatei lässt sich mutieren.
  Der Testbefehl läuft zuerst einmal in der unveränderten Kopie: Ist er dort rot, meldet `mutate`
  einen Fehler mit der Ausgabe, weil ein solcher Befehl jede Mutante finge. Liegt der Pfad einer
  Mutation in einem übersprungenen Verzeichnis, nennt die Meldung dieses Verzeichnis.
  Der Befehl läuft wie ein Testbefehl: in einer eigenen Prozessgruppe, mit dem Zeitlimit `test_timeout_seconds` und der bereinigten Umgebung (nur erlaubte Namen, keine Geheimnisse). Überschreitet der Basislauf das Limit, ist das ein Fehler; eine Mutante, die das Limit überschreitet, gilt als gefangen.
- Ein Befund außerhalb der geänderten Dateien blockiert nie. Ausnahmen sind ein geänderter Test des Testers
  (`MW-TESTER-001`) und die Befunde des Abgleichs mit dem Host (`MW-RECORD-001` bis `-003`).
