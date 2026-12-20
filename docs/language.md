# Language

> [Deutsch](language.de.md) · **English**

> Status: version 0.2.0, 2026-12-20

MergeWarden speaks German and English. This covers every message, the help, the
errors and the run line. Command and option names stay English because scripts
and agents call them.

## Language selection

The language is resolved in this order; the first match wins:

1. `--lang de` or `--lang en` (also `--lang=de`).
2. `MERGEWARDEN_LANG=de|en`.
3. The locale variables `LC_ALL`, `LC_MESSAGES`, `LANG` – `de_DE.UTF-8` selects
   German, every other language English. `C`, `POSIX` and empty values count as
   unset.
4. Without a match: English.

`--lang` also works behind the subcommand, as long as it is not separated from
the parser by `--`.

```bash
mergewarden --lang en status
MERGEWARDEN_LANG=en mergewarden status
LANG=de_DE.UTF-8 mergewarden status
```

## Output

The run line names ticket, phase and rework counter. Phases are translated,
the persisted values are not:

```text
Ticket local:42 | Phase Planung | Nacharbeiten 0/3
ticket local:42 | phase Planning | reworks 0/3
```

Errors appear as a single sentence with the prefix `Fehler:` or `error:`.
Successful transitions name the event and then the new state.

## Language of the agent

The language in which an agent writes the plan, findings and report does not depend on `--lang`. It is set
per project in `prompts.output_language` (default `en`) and also decides whether the German or the English
default text of the prompt applies. The guide describes the setting in the section "Prompts per role".

## Help

`--help` and `help <command>` are translated once the language is known. The
translation happens before parsing, which is why `--lang` also applies to the
help itself.

## Limits

Only what MergeWarden formulates itself is translated. Reasons for a rework
or an abort stay unchanged because the caller supplies them.

The scaffolding of `clap` (`Usage:`, `Commands:`, `Options:`) stays English; it
belongs to the library, not to MergeWarden.
