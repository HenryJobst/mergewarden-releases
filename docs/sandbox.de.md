# Sandbox für den Agenten

> **Deutsch** · [English](sandbox.md)

> Stand: Version 0.3.0, 2026-12-28

Mit `mergewarden agent --harness …` läuft Claude Code oder OpenCode in einer kleinen virtuellen Maschine auf Ihrem
Rechner. Das ist die Vorgabe; für Claude Code kann ein Projekt sie [abschalten](#projekt-einstellen). Der Agent sieht dort eine Kopie des Projekts, aber nicht Ihr Home-Verzeichnis, Ihren Schlüsselbund oder Ihre
Tokens. Er erreicht nur die Hosts, die er braucht, und kann keine Freigabe setzen. Diese Seite beschreibt Einrichtung,
Ablauf und Grenzen. Was nur für OpenCode gilt, steht unter [OpenCode](#opencode).

<!-- toc -->
- [Voraussetzungen](#voraussetzungen)
- [Einrichten](#einrichten)
  - [Werkzeuge des Projekts ergänzen](#werkzeuge-des-projekts-ergänzen)
  - [Eigenes Image mit Docker](#eigenes-image-mit-docker)
  - [Ein Image für das Team](#ein-image-für-das-team)
  - [Anmeldung an einer privaten Registry](#anmeldung-an-einer-privaten-registry)
  - [Projekt einstellen](#projekt-einstellen)
  - [Anmelden](#anmelden)
  - [Prüfen](#prüfen)
  - [MergeWarden aus dem Quellcode](#mergewarden-aus-dem-quellcode)
- [Ein Lauf](#ein-lauf)
- [OpenCode](#opencode)
  - [Image einrichten](#image-einrichten)
  - [Modell und Aufwand](#modell-und-aufwand)
  - [Anbieter und Schlüssel](#anbieter-und-schlüssel)
  - [Eigene Konfigurationsdatei](#eigene-konfigurationsdatei)
  - [Modell auf diesem Rechner oder im lokalen Netz](#modell-auf-diesem-rechner-oder-im-lokalen-netz)
  - [LiteLLM](#litellm)
  - [Kosten und Budget](#kosten-und-budget)
  - [Training](#training)
  - [Grenzen von OpenCode](#grenzen-von-opencode)
- [Hooks und Filter des Projekts](#hooks-und-filter-des-projekts)
- [Was nicht geht](#was-nicht-geht)
- [Grenzen](#grenzen)
- [Dauer](#dauer)
<!-- /toc -->

## Voraussetzungen

- Linux mit KVM oder ein Mac mit Apple-Prozessor. Unter Linux braucht Ihr Benutzer Lese- und Schreibrecht auf `/dev/kvm`,
  meist über die Gruppe `kvm`. Ein macOS, das selbst in einer virtuellen Maschine läuft, reicht meist nicht. Geprüft wird
  die Sandbox auf x86-64 und auf dem Mac; Linux auf ARM ist vorgesehen, aber nicht erprobt. Unter Windows gibt es sie noch
  nicht.
- Rund 1,2 GB freier Platz für den Bau, mit eigenen Werkzeugen mehr, dazu der Platz für das fertige Image.
- Ein direkter Weg ins Netz. Muss aller Verkehr über einen Proxy, geht die Einrichtung nicht: `mergewarden` lädt zwar über
  `HTTPS_PROXY`, aber `msb` bekommt die Variable nicht und kann weder das Basis-Image noch ein Image aus einer Registry
  holen.
- Eine Anmeldung für Claude Code als Umgebungsvariable oder, für OpenCode, der API-Schlüssel eines Anbieters.

Dazu kommen `msb` (microsandbox) in der Fassung 0.8.7 und ein Image mit MergeWarden und dem Agenten. Beides richtet
`mergewarden sandbox-setup` ein, ohne weitere Angabe für Claude Code. MergeWarden vergleicht vor jedem Start die Prüfsummen von `msb` und lehnt jede andere
Fassung ab. Das MergeWarden im Image muss dieselbe Version haben wie das auf dem Host.

## Einrichten

Auf dem Rechner muss nur MergeWarden [installiert](guide.de.md#installieren) sein. Den Befehl gibt es ab Version 0.3.0.

Sehen Sie zuerst nach, ob in `.mergewarden/config.json` auf dem Basis-Branch schon `sandbox.image` steht:

- **Ein Image aus einer Registry**, etwa `registry.example.com/app-sandbox:1@sha256:…`: Rufen Sie
  `mergewarden sandbox-setup --image` mit genau diesem Wert auf und ändern Sie die Konfiguration nicht. Ein eigener Build hat
  meist eine andere Prüfsumme; stünde sie dort, startete die Sandbox bei allen anderen nicht mehr. Weiter geht es mit
  [Anmelden](#anmelden).
- **Ein Name ohne Registry**, etwa `mergewarden-sandbox:0.3.0-0123456789ab@sha256:…`: Dieses Image hat jemand auf dem
  eigenen Rechner gebaut. `--image` hilft nur, wo es schon geladen ist; sonst sucht der Befehl den Namen bei Docker Hub
  und findet es dort nicht. Überschreiben Sie die Zeile nicht, sondern bitten Sie die Person, das Image
  [für das Team](#ein-image-für-das-team) in eine Registry zu legen und den neuen Namen einzutragen. Nur wenn Sie allein am Projekt
  arbeiten, bauen Sie neu und ersetzen die Zeile.
- **Noch nichts**: Bauen Sie das Image.

```bash
mergewarden sandbox-setup
```

Er braucht weder Docker noch den Quellcode. Beim ersten Aufruf lädt und prüft er `msb` und das MergeWarden für den Gast.
Dann baut er das Image in einer virtuellen Maschine, meist in ein bis zwei Minuten. Am Ende gibt er eine Zeile aus:

```text
"image": "mergewarden-sandbox:0.3.0-0123456789ab@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
```

So geht es weiter:

1. Tragen Sie die Zeile im Abschnitt `sandbox` der Konfiguration ein und bringen Sie die Änderung in den Basis-Branch
   ([Projekt einstellen](#projekt-einstellen)). Der Befehl ändert die Datei nicht.
2. Setzen Sie das Token für Claude Code ([Anmelden](#anmelden)) oder den Schlüssel für OpenCode
   ([Anbieter und Schlüssel](#anbieter-und-schlüssel)).
3. Prüfen Sie beides mit `doctor` ([Prüfen](#prüfen)) und starten Sie den Agenten ([Ein Lauf](#ein-lauf)).

Hat sich nichts geändert, baut ein zweiter Aufruf nichts und gibt dieselbe Zeile aus. Brechen Sie den Befehl mit Strg+C
ab, kann die Bau-Maschine weiterlaufen. Der nächste Aufruf entfernt sie und alle anderen Reste, auch mit `--image`. Ohne
ihn endet sie spätestens nach 30 Minuten.

Nach einem Update von MergeWarden braucht das Projekt ein neues Image. Arbeiten Sie allein, rufen Sie den Befehl erneut auf
und tragen die neue Zeile ein. Im Team macht das eine Person, siehe [Ein Image für das Team](#ein-image-für-das-team).

Der ganze Ablauf ist auf einem Mac mit Apple-Prozessor und unter Linux auf x86-64 geprüft.

`msb` und die Images liegen unter `~/.cache/mergewarden/msb`. Ein anderes Verzeichnis nennt `MERGEWARDEN_MSB_HOME`. Sein
Pfad darf höchstens 53 Byte lang sein, weil `msb` darunter Sockets anlegt. Ersetzen Sie dann `$HOME/.cache/mergewarden/msb`
auch in allen `msb`-Befehlen auf dieser Seite.

MergeWarden entfernt alte Images nicht, und jedes belegt mehr als 500 MB. Sehen Sie nach, welche geladen sind, und entfernen
Sie die, die kein Projekt mehr in `sandbox.image` nennt:

```bash
MSB_HOME="$HOME/.cache/mergewarden/msb" "$HOME/.cache/mergewarden/msb/bin/msb" image list
MSB_HOME="$HOME/.cache/mergewarden/msb" "$HOME/.cache/mergewarden/msb/bin/msb" image rm mergewarden-sandbox:0.3.0-0123456789ab
```

### Werkzeuge des Projekts ergänzen

Im Image liegen Git, MergeWarden und Claude Code oder OpenCode, aber kein Compiler und keine Laufzeitumgebung. Tests und Checks
laufen in der Sandbox. Was sie brauchen, installiert ein Skript, hier `tools.sh`:

```bash
#!/bin/sh
set -eu
apt-get update
apt-get install -y --no-install-recommends nodejs npm
rm -rf /var/lib/apt/lists/*
```

```bash
mergewarden sandbox-setup --script tools.sh
```

- Das Skript läuft als Root in der Bau-Maschine, einem Debian 12. Es bekommt keine Dateien, Geheimnisse oder Variablen von
  Ihrem Rechner.
- Es erreicht nur öffentliche Adressen, also keinen Paketserver im lokalen Netz.
- Der Benutzer `agent` muss die Nummer 1000 behalten, und `git`, `mergewarden` und der Agent (`claude` oder
  `opencode`) müssen bleiben. Sonst lehnt der Befehl das Image ab.
- Danach entfernt der Befehl alle Setuid- und Setgid-Rechte.
- Lassen Sie keinen Prozess im Hintergrund laufen. Er kann den Bau aufhalten, bis dieser nach 30 Minuten abbricht.

Geben Sie das Skript bei jedem Aufruf an, sonst entsteht das Image ohne die Werkzeuge. Ändert sich das Skript, baut der
Befehl neu und gibt eine neue Zeile aus.

Die Kopie des Projekts enthält nichts, was Git ignoriert, also auch keine installierten Pakete. Legen Sie sie in das
Image, oder erlauben Sie die Hosts, von denen Ihr Paketmanager lädt.

### Eigenes Image mit Docker

Wer lieber ein `Dockerfile` pflegt, braucht dafür Docker und baut auf dem Image aus `sandbox-setup` auf. Übergeben Sie es
zuerst an Docker, mit dem Namen aus der ausgegebenen Zeile:

```bash
MSB_HOME="$HOME/.cache/mergewarden/msb" "$HOME/.cache/mergewarden/msb/bin/msb" image save \
  -o mergewarden-sandbox.tar mergewarden-sandbox:0.3.0-0123456789ab
docker load -i mergewarden-sandbox.tar
```

```dockerfile
FROM mergewarden-sandbox:0.3.0-0123456789ab
USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends nodejs npm \
 && rm -rf /var/lib/apt/lists/* \
 && find / -xdev -type f -perm /6000 -exec chmod a-s {} +
USER agent
```

Auch hier muss `agent` die Nummer 1000 behalten. `tail` und `timeout` müssen die aus den GNU coreutils bleiben, die das
Image mitbringt. Bauen, speichern und laden Sie das Image. Die letzte Zeile zeigt unter
`Config` die Datei, deren Name die Prüfsumme ist:

```bash
docker build --provenance=false -t app-sandbox:1 .
docker save -o app-sandbox.tar app-sandbox:1
MSB_HOME="$HOME/.cache/mergewarden/msb" "$HOME/.cache/mergewarden/msb/bin/msb" image load \
  -i app-sandbox.tar -t app-sandbox:1
tar -xOf app-sandbox.tar manifest.json
```

In die Konfiguration gehört dann `app-sandbox:1@sha256:` und diese Prüfsumme.

### Ein Image für das Team

Zwei Builds haben meist verschiedene Prüfsummen, das Projekt legt aber genau eine fest. Deshalb baut eine Person das
Image, legt es in eine Registry, und die anderen holen es dort. Das Image passt nur zu Rechnern mit demselben
Prozessortyp: Ein auf einem Mac gebautes läuft nicht unter Linux auf x86-64. Ein Team, das beides benutzt, kann sich also
kein `sandbox.image` teilen.

Wer baut, braucht zum Hochladen [skopeo](https://github.com/containers/skopeo), denn `msb` kann das nicht:

```bash
mergewarden sandbox-setup --script tools.sh
MSB_HOME="$HOME/.cache/mergewarden/msb" "$HOME/.cache/mergewarden/msb/bin/msb" image save \
  -o app-sandbox.tar mergewarden-sandbox:0.3.0-0123456789ab
skopeo login registry.example.com
skopeo copy docker-archive:app-sandbox.tar docker://registry.example.com/app-sandbox:1
```

Haben Sie das Image mit Docker gebaut, nehmen Sie das Archiv aus `docker save`. `msb image save` schreibt die Konfiguration
neu, dabei kann sich die Prüfsumme eines solchen Images ändern.

Alle rufen dann diesen Befehl auf, zuerst die Person, die gebaut hat. Er richtet auch `msb` ein und gibt die Zeile für die
Konfiguration aus:

```bash
mergewarden sandbox-setup \
  --image registry.example.com/app-sandbox:1@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef
```

Hinter `@` steht die Prüfsumme, die `sandbox-setup` beim Bau ausgegeben hat, bei einem Image aus Docker die aus
`manifest.json`. Die Registry zeigt eine andere an, die hier nicht passt. Stimmt die Prüfsumme nicht, entfernt der Befehl
das geholte Image wieder und bricht ab. Die Registry muss über HTTPS erreichbar sein. `--image` und `--script`
schließen sich aus.

Liegt unter dem Namen schon ein anderes Image, lädt der Befehl das neue zuerst zur Probe in ein zweites Verzeichnis und
vergleicht dort. Das kostet einen zweiten Download und vorübergehend den doppelten Platz. Bei einer falschen Prüfsumme
bleibt das geladene Image unverändert. Verloren geht das geladene Image nur, wenn das Image aus dem zweiten Download
nicht passt oder sich nicht prüfen lässt, etwa weil es sich in der Registry inzwischen geändert hat.

Im Image liegt das MergeWarden der Person, die es gebaut hat. Steigt das Team auf eine neue Version um, baut wieder eine
Person, lädt das Image unter einem neuen Tag hoch und trägt die neue Zeile ein. Die anderen aktualisieren MergeWarden und
rufen `sandbox-setup --image` mit dem neuen Wert auf.

### Anmeldung an einer privaten Registry

`msb` legt eine Anmeldung im Schlüsselbund ab. Sie gilt für die Registry, unabhängig vom `MSB_HOME`. Auf einem neuen
Rechner fehlt `msb` noch. Rufen Sie deshalb zuerst `sandbox-setup --image` auf: Das richtet `msb` ein und kann dann beim
Holen scheitern. Melden Sie sich an und wiederholen Sie den Aufruf:

```bash
MSB_HOME="$HOME/.cache/mergewarden/msb" "$HOME/.cache/mergewarden/msb/bin/msb" \
  registry login -u USER registry.example.com
```

`msb` legt das Passwort im Schlüsselbund des Systems ab. Wo es keinen gibt, etwa auf einem Server, schreibt `skopeo` die
Anmeldung in eine Datei, und `DOCKER_CONFIG` nennt deren Verzeichnis:

```bash
skopeo login --authfile "$HOME/.config/mergewarden/registry/config.json" registry.example.com
DOCKER_CONFIG="$HOME/.config/mergewarden/registry" mergewarden sandbox-setup \
  --image registry.example.com/app-sandbox:1@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef
```

In dieser Datei steht das Passwort nur in Base64, also lesbar. Nehmen Sie ein Token, das nur lesen darf.

Nehmen Sie dafür nicht `~/.docker/config.json`, wenn Sie Docker benutzen: `skopeo` entfernt daraus andere Einstellungen. Ohne
`DOCKER_CONFIG` liest `msb` eine Anmeldung, die Docker dort abgelegt hat.

Kennt `msb` schon eine Anmeldung für die Registry und kann den Schlüsselbund nicht lesen, scheitert der Aufruf auch mit
`DOCKER_CONFIG`. Die Anmeldung mit `msb registry login` ist unter Linux und auf dem Mac mit erfundenen Daten geprüft, der
Weg über `skopeo` unter Linux.

### Projekt einstellen

Die Einstellungen stehen in `.mergewarden/config.json` und gelten in der Fassung des Basis-Branch:

```json
{
  "sandbox": {
    "required": true,
    "image": "mergewarden-sandbox:0.3.0-0123456789ab@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef",
    "hosts": ["registry.npmjs.org"],
    "memory_mib": 4096,
    "cpus": 2
  }
}
```

| Schlüssel | Bedeutung | Vorgabe |
| --- | --- | --- |
| `off` | Harnesses, die ohne Sandbox laufen. Möglich ist nur `claude-code` | leer |
| `required` | Keine Ausnahme: `off` ist daneben ein Fehler, und ein freier Befehl hinter `--` wird abgelehnt | `false` |
| `image` | Name und Prüfsumme des Images für Claude Code, wie `sandbox-setup` sie ausgibt | keine, für Claude Code nötig |
| `images` | Images weiterer Harnesses nach Namen, heute `opencode` | leer |
| `hosts` | Weitere Hosts mit vollem Namen, nur Port 443. Der Host des Anbieters kommt von selbst dazu | leer |
| `memory_mib` | Arbeitsspeicher in MiB, mindestens 512 | 4096 |
| `cpus` | Prozessoren | 2 |

Geht die Sandbox in einem Projekt nicht, etwa wegen Git LFS oder unter Windows, schaltet es sie für Claude Code ab:

```json
{
  "sandbox": {
    "off": ["claude-code"]
  }
}
```

Claude Code läuft dann mit den Rechten Ihres Benutzerkontos, und jeder Start sagt das. Die Einstellung gilt für alle, die
am Projekt arbeiten; mit `--sandbox` verlangen Sie die Sandbox für einen einzelnen Aufruf trotzdem. Sie wirkt erst, wenn
sie auf dem Basis-Branch steht und, soweit Ihr Klon ihn kennt, auch auf dem Standard-Branch von `origin`. OpenCode lässt
sich nicht ausnehmen, weil es nicht um Erlaubnis fragt und ohne Sandbox vollen Zugriff auf Ihren Rechner hätte. Tragen
Sie `off` erst ein, wenn alle Beteiligten Version 0.3.0 oder neuer haben: Ältere Versionen lehnen den Schlüssel ab.

### Anmelden

Dieser Abschnitt gilt für Claude Code, für OpenCode siehe [Anbieter und Schlüssel](#anbieter-und-schlüssel).

Setzen Sie `CLAUDE_CODE_OAUTH_TOKEN` mit dem Token aus `claude setup-token` oder `ANTHROPIC_API_KEY`. Der Login aus
`claude auth login` gilt in der Sandbox nicht. Der Wert bleibt auf dem Host: Im Gast steht ein Platzhalter, den `msb`
erst auf dem Weg zu `api.anthropic.com` ersetzt.

Für das Abo gelten die [Bedingungen von Anthropic](https://code.claude.com/docs/en/legal-and-compliance), hier nach dem
Stand vom 2026-12-26. Die Anmeldung mit dem Abo ist für Claude Code und andere Programme von Anthropic gedacht, und Sie
dürfen sich damit im unveränderten Claude Code anmelden. Entwickler anderer Programme dürfen solche Zugänge weder sammeln
noch speichern oder vermitteln. In der Sandbox setzt MergeWarden auf Ihrem Rechner das Token in die Anfragen ein. Ob das
als Vermitteln gilt, sagen die Bedingungen nicht. Der API-Schlüssel ist der unstrittige Weg.

### Prüfen

`mergewarden --role human doctor` prüft Rechner und `msb`, dazu jedes eingetragene Image und die Anmeldung dafür, sobald
`sandbox.image` oder `sandbox.images` eingetragen ist. Es startet dabei keine virtuelle Maschine.

Vor einem Release mit Sandbox und bei jedem Wechsel des Sandbox-Backends gehört eine
menschliche Ausbruchsprüfung dazu; Vorgehen und Prüfpunkte stehen unter
Ausbruchsprüfung.

### MergeWarden aus dem Quellcode

Dieser Abschnitt gilt nur, wenn Sie Zugang zum Quellcode haben. Ein selbst gebautes MergeWarden trägt die Nummer eines
Releases, und `sandbox-setup` nähme dessen Programm für das Image oder fände kein Release. Bauen Sie das Image dann mit
Docker aus dem ausgecheckten Commit:

1. Rufen Sie einmal `mergewarden sandbox-setup` auf. Das installiert `msb`, auch wenn der Aufruf danach am fehlenden Release
   scheitert. Eine Zeile, die er ausgibt, brauchen Sie hier nicht.
2. Bauen Sie das Image. Der Befehl nennt Namen und Prüfsumme für `sandbox.image`.
3. Laden Sie das Archiv. Hinter `-t` steht der Name aus Schritt 2; er trägt die Version aus `Cargo.toml`.

```bash
cargo xtask sandbox-image
MSB_HOME="$HOME/.cache/mergewarden/msb" "$HOME/.cache/mergewarden/msb/bin/msb" image load \
  -i target/sandbox-image/claude-code.tar -t mergewarden-sandbox:0.3.0
```

Für OpenCode bauen Sie mit `cargo xtask sandbox-image --harness opencode`. Das Archiv heißt dann
`target/sandbox-image/opencode.tar`, das Image `mergewarden-sandbox-opencode`.

## Ein Lauf

```bash
mergewarden agent 42 --role developer --non-interactive --time-limit 120 \
  --harness claude-code --budget 5
```

1. MergeWarden prüft Einstellungen, Anmeldung, Projekt, `msb` und Image. Fehlt etwas, startet kein Agent, auch nicht
   ersatzweise auf dem Host.
2. Die virtuelle Maschine startet und bekommt einen Klon des Projekts samt Ihren noch nicht committeten Änderungen.
3. Der Agent arbeitet im Klon. Vor jedem Befehl an MergeWarden gehen seine Dateien an den Host. Der Host prüft sie,
   übernimmt sie in den Checkout und führt den Befehl aus. Den Zustand des Durchlaufs schreibt nur er.
4. Tests, Checks und Mutationen laufen in der Sandbox, vor `open-mr` auch der `pre-commit` des Projekts
   ([Hooks und Filter](#hooks-und-filter-des-projekts)). `open-mr` committet und pusht auf dem Host, ohne Hooks und
   Filter zu starten.
5. Am Ende, auch nach einem abgelaufenen Zeitlimit oder wenn Sie mit Strg+C abbrechen, beendet MergeWarden alle
   Prozesse des Agenten, holt den letzten Stand ab und beendet die Maschine. Ein Befehl, der dabei noch läuft, bricht ab,
   und eine Datei, die er gerade schreibt, kann unvollständig sein. Ein zweites Strg+C beendet sofort. Nimmt der Host den letzten Stand
   nicht an, steht das in der Ausgabe. Scheitert die Übergabe etwa an einer Größengrenze, sind diese Änderungen
   verloren.

Commits des Agenten bleiben in der Sandbox, seine Dateien kommen auf den Host. Bearbeiten Sie und der Agent dieselbe
Datei, meldet der Befehl den Konflikt, und auf dem Host bleibt vorerst Ihre Fassung. Mit seinem nächsten Befehl setzt
sich die Fassung des Agenten durch. Verloren geht keine: Die jeweils andere liegt als Patch unter `refused/` im
Laufverzeichnis, und am Ende nennt MergeWarden den Pfad. `…-refused.patch` enthält den abgelehnten Stand des Agenten,
`…-replaced.patch` Ihre ersetzte Fassung. MergeWarden wendet die Patches nicht an und committet sie nicht. Zum
Übernehmen committen Sie den Stand im Checkout und rufen `git apply --3way` auf. Für Dateien der Laufakte, etwa
`plan.md`, gibt es keinen Patch.

Scheitert das Schreiben in den Checkout, etwa weil die Platte voll ist, stellt MergeWarden den Stand davor wieder her.
Eine Datei, bei der das nicht gelingt, nennt es am Ende des Laufs. Prüfen Sie sie, bevor Sie weiterarbeiten.

Im Modus `acceptEdits` führt Claude Code auch in der Sandbox nur `mergewarden` und einfache Dateibefehle wie `mkdir`
und `mv` aus und lehnt andere Shell-Befehle ab. Das regelt Claude Code, nicht die Sandbox.

## OpenCode

OpenCode läuft nur in der Sandbox. Anbieter und Modell wählen Sie selbst. Ein
Lauf braucht ein Budget, ein Modell und, wenn der Anbieter einen verlangt, einen API-Schlüssel:

```bash
mergewarden agent 42 --role developer --non-interactive --time-limit 120 \
  --harness opencode --model openrouter/deepseek/deepseek-v4.1-flash-1214 --budget 2
```

### Image einrichten

OpenCode hat ein eigenes Image:

```bash
mergewarden sandbox-setup --harness opencode
```

Der Befehl gibt die Zeile für `sandbox.images.opencode` aus, die Sie auf dem Basis-Branch eintragen. `sandbox.image`
bleibt das Image für Claude Code, ein Projekt kann beide nennen. Fehlt das Image des gewählten Harness, startet kein
Agent.

```json
{
  "sandbox": {
    "images": {
      "opencode": "mergewarden-sandbox-opencode:0.3.0-0123456789ab@sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
    }
  }
}
```

`--script` und `--image` wirken wie beim Image für Claude Code, jeweils zusammen mit `--harness opencode`.

### Modell und Aufwand

Das Modell heißt immer `<Anbieter>/<Modell>`. Sie nennen es mit `--model` oder in der Tabelle `agents` des Projekts, am
besten unter `by_harness.opencode`. Die eingebauten Modelle (`sonnet` und so weiter) gelten für OpenCode nicht.
Einen Aufwand bekommt OpenCode nur, wenn `--effort` ihn nennt oder `by_harness.opencode.effort`, denn nicht jedes Modell
kennt Stufen. Vor dem Start fragt MergeWarden OpenCode in der VM nach Modell, Aufwand und Preis. Ein unbekanntes Modell
meldet es nach rund 30 Sekunden.

### Anbieter und Schlüssel

Drei Anbieter sind eingebaut:

| Anbieter | Variable auf Ihrem Rechner | Host |
| --- | --- | --- |
| `openrouter` | `OPENROUTER_API_KEY` | `openrouter.ai` |
| `anthropic` | `ANTHROPIC_API_KEY` | `api.anthropic.com` |
| `deepseek` | `DEEPSEEK_API_KEY` | `api.deepseek.com` |

In die VM kommt nur ein Platzhalter für den Schlüssel des gewählten Anbieters. Den echten Wert setzt `msb` erst auf dem
Weg zu dessen Host ein. Erreichbar sind nur dieser Host und die aus `sandbox.hosts`. Das Claude-Abo
(`CLAUDE_CODE_OAUTH_TOKEN`) bekommt OpenCode nie. Der Code, den der Agent liest, geht an den Anbieter.

Legen Sie für MergeWarden einen eigenen Schlüssel an und geben Sie ihm beim Anbieter ein Limit. Nur dieses Limit
begrenzt den Verbrauch sicher.

### Eigene Konfigurationsdatei

Andere Anbieter beschreibt eine Konfiguration von OpenCode, die Sie bei jedem Start mit `--harness-config <Datei>`
nennen:

```json
{
  "providers": {
    "acme": {
      "env": ["ACME_API_KEY"],
      "package": "@opencode/ai/providers/openai-compatible",
      "settings": { "baseURL": "https://llm.acme.example/v1" },
      "models": { "coder-1": { "cost": { "input": 0.5, "output": 1.5 } } }
    }
  }
}
```

Das Modell heißt dann `acme/coder-1`. Aus `baseURL` liest MergeWarden Host und Port, aus `env` die Variable mit dem
Schlüssel. Er geht im Header `authorization` mit, bei der Schnittstelle von Anthropic im Header `x-api-key`. Ohne `env`
und ohne `apiKey` läuft ein eigener Anbieter ohne Schlüssel. Preise gelten in US-Dollar je Million Tokens.

MergeWarden prüft die Datei, bevor etwas startet:

- Sie liegt außerhalb des Projekts, seiner Worktrees und des Laufverzeichnisses, ist JSON und höchstens 1 MiB groß. Kein
  Feldname steht doppelt darin.
- Kein Schlüssel steht im Klartext darin. Erlaubt ist der Name einer Variablen, in `env` oder als `{env:NAME}`.
  `{env:NAME}` ist nur als ganzer Wert und nur dort erlaubt, wo ein Schlüssel hingehört: in `apiKey` und anderen
  Einstellungen für eine Anmeldung, in Headern, die eine Anmeldung tragen (dort auch nach `Bearer`, `Basic`, `Token`
  oder `ApiKey`), und unter `mcp`. An anderer Stelle, etwa in `baseURL`, wird es abgelehnt, ebenso andere Ersetzungen
  wie `{file:…}`.
- `package` nennt nur Pakete, die OpenCode mitbringt (`@opencode/ai/…`).
- Nichts darin hebt die Vorgaben von MergeWarden auf: keine Schlüssel des alten Formats (`provider`, `agent`, `mode`,
  `permission`, `tools`), in `agents` nur Regeln mit `deny`, nichts gegen die Trainingssperre und OpenRouter nicht unter
  anderem Namen.

Die geprüfte Datei liegt in der VM, und der Agent kann sie lesen. Die Variablen, die sie nennt, bekommt kein Befehl, den
MergeWarden auf Ihrem Rechner für den Agenten ausführt. Ausgenommen sind `PATH`, `HOME`, `USER`, `LOGNAME`, `SHELL`,
`LANG`, `TMPDIR`, `TERM` und `LC_*`: Diese Variablen behalten die Befehle immer.

### Modell auf diesem Rechner oder im lokalen Netz

`baseURL` darf eine Adresse im lokalen Netz und einen eigenen Port nennen:

```json
{
  "providers": {
    "local": {
      "package": "@opencode/ai/providers/openai-compatible",
      "settings": { "baseURL": "http://192.0.2.10:11434/v1" },
      "models": { "coder": { "cost": { "input": 0, "output": 0 } } }
    }
  }
}
```

Die VM hat ihr eigenes `localhost`. Ein Modell auf Ihrem Rechner muss deshalb auf seiner Adresse im Netz lauschen, und
`baseURL` nennt diese. Über HTTP geht es nur ohne Schlüssel, und der Code geht dabei unverschlüsselt durch das Netz. Der
Preis 0 sagt, dass der Zugang nichts kostet, und unterdrückt die Warnung.

Führt der Name in `baseURL` auf eine private Adresse, schaltet MergeWarden den DNS-Schutz von `msb` für diese VM ab.
Erreichbar bleiben nur die freigegebenen Hosts.

### LiteLLM

Ein Gateway wie LiteLLM verlangt einen Schlüssel und deshalb HTTPS, direkt (`--ssl_certfile_path`) oder hinter einem
Proxy:

```json
{
  "providers": {
    "litellm": {
      "env": ["LITELLM_API_KEY"],
      "package": "@opencode/ai/providers/openai-compatible",
      "settings": { "baseURL": "https://litellm.example:4000/v1" },
      "discovery": { "format": "litellm" }
    }
  }
}
```

OpenCode liest Modelle und Preise aus LiteLLM, das Modell heißt `litellm/<Name in LiteLLM>`. Hat LiteLLM ein Zertifikat
einer eigenen Zertifizierungsstelle, nennen Sie deren Zertifikat mit `--harness-ca <Datei>`. Es gilt nur für den Host
aus `baseURL` und liegt wie die Konfiguration außerhalb des Projekts. Die Prüfung von Zertifikaten lässt sich nicht
abschalten. Setzen Sie am Schlüssel in LiteLLM ein Budget (`max_budget`).

### Kosten und Budget

MergeWarden zählt die Kosten mit, während der Agent läuft. Ist `--budget` erreicht, endet der Agent, der letzte Stand
kommt auf den Host, und der Ausgang ist derselbe wie bei Claude Code. Bei OpenRouter ist der Betrag der, den OpenRouter
meldet. Sonst berechnet OpenCode ihn aus Tokens und Preis, und er kann von der Rechnung abweichen.

Haben Sie bei OpenRouter einen eigenen Schlüssel eines Anbieters hinterlegt, kann der Preis dieses Anbieters im gemeldeten
Betrag fehlen; geprüft ist das nicht. Setzen Sie dann ein Limit bei diesem Anbieter, denn `--budget` greift womöglich nicht.

Kennt weder OpenCode noch Ihre Datei einen Preis, warnt MergeWarden einmal und startet trotzdem: `--budget` begrenzt
diesen Lauf dann nicht. Meldet der Anbieter selbst Beträge, zählen diese, und das Budget gilt wieder. Das Zeitlimit gilt
immer.

Am Ende stehen Modell, Tokens und Betrag auf `stderr` und in einer Zeile `agent.used` im Protokoll. Ein unbekannter
Betrag heißt dort unbekannt und steht nie als 0 da. Den Stand fragt MergeWarden bei OpenCode ab; scheitert eine Abfrage,
versucht es sie noch einmal. Nach dem Ende des Agenten wartet es darauf höchstens 45 Sekunden, danach nennt es die Zahlen
unvollständig.

Bricht die Verbindung mitten in einer Antwort ab, versucht OpenCode es noch einmal. Der Anbieter kann auch den
abgebrochenen Versuch berechnen, sein Betrag fehlt aber. MergeWarden nennt die Zahlen dann unvollständig. Bricht sie ab,
während OpenCode einen langen Verlauf zusammenfasst, meldet OpenCode das nicht, und der Hinweis fehlt.

Ist der Schlüssel ungültig oder das Guthaben erschöpft, endet der Lauf sofort und nennt die Meldung des Anbieters.
Steht Ihr Schlüssel darin, ersetzt MergeWarden ihn durch `<REDACTED>`.
Bringt OpenCode fünf Minuten lang nur Fehlversuche hervor, etwa bei dauerndem 429 oder ohne Verbindung, beendet
MergeWarden ihn.

### Training

Bei OpenRouter sendet MergeWarden mit jeder Anfrage `data_collection: deny`. OpenRouter wählt dann keine Anbieter, die
Eingaben zum Training nutzen dürfen. Erlauben kann das nur das Projekt auf dem Basis-Branch:

```json
{ "openrouter": { "allow_training": true } }
```

Bei allen anderen Anbietern gibt es keine solche Sperre. Dort gelten deren Bedingungen.

### Grenzen von OpenCode

- **Gesperrte Werkzeuge.** OpenCode darf im Gast alles außer `subagent`, `webfetch`, `websearch`, `question`, `skill`,
  `opencode_*`, `automation_*`, `classify`, `generate_image` und `generate_video`. Unteragenten, eigene Sitzungen,
  Aufträge nach Zeitplan, Klassifizieren und das Erzeugen von Bildern und Videos fragen Modelle, deren Kosten kein
  Schritt des Laufs zählt. Websuche, Seitenabruf und Skills bekommt auch Claude Code nicht, und Rückfragen beantwortet
  in diesem Lauf niemand. Die experimentellen Schalter von OpenCode sind aus, auch wenn Ihre Datei sie setzt.
  `--permission-mode` gilt nur für Claude Code und wird abgelehnt.
- **Dateien des Projekts wirken nicht,** weder `opencode.json` noch `AGENTS.md`, `CLAUDE.md` oder Plugins unter
  `.opencode/`.
- **Plugins, MCP-Server und Tokens außerhalb von `providers`** in Ihrer Datei prüft MergeWarden nicht. Sie laufen in der
  VM und können Geld ausgeben, das niemand zählt.
- **Budget und Trainingssperre schützen vor Versehen.** Der Platzhalter wirkt für jeden Prozess in der VM. Ein Agent kann
  den Anbieter aus der Shell selbst fragen.
- **Der Budgetstopp greift einige Schritte später,** der Lauf kann also etwas mehr kosten.
- **Ein hängender Versuch** endet erst mit dem Zeitlimit.
- **Keine IPv6-Adressen und kein `localhost`** als Adresse eines Anbieters, auch keine Adressen aus `127.0.0.0/8` und
  `169.254.0.0/16`.
- **Die IP-Adresse eines freigegebenen privaten Namens** ist auf dem freigegebenen Port ebenfalls erreichbar, aber ohne
  den Schlüssel.
- **Arbeitsspeicher:** `memory_mib: 512` ist für OpenCode zu wenig, 1024 reichen.

## Hooks und Filter des Projekts

Der Host startet für den Agenten keine Programme aus der Git-Konfiguration: keine Hooks, keinen `fsmonitor` und keine
Filter, Diff- oder Merge-Programme. Was der Agent in den Arbeitsstand geschrieben hat, läuft so nie auf Ihrem Rechner.

Den `pre-commit` führt stattdessen die Sandbox aus:

1. **Beim Start:** Zeigt `core.hooksPath` Ihres Checkouts auf einen Ordner im Projekt, etwa `.husky/_`, bekommt der Klon
   dieselbe Einstellung. Von den Dateien, die git direkt in diesem Ordner ignoriert, kommen nur die mit, die nach einem
   git-Hook heißen (`pre-commit` und so weiter), dazu `h`, `husky.sh` und `.gitignore`; zusammen höchstens 4 MiB. Führt
   ein symbolischer Link zu dem Ordner, bekommt der Klon weder Einstellung noch Dateien. Der Agent kann lesen, was
   mitkommt.
2. **Bei `open-mr`:** Bevor der Stand an den Host geht, läuft `git hook run pre-commit` im Klon. Als vorgemerkt gilt alles,
   was sich vom Stand des Hosts unterscheidet, auch was der Agent selbst schon committet hat. Der Index des Agenten
   bleibt, wie er ist. Ohne Änderung läuft kein Hook.
3. **Scheitert der Hook,** geht `open-mr` nicht an den Host, es entsteht kein Commit, und die Antwort enthält das Ende
   seiner Ausgabe (höchstens 8 KiB).
4. **Ändert der Hook Dateien,** etwa beim Formatieren, gehen die Änderungen mit an den Host. MergeWarden sagt das. Passen
   Test und Review dann nicht mehr zum Stand, lehnt `open-mr` ab: Test und Review wiederholen und `open-mr` erneut
   aufrufen. Beim zweiten Mal ändert ein Formatierer nichts mehr.

Was dabei nicht läuft:

- `commit-msg` und `prepare-commit-msg`, weil die Commit-Nachricht erst auf dem Host entsteht.
- Hooks unter `.git/hooks`, also auch die des Werkzeugs `pre-commit`, das sich dort einträgt. Sie gehören zu Ihrem
  Checkout und gehen nicht in die Sandbox.
- Hooks außerhalb des Projekts, etwa ein globales `core.hooksPath`.

Braucht der Hook Werkzeuge, die im Image fehlen, scheitert er, und mit ihm `open-mr`. Ergänzen Sie das Image dann mit
einem [Einrichtungsskript](#werkzeuge-des-projekts-ergänzen). Das Ergebnis des Hooks ist wie jedes Testergebnis eine
Aussage des Gasts; verbindlich ist die Pipeline.

## Was nicht geht

- Projekte mit Git-Filtern (etwa Git LFS) und gefüllten Submodulen: Der Start lehnt sie ab und nennt den Pfad.
- `mergewarden deps`: Der Paketmanager würde Code des Projekts auf dem Host ausführen.
- Projekte, deren gepackte Git-Geschichte größer als 512 MiB ist.
- Stände über 2 GiB oder 200.000 Dateien, eine Übergabe über 256 MiB und mehr als 4 GiB neue Dateien je Start
  von `mergewarden agent`. Bauergebnisse gehören in `.gitignore`.
- `git log` über das Ende eines flachen Klons hinaus: Mit `--depth` geklonte Projekte brauchen in der Sandbox die volle
  Geschichte (`git fetch --unshallow`).
- Ein Laufverzeichnis, das die Wurzel des Repositorys ist (`--state-file .`): Der Agent könnte dort die Laufakte ändern.
- Andere Agenten als Claude Code und OpenCode. Ein freier Befehl hinter `--` läuft ohne Sandbox.

## Grenzen

- **Ein erlaubter Host ist auch ein Weg nach außen.** Der Agent kann dorthin alles schicken, was er im Projekt lesen
  kann, auch an den Anbieter des Modells. Tragen Sie unter `hosts` nur ein, was das Projekt braucht.
- **Testergebnisse sind Aussagen des Gasts.** Der Agent kann sie beeinflussen. Verbindlich ist die Pipeline.
- **Nach dem Lauf endet der Schutz.** Die Dateien des Agenten liegen dann in Ihrem Checkout. Wer dort Tests, Skripte
  oder Git-Hooks startet oder das Projekt in einer Entwicklungsumgebung öffnet, die Aufgaben selbst ausführt, startet
  Code des Agenten ohne Sandbox. Sehen Sie sich den Diff vorher an.
  Das gilt auch für Befehle von MergeWarden, die Sie selbst starten, auch über ein Werkzeug wie den Monitor: `open-mr`
  und `advance` committen in Ihrem Checkout mit dessen Hooks und Filtern, und `close` kann beim Löschen des Branches
  den Hook `reference-transaction` starten.
- **Die Einstellungen gelten für `mergewarden agent`.** Wer `mergewarden broker start` aufruft und einen Agenten selbst
  startet, umgeht sie. MergeWarden liest sie vom Basis-Branch des Aufrufs und vom Standard-Branch von
  `origin`. Kennt der Klon diesen nicht (`git remote set-head origin --auto` trägt ihn ein), kann ein anderer
  Basis-Branch die Sandbox für Claude Code abschalten oder `required` umgehen.
- **Der Schutz hängt an `msb` und der Virtualisierung des Systems.** Eine Lücke dort ist eine Lücke der Sandbox.
- **Vor Programmen unter Ihrem eigenen Benutzerkonto schützt die Sandbox nicht.** Ein solches Programm könnte `msb` oder
  das Image zwischen Prüfung und Start austauschen, aber auch Ihren Checkout direkt ändern. Der Agent in der Sandbox
  kommt an diese Dateien nicht heran.

## Dauer

Der Start dauert bei einem Projekt mit 5.000 Dateien rund vier Sekunden. Jeder Befehl an MergeWarden kostet
eine halbe bis eine Sekunde mehr als auf dem Host. So hat es das Projekt MergeWarden gemessen.
