<!-- badges:start -->
[![AI Kosten](https://img.shields.io/badge/AI_Kosten-rund_4677_USD-blue)](docs/development-effort.md)
[![Tests](https://img.shields.io/badge/Tests-3369-blue)](docs/development-effort.md)
[![Zeilenabdeckung](https://img.shields.io/badge/Zeilenabdeckung-92_%25-green)](docs/development-effort.md)
<!-- badges:end -->

# MergeWarden: Programme

> **Deutsch** · [English](README.en.md)

> **Entwurf.** Dieses Repository ist noch nicht öffentlich und enthält noch keine
> Programme. Plattformen, Dateinamen und Links stehen noch nicht fest.

MergeWarden ist die deterministische Leitplanke für KI-gestützte
Entwicklungsabläufe: Ein Agent plant, setzt um und liefert. MergeWarden prüft, dass
der Ablauf eingehalten wird, und erzwingt menschliche Freigaben dort, wo sie sich
nicht delegieren lassen. Die Webseite steht unter
[mergewarden.de](https://mergewarden.de).

Dieses Repository enthält nur, was zum Herunterladen und Nutzen gehört: die
fertigen Programme, ihre Prüfsummen und die Lizenzhinweise. Der Quellcode von
MergeWarden liegt in einem anderen, nicht öffentlichen Repository.

## Inhalt eines Releases

Jedes Release unter [Releases](../../releases) soll enthalten:

- `mergewarden`: die Kommandozeile,
- `mergewarden-mcp`: der MCP-Server,
- Prüfsummen der Archive,
- diese `LICENSE` und die Lizenzhinweise der verwendeten Bibliotheken.

Wie ein Agent MergeWarden installiert und nutzt, steht in [AGENTS.md](AGENTS.md).

<!-- docs:start -->
## Dokumentation

- [Nutzerhandbuch](docs/guide.md)
- [MCP-Server](docs/mcp.md)
- [Glossar](docs/glossary.md)
- [Sprache](docs/language.md)
- [Funktionsweise und Vertrauensmodell](docs/how-it-works.md)
- [Einordnung zum Stand der KI-gestützten Entwicklung](docs/landscape-assessment.md)
- [Entwicklungsaufwand](docs/development-effort.md)
<!-- docs:end -->

## Lizenz

MergeWarden steht unter der [Functional Source License 1.1, Apache 2.0 Future
License](LICENSE) (`FSL-1.1-ALv2`), Copyright 2026 Henry Jobst. Die Lizenz erlaubt
jede nicht kommerzielle Nutzung sowie die kommerzielle Nutzung, die nicht mit dem
Produkt konkurriert. Zwei Jahre nach der Veröffentlichung einer Version gilt für
diese Version Apache 2.0. Der Lizenztext liegt jedem Archiv bei.

Das ist keine Open-Source-Lizenz im Sinne der Open Source Definition; der Quellcode
wird nicht mitgeliefert. Der Name „MergeWarden“ ist von der Lizenz nicht erfasst
(siehe Abschnitt „Trademarks“ der `LICENSE`).
