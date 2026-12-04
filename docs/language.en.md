# Language

> [Deutsch](language.md) · **English**

> Status: version 0.1.0, 2026-12-04

MergeWarden speaks German and English. This covers every message, the help, the
errors and the run line. Command and option names stay English because scripts
and agents call them.

The same principle applies to this documentation: every page exists as a pair,
`cargo xtask docs` checks that they match, and the README shows the number of
checked pairs as a badge (metrics).

## Language selection

The language is resolved in this order; the first match wins:

1. `--lang de` or `--lang en` (also `--lang=de`).
2. `MERGEWARDEN_LANG=de|en`.
3. The locale variables `LC_ALL`, `LC_MESSAGES`, `LANG` – `de_DE.UTF-8` selects
   German, every other language English. `C`, `POSIX` and empty values count as
   unset.
4. Without a match: German.

`--lang` also works behind the subcommand, as long as it is not separated from
the parser by `--`.

```bash
cargo run -p mergewarden -- --lang en status
MERGEWARDEN_LANG=en cargo run -p mergewarden -- status
LANG=de_DE.UTF-8 cargo run -p mergewarden -- status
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

## Help

`--help` and `help <command>` are translated once the language is known. The
translation happens before parsing, which is why `--lang` also applies to the
help itself.

## Maintaining messages

Every message lives exactly once in the catalogue
`crates/mergewarden_text/src/text.rs` and carries both versions. Placeholders
are `{0}`, `{1}`, … and are replaced in the order of the call arguments:

```rust
REWORKED {
    de: "Nacharbeit angefordert",
    en: "rework requested",
},
```

New messages always receive both languages. Two tests guard this: neither
version may be empty, and both versions must use the same placeholders. When a
message with placeholders is added, check the rendering in
`crates/mergewarden/src/i18n/render.rs` as well.

A fixed sentence outside the catalogue is a finding: `cargo xtask texts` reports
it with file and line. Either it moves into the catalogue, or `// text-ok:
<reason>` before the literal justifies the exception. The legacy stock stands in
`docs/texts-baseline.json`; it may only get shorter (`cargo xtask texts --fix`
rewrites it).

## Limits

Only what MergeWarden formulates itself is translated. Reasons for a rework
or an abort stay unchanged because the caller supplies them. The domain knows no
language: it delivers data and structured errors, sentences are built in the
driver only.

The scaffolding of `clap` (`Usage:`, `Commands:`, `Options:`) stays English; it
belongs to the library, not to MergeWarden.
