<!-- badges:start -->
[![AI Kosten](https://img.shields.io/badge/AI_Kosten-rund_4677_USD-blue)](docs/development-effort.de.md)
[![Tests](https://img.shields.io/badge/Tests-6614-blue)](docs/development-effort.de.md)
[![Rust LoC](https://img.shields.io/badge/Rust_LoC-250k-blue)](docs/development-effort.de.md)
[![Zeilenabdeckung](https://img.shields.io/badge/Zeilenabdeckung-92_%25-green)](docs/development-effort.de.md)
<!-- badges:end -->
[![Sponsor](https://img.shields.io/badge/Sponsor-GitHub%20Sponsors-EA4AAA?logo=githubsponsors&logoColor=white)](https://github.com/sponsors/HenryJobst)

# MergeWarden - Releases

> **Deutsch** · [English](README.md)

MergeWarden ist die deterministische Leitplanke für KI-gestützte
Entwicklungsabläufe: Ein Agent plant, setzt um und liefert. MergeWarden prüft, dass
der Ablauf eingehalten wird, und erzwingt menschliche Freigaben dort, wo sie sich
nicht delegieren lassen. Die Webseite steht unter
[mergewarden.de](https://mergewarden.de).

Dieses Repository enthält nur, was zum Herunterladen und Nutzen gehört: die
fertigen Programme, ihre Prüfsummen und die Lizenzhinweise. Der Quellcode von
MergeWarden liegt in einem anderen, nicht öffentlichen Repository.

## Was MergeWarden anders macht

Die meisten Leitplanken für Coding-Agenten sind Anweisungen in einem Prompt. Ein
Agent kann sie übergehen, missverstehen oder sich um sie herumreden. MergeWarden
hält die Regeln außerhalb des Agenten, in Code, den der Agent nicht ändern kann.

- **Prüfungen ohne Modell.** Den Plan gegen die Akzeptanzkriterien, die Tests, die
  Befunde eines Reviews und die Prüfung vor dem Merge prüft deterministischer
  Code. Dieselbe Eingabe ergibt dasselbe Ergebnis.
- **Freigaben nur durch Menschen.** Plan, Code, Ausnahmen und der Abschluss eines
  Durchlaufs brauchen die Rolle `human`. Keine Agentenrolle kann sich dieses Recht
  selbst geben. Eine Freigabe ist an den bestätigten Stand gebunden; ändert sich
  der Plan danach, ist sie ungültig.
- **Keine Zugangsdaten für den Agenten.** Der Agent startet ohne Tokens für GitHub
  oder GitLab. Ein eigener Broker-Prozess hält sie und spricht mit dem Host, und
  vor jedem Beitrag läuft eine Geheimnisprüfung.
- **Sandbox als Vorgabe.** `mergewarden agent --harness …` startet Claude Code oder
  OpenCode in einer kleinen virtuellen Maschine auf Ihrem Rechner. Der Agent sieht
  dort eine Kopie des Projekts, aber nicht Ihr Home-Verzeichnis, Ihren
  Schlüsselbund oder Ihre Tokens, und er erreicht nur erlaubte Hosts.
  `mergewarden sandbox-setup` richtet sie ohne Docker ein
  ([Anleitung](docs/sandbox.de.md)).
- **Regeln aus dem Basis-Branch.** Konfiguration, Regeln, Prompts und
  Freigaberegeln kommen aus dem Basis-Branch, nie aus dem Arbeitsbaum des
  Agenten. Der Agent kann nicht ändern, wonach er geprüft wird.
- **Nachweise statt Meldungen.** Ob etwas erledigt ist, ergibt sich aus dem
  Durchlauf: aus Tests, die MergeWarden selbst ausführt, aus dem Diff und aus der
  Pipeline. Regeln erkennen gelöschte, abgeschaltete und abgeschwächte Tests. Mit
  der optionalen Rolle Tester müssen Tests vor der Implementierung fehlschlagen
  und danach grün sein.
- **Zwei Programme, kein Dienst.** Kommandozeile und MCP-Server bieten dieselben
  Aktionen. Es läuft kein Hintergrunddienst, und MergeWarden betreibt keinen
  gehosteten Dienst, der Ihren Code ausführt.

Die Sandbox läuft unter Linux mit KVM (geprüft auf x86-64) und auf Macs mit
Apple-Prozessor, noch nicht unter Windows. Ein Projekt kann sie für Claude Code
abschalten. Dann läuft der Agent mit den Rechten der Person, die ihn startet,
ebenso ein freier Befehl hinter `--`. Was MergeWarden noch nicht leistet und was
dagegen geplant ist, steht unter
[Grenzen](docs/how-it-works.de.md#grenzen).

## Inhalt eines Releases

Jedes Release unter [Releases](../../releases) enthält je Plattform (Linux x86_64, Linux aarch64, macOS aarch64) ein Archiv mit:

- `mergewarden`: die Kommandozeile,
- `mergewarden-mcp`: der MCP-Server,
- der `LICENSE` und den Lizenzhinweisen der verwendeten Bibliotheken (`NOTICE`),
- `README.de.md`, `AGENTS.de.md` (englisch: `README.md`, `AGENTS.md`) und der Dokumentation (`docs/`).

Dazu kommt die Datei `SHA256SUMS` mit den Prüfsummen aller Archive; `SHA256SUMS.minisig` ist ihre minisign-Signatur. Prüfen Sie erst die Signatur, dann die Prüfsumme des Archivs; der öffentliche Schlüssel und die Befehle stehen in [AGENTS.de.md](AGENTS.de.md#installieren).

Wie ein Agent MergeWarden installiert und nutzt, steht in [AGENTS.de.md](AGENTS.de.md).

<!-- docs:start -->
## Dokumentation

- [Nutzerhandbuch](docs/guide.de.md)
- [Sandbox für den Agenten](docs/sandbox.de.md)
- [MCP-Server](docs/mcp.de.md)
- [Glossar](docs/glossary.de.md)
- [Sprache](docs/language.de.md)
- [Funktionsweise und Vertrauensmodell](docs/how-it-works.de.md)
- [Einordnung zum Stand der KI-gestützten Entwicklung](docs/landscape-assessment.de.md)
- [Entwicklungsaufwand](docs/development-effort.de.md)
<!-- docs:end -->

## Rückmeldungen

Der Quellcode ist nicht öffentlich, deshalb gibt es keine Pull Requests für das Programm. Fehlermeldungen, Wünsche und Fragen gehören als [Issue](../../issues) in dieses Repository; [CONTRIBUTING.de.md](CONTRIBUTING.de.md) sagt, was hilft.

## Projekt unterstützen

MergeWarden ist unter seiner Lizenz frei nutzbar. Die Entwicklung läuft mit KI-Modellen. Dafür zahle ich laufende Abonnements bei Anthropic und ChatGPT. Das Badge „AI Kosten“ oben zeigt nicht diese Kosten, sondern was dieselbe Nutzung bei Abrechnung nach Token kosten würde. Wer MergeWarden nutzt und etwas beitragen möchte, kann es über [GitHub Sponsors](https://github.com/sponsors/HenryJobst) tun, einmalig oder monatlich. Das ist freiwillig; der Funktionsumfang hängt nicht davon ab.

## Lizenz

MergeWarden steht unter der [Functional Source License 1.1, Apache 2.0 Future
License](LICENSE) (`FSL-1.1-ALv2`), Copyright 2026 Henry Jobst. Die Lizenz erlaubt
jede nicht kommerzielle Nutzung sowie die kommerzielle Nutzung, die nicht mit dem
Produkt konkurriert. Zwei Jahre nach der Veröffentlichung einer Version gilt für
diese Version Apache 2.0. Der Lizenztext liegt jedem Archiv bei.

Das ist keine Open-Source-Lizenz im Sinne der Open Source Definition; der Quellcode
wird nicht mitgeliefert. Der Name „MergeWarden“ ist von der Lizenz nicht erfasst
(siehe Abschnitt „Trademarks“ der `LICENSE`).
