# Sprache

> **Deutsch** · [English](language.en.md)

> Stand: Version 0.1.0, 2026-12-04

MergeWarden spricht Deutsch und Englisch. Das gilt für jede Ausgabe, die Hilfe,
Fehlermeldungen und die Laufzeile. Kommando- und Optionsnamen bleiben englisch,
weil Skripte und Agenten sie aufrufen.

Dasselbe Prinzip gilt für diese Dokumentation: Jede Seite existiert paarweise,
`cargo xtask docs` prüft den Gleichstand, und die README zeigt die Anzahl der
geprüften Paare als Badge (Metriken).

## Sprachwahl

Die Sprache wird in dieser Reihenfolge bestimmt; die erste Fundstelle gilt:

1. `--lang de` oder `--lang en` (auch `--lang=de`).
2. `MERGEWARDEN_LANG=de|en`.
3. Die Locale-Variablen `LC_ALL`, `LC_MESSAGES`, `LANG` – `de_DE.UTF-8` wählt
   Deutsch, jede andere Sprache Englisch. `C`, `POSIX` und leere Werte zählen
   als nicht gesetzt.
4. Ohne Treffer: Deutsch.

`--lang` wirkt auch, wenn es hinter dem Unterkommando steht, solange es nicht
durch `--` vom Parser getrennt ist.

```bash
cargo run -p mergewarden -- --lang en status
MERGEWARDEN_LANG=en cargo run -p mergewarden -- status
LANG=de_DE.UTF-8 cargo run -p mergewarden -- status
```

## Ausgabe

Die Laufzeile nennt Ticket, Phase und Rework-Zähler. Phasen werden
übersetzt, die gespeicherten Werte nicht:

```text
Ticket local:42 | Phase Planung | Nacharbeiten 0/3
ticket local:42 | phase Planning | reworks 0/3
```

Fehler erscheinen als ein Satz mit der Präfix-Markierung `Fehler:` bzw.
`error:`. Erfolgreiche Übergänge nennen das Ereignis und danach den neuen
Zustand.

## Hilfe

`--help` und `help <kommando>` sind übersetzt, sobald die Sprache feststeht.
Die Übersetzung entsteht vor dem Parsen, deshalb gilt `--lang` auch für die
Hilfe selbst.

## Texte pflegen

Jede Meldung steht genau einmal im Katalog
`crates/mergewarden_text/src/text.rs` und trägt beide Fassungen. Platzhalter
sind `{0}`, `{1}`, … und werden in der Reihenfolge der Aufrufargumente ersetzt:

```rust
REWORKED {
    de: "Nacharbeit angefordert",
    en: "rework requested",
},
```

Neue Meldungen erhalten immer beide Sprachen. Zwei Tests sichern das ab: keine
Fassung darf leer sein, und beide Fassungen müssen dieselben Platzhalter
verwenden. Wer eine Meldung mit Platzhaltern hinzufügt, prüft zusätzlich die
Darstellung in `crates/mergewarden/src/i18n/render.rs`.

Ein fester Satz außerhalb des Katalogs ist ein Befund: `cargo xtask texts` meldet
ihn mit Datei und Zeile. Entweder wandert er in den Katalog, oder `// text-ok:
<Grund>` vor dem Literal begründet die Ausnahme. Die Altlast steht in
`docs/texts-baseline.json`; sie darf nur kürzer werden (`cargo xtask texts --fix`
schreibt sie neu).

## Grenzen

Übersetzt wird nur, was MergeWarden selbst formuliert. Gründe für eine
Nacharbeit oder einen Abbruch bleiben unverändert, weil sie vom Aufrufer
stammen. Die Domäne kennt keine Sprache: Sie liefert Daten und strukturierte
Fehler, Sätze entstehen ausschließlich im Treiber.

Die Gerüsttexte von `clap` (`Usage:`, `Commands:`, `Options:`) bleiben Englisch;
sie gehören zur Bibliothek, nicht zu MergeWarden.
