# Mitwirken

> **Deutsch** · [English](CONTRIBUTING.md)

> Stand: Version 0.3.2, 2026-12-30

Der Quellcode von MergeWarden ist nicht öffentlich, deshalb gibt es keine Pull Requests.
Rückmeldungen, Wünsche und Fehlermeldungen sind trotzdem
willkommen, und sie gehören hierher: als [Issue](https://github.com/HenryJobst/mergewarden-releases/issues).

## Was Sie schicken können

- **Einen Fehler:** Etwas verhält sich anders als in [der Dokumentation](docs/guide.de.md)
  beschrieben, oder eine Prüfung liefert ein Ergebnis, das Sie nicht erklären können.
- **Einen Wunsch:** Etwas, das das Programm noch nicht kann oder auf eine Weise tut, die
  Ihnen im Weg steht.
- **Eine Frage** dazu, wie etwas funktioniert, wenn die Dokumentation sie nicht klärt.
- **Einen Fehler in der Dokumentation oder auf [mergewarden.de](https://mergewarden.de):**
  eine falsche Aussage, einen toten Link, einen fehlenden Schritt.

## Bevor Sie ein Issue öffnen

1. Suchen Sie in den [offenen und geschlossenen Issues](https://github.com/HenryJobst/mergewarden-releases/issues?q=is%3Aissue).
   Ergänzen Sie ein vorhandenes Issue, statt ein zweites zu öffnen.
2. Prüfen Sie, ob Sie das neueste [Release](https://github.com/HenryJobst/mergewarden-releases/releases) einsetzen;
   `mergewarden --version` zeigt die Version.
3. Lesen Sie bei einem Fehler einmal [AGENTS.md](AGENTS.de.md) und das
   [Handbuch](docs/guide.de.md); die häufigsten Stolpersteine stehen dort.

## Was ein gutes Issue enthält

- die Version von `mergewarden` und Ihre Plattform,
- was Sie getan haben, was Sie erwartet haben und was stattdessen geschah; der Befehl und
  seine Ausgabe helfen am meisten,
- bei einem Fehler in einem Lauf: die Ausgabe von `mergewarden doctor` und die
  betroffenen Zeilen aus `.mergewarden/runs/<Lauf>/log.jsonl`,
- bei einem Wunsch: das Problem, das Sie lösen wollen, vor der Lösung, die Sie im Kopf
  haben.

Entfernen Sie Tokens, Passwörter, interne Adressen und alles andere, was nicht öffentlich
werden darf, bevor Sie Ausgaben einfügen. Die Issues dieses Repositorys sind für alle
sichtbar.

## Sicherheitsprobleme

Melden Sie eine Sicherheitslücke nicht in einem öffentlichen Issue. Schreiben Sie dem
Maintainer stattdessen privat, über den Kontakt auf [mergewarden.de](https://mergewarden.de).
Nennen Sie die Version, den Befehl oder Codepfad und die Auswirkung.

## Pull Requests

Dieses Repository nimmt keine Pull Requests an. Alles läuft über Issues, auch Korrekturen an Website und Dokumentation; ein Pull Request wird mit einem Verweis auf diese Datei geschlossen.

## Sprache

Issues auf Deutsch oder Englisch sind beide in Ordnung.

## Lizenz

Mit einem Beitrag stimmen Sie zu, dass er unter den Bedingungen der
[Lizenz dieses Repositorys](LICENSE) verwendet werden darf.
