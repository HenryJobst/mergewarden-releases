# Hinweise für KI-Agenten

> **Deutsch** · [English](AGENTS.md)

> Stand: Version 0.2.0, 2026-12-20

## Worum es geht

Dieses Repository verteilt die fertigen Programme von MergeWarden, der
deterministischen Leitplanke für KI-gestützte Entwicklung: Ein Agent plant, setzt um
und liefert; MergeWarden prüft den Ablauf und erzwingt menschliche Freigaben. Hier
liegt **kein Quellcode**. Es gibt nichts zu bauen und nichts zu ändern; Änderungen
am Programm sind nicht Teil dieses Repositories.

## Installieren

1. Das Archiv des neuesten Releases für das eigene System von der Seite
   Releases laden. Die Archive heißen
   `mergewarden-<version>-<plattform>.tar.gz`; Plattformen sind `linux-x86_64`,
   `linux-aarch64` und `macos-aarch64`.
2. Erst die Signatur von `SHA256SUMS` prüfen, dann die Prüfsumme des Archivs, bevor etwas
   ausgeführt wird. Der öffentliche Schlüssel von minisign lautet
   `RWRnz6Jm5mu5cS8jeIZNnbgoW608gXDYXl1u9mXqdXFhsYJe6AiwYEAc`:
   `minisign -Vm SHA256SUMS -P RWRnz6Jm5mu5cS8jeIZNnbgoW608gXDYXl1u9mXqdXFhsYJe6AiwYEAc` und
   `sha256sum --check --ignore-missing SHA256SUMS`.
3. `mergewarden` (Kommandozeile) und `mergewarden-mcp` (MCP-Server) in ein
   Verzeichnis legen, das im `PATH` steht.
4. Prüfen: `mergewarden --lang de status` in einem Projektverzeichnis.

Nichts davon verlangt Rust oder einen Compiler. Ein Agent führt keine Skripte aus
dem Netz aus und installiert nur, was die Nutzerin oder der Nutzer ihn zu
installieren bittet.

## Ein Projekt einrichten

Das ist Sache einer Person (`--role human`), nicht eines Agenten:

```bash
mergewarden --role human init
git add .mergewarden && git commit -m "mergewarden: set up the project"
mergewarden --role human doctor
```

`init` legt `.mergewarden/config.json`, die Vorlage der Freigaberegeln und die
Labels am Host an. `doctor` ändert nichts und prüft Konfiguration, Zugang, Schutz
des Basis-Branches und Labels. MergeWarden liest Konfiguration und Regeln aus dem
Basis-Branch; die Dateien müssen dort stehen, bevor sie gelten. Die Einzelheiten
stehen im Nutzerhandbuch (Abschnitt „Einrichtung“).

## Nutzen

Ein Durchlauf gehört zu genau einem Ticket und liegt unter
`.mergewarden/runs/<ticket>/`:

```bash
mergewarden start 42
mergewarden status
mergewarden --lang de status
```

Für Agenten ist der MCP-Server der direkte Weg. Er bietet dieselben Aktionen als
Werkzeuge an und läuft über stdio:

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

Die Rolle wird beim Start des Servers festgelegt: `--role
analyst|developer|reviewer|tester` für Agenten.

## Regeln für Agenten

- Eine Freigabe (Plan, Code, Ausnahme, Abbruch) erteilt ein Agent nie selbst. Dafür
  gibt es die Rolle `human`; ein Agent startet sie nicht und umgeht sie nicht.
- `.mergewarden/config.json` und die Freigaberegeln ändert nur eine Person.
  Ein Agent passt sie nicht an, um eine Prüfung zu bestehen.
- Zugangsdaten (`GITHUB_TOKEN`, `GITLAB_TOKEN`) gehören in die Umgebung der
  Person, nie in Befehle, Dateien, Tickets oder Protokolle.
- Ein Agent überspringt keinen Schritt des Durchlaufs und deutet einen Befund nicht um.
  Meldet MergeWarden einen Fehler, behebt er die Ursache.

## Weiterführend

- [Nutzerhandbuch](docs/guide.de.md), [MCP-Server](docs/mcp.de.md) und
  [Glossar](docs/glossary.de.md).
- Webseite: [mergewarden.de](https://mergewarden.de).

## Lizenz

Functional Source License 1.1, Apache 2.0 Future License (`FSL-1.1-ALv2`), siehe
[LICENSE](LICENSE). Wer MergeWarden weitergibt, legt den Lizenztext bei.
