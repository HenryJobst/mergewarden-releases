# Sprache

> **Deutsch** · [English](language.md)

> Stand: Version 0.2.0, 2026-12-20

MergeWarden spricht Deutsch und Englisch. Das gilt für jede Ausgabe, die Hilfe,
Fehlermeldungen und die Laufzeile. Kommando- und Optionsnamen bleiben englisch,
weil Skripte und Agenten sie aufrufen.

## Sprachwahl

Die Sprache wird in dieser Reihenfolge bestimmt; die erste Fundstelle gilt:

1. `--lang de` oder `--lang en` (auch `--lang=de`).
2. `MERGEWARDEN_LANG=de|en`.
3. Die Locale-Variablen `LC_ALL`, `LC_MESSAGES`, `LANG`: `de_DE.UTF-8` wählt
   Deutsch, jede andere Sprache Englisch. `C`, `POSIX` und leere Werte zählen
   als nicht gesetzt.
4. Ohne Treffer: Englisch.

`--lang` wirkt auch, wenn es hinter dem Unterkommando steht, solange es nicht
durch `--` vom Parser getrennt ist.

```bash
mergewarden --lang en status
MERGEWARDEN_LANG=en mergewarden status
LANG=de_DE.UTF-8 mergewarden status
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

## Sprache des Agenten

Die Sprache, in der ein Agent Plan, Befunde und Bericht schreibt, hängt nicht an `--lang`. Sie steht je
Projekt in `prompts.output_language` (Vorgabe `en`) und bestimmt auch, ob der deutsche oder der englische
Standardtext des Prompts gilt. Das Handbuch beschreibt die Einstellung im Abschnitt „Prompts je Rolle“.

## Hilfe

`--help` und `help <kommando>` sind übersetzt, sobald die Sprache feststeht.
Die Übersetzung entsteht vor dem Parsen, deshalb gilt `--lang` auch für die
Hilfe selbst.

## Grenzen

Übersetzt wird nur, was MergeWarden selbst formuliert. Gründe für eine
Nacharbeit oder einen Abbruch bleiben unverändert, weil sie vom Aufrufer
stammen.

Die Gerüsttexte von `clap` (`Usage:`, `Commands:`, `Options:`) bleiben Englisch;
sie gehören zur Bibliothek, nicht zu MergeWarden.
