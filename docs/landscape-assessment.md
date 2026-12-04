# Einordnung zum Stand der KI-gestützten Entwicklung

> **Deutsch** · [English](landscape-assessment.en.md)

> Stand: Version 0.1.0, 2026-12-04

> **Entwurf.** Diese Seite ist für die Veröffentlichung neben den Programmen
> gedacht. Sie begründet, warum MergeWarden dem heutigen Wissen über
> KI-gestützte Softwareentwicklung folgt, und nennt die Stellen, an denen es das
> noch nicht tut. Sie ist ein Auszug aus einer laufend gepflegten, internen
> Einordnung. Die Bewertung ist eine Selbsteinschätzung des Projekts, keine
> unabhängige Prüfung.

## Kernaussage

Die Quellen, die wir seit November 2026 täglich auswerten, laufen auf dieselbe
Linie zu:

- Kontrolle gehört in deterministische Strukturen außerhalb des Agenten
  (Berechtigungen, Gates, CI), nicht in Prompts.
- Nicht mehr die Codeerzeugung ist der Engpass, sondern die Verifikation.
- Freigaben müssen an objektive Signale gekoppelt sein. Sonst optimiert ein Agent
  die Kennzahl wörtlich und weicht zum Beispiel Tests auf.

Genau dort setzt MergeWarden an: Ein Agent plant, implementiert und liefert. Eine
Zustandsmaschine erzwingt den Ablauf, und die Freigaben, die sich nicht delegieren
lassen, bleiben bei Menschen. Die Prüfungen laufen ohne Modell.

## Was die Quellen sagen und was MergeWarden dazu tut

„Abgedeckt“ heißt: Das Verhalten ist umgesetzt und im Handbuch beschrieben.
„Teilweise“ heißt: Der Kern ist umgesetzt, ein Teil fehlt.

| Nr. | Erkenntnis | Quellen (Belastbarkeit) | Antwort von MergeWarden | Stand |
| --- | --- | --- | --- | --- |
| T1 | Kontrolle gehört außerhalb des Agenten, nicht in den Prompt | AWS, Duncan, Kumawat (Ende November bis Anfang Dezember 2026, mittel) | Zustandsmaschine mit Rollen; Pflichtschritte erzwingt der Lauf, eine Ergänzung im Prompt kann sie nicht umgehen | abgedeckt |
| T4 | Interne Freigaben an CI-Ergebnisse koppeln | Duncan (Dezember 2026, mittel) | Eine rote Pipeline verweigert den Abschluss, auch bei gültiger Freigabe; ein unlesbarer Stand blockiert | abgedeckt |
| T5 | Proxy-Metriken werden wörtlich optimiert, Tests werden aufgeweicht | Duncan, Karpathy, Kumawat (mittel); Anthropic zur Rust-Migration (Selbstbericht, hoch für die Methode): 98 % grüne Tests bei etwa 25 % Parität mit der Produktion | Regeln gegen gelöschte, deaktivierte oder abgeschwächte Tests; „rot vor grün“; Schutz der Tests der Tester-Rolle; Mutationsbeleg | teilweise: der Testbefehl, den der Aufrufer mitgibt, wird nicht gegen den konfigurierten geprüft |
| T7 | Das Volumen ungelesenen Agentencodes ersetzt die menschliche Freigabe nicht | METR (mittel): rund die Hälfte der benchmark-grünen PRs hätten Maintainer nicht gemergt | Plan, Code und Ausnahmen gibt nur ein Mensch frei; die Prüfunterlage und die Pflicht nach Pfadregeln machen das Lesen gezielt | abgedeckt |
| T18 | Die Selbstauskunft des Agenten ist unzuverlässig | FrontierHarness (Hersteller-Benchmark, mittel bis hoch): 68 bis 82 % der Fehlschläge endeten mit einer „erledigt“-Meldung | Das Ergebnis kommt aus dem Lauf (Tests, Diff, Pipeline), nicht aus der Meldung des Agenten | teilweise: derselbe Punkt wie beim Testbefehl |
| T20 | Ein Modell als Prüfer urteilt zu mild; blockieren soll nur ein belegter Befund | METR (hoch bis mittel); Netflix (mittel) | Jeder Befund trägt seinen Ursprung; blockierend ist nur ein bestätigter Pflichtbefund mit Fundstelle im Diff | abgedeckt |
| T6 | Agenten-Patches sind größer als nötig | Microsoft Research (hoch für den Benchmark, mittel für die Übertragbarkeit) | Der Umfang steht im Ticket und wird am Diff geprüft | abgedeckt für Dateien und Verzweigungen |
| T26 | Anforderungen gehen verloren, wenn sie nur im Prompt stehen | „Formalize or Lose It“ (Hackathon, nicht begutachtet, mittel) | Kriterien sind ein Artefakt; die Abnahme verlangt je Kriterium ein Urteil mit Beleg, gebunden an den Diff | abgedeckt |
| T8 | Geheimnisse gehören nicht in Prompts und Protokolle | NordLayer, SemiAnalysis (mittel) | Geheimnis-Scan vor dem Posten; Tokens nur über den Broker, nie in Befehlszeile oder Umgebung | abgedeckt |
| T14 | Kosten und Verbrauch sind steuerbar und müssen gemessen werden | AWS, Dohmke (gering bis mittel) | Pflichtbudget je Agentenlauf, Kosten und Verbrauch je Phase | abgedeckt |
| T2 | Konfiguration aus dem Repository ist Eingabe, die ein Angreifer kontrolliert | Adversa (mittel); Codex 0.169 (mittel) | Konfiguration, Regeln, Prompts und Freigaberegeln kommen aus dem Basis-Branch, nie aus dem Arbeitsbaum | abgedeckt: `init` schreibt die Vorlage der Freigaberegeln mit einer Pfadregel für die Dateien des Agenten-Werkzeugs und den Schutz für Claude Code und OpenCode |

## Wo MergeWarden die Erkenntnisse noch nicht erfüllt

Die Seite [„Funktionsweise und Vertrauensmodell“](how-it-works.md) nennt dieselben Punkte als Grenzen
und als geplante Funktionen. In der Reihenfolge ihres Gewichts für den
produktiven Einsatz:

1. **Isolation (T3).** Die Quellen nennen die Grenze außerhalb des Agenten als
   Voraussetzung für Vertrauen. Heute läuft der Agent ohne Sandbox. Als Lösung
   ist OpenSandbox geplant.
2. **Testbefehl (T5).** Der konfigurierte Testbefehl soll Vorrang vor dem des
   Aufrufers haben.
3. **Protokoll im Repository (T27).** Das Protokoll liegt lokal und ist für jeden
   fälschbar, der das Laufverzeichnis beschreiben kann. Geplant ist, dass
   MergeWarden es selbst in das Repository schreibt; das macht den Lauf auch auf
   einem anderen Gerät fortsetzbar und liefert eine Spur, gegen die sich das
   lokale Protokoll prüfen lässt.
4. **Beobachtungsmodus (T22).** Neue Regeln sollen zuerst beobachten, bevor sie
   blockieren.
5. **Weitere kritische Pfade (T25) und gruppierte Befunde (T10).** Dazu zählen Symlinks,
   Submodul-Zeiger und `CODEOWNERS` sowie eine Gruppierung von Befunden nach
   Ursache.
6. **Lieferkette des Agenten-Werkzeugs (T9).** Skills, Plugins und MCP-Server des
   Agenten prüft MergeWarden nicht.

Einige Themen lässt MergeWarden bewusst aus: Angriffstests durch Agenten (T15),
Agenten-Transkripte als Prüfobjekt (T16) und die Prüfung nach dem Deployment (T23). Der
Anspruch ist, den Ablauf bis zum Merge zu prüfen, ohne selbst ein Modell zu
rufen.

Die Tabelle fasst die Lücken und Auslassungen mit ihrem Stand zusammen:

| Nr. | Erkenntnis | Was fehlt oder fehlt bewusst | Stand |
| --- | --- | --- | --- |
| T3 | Isolation außerhalb des Agenten | Der Agent läuft ohne Sandbox; OpenSandbox ist geplant | offen |
| T9 | Lieferkette des Agenten-Werkzeugs | Das eigene Repository ist geschützt; Skills, Plugins und MCP-Server des Agenten prüft MergeWarden nicht | teilweise |
| T10 | Gleiche Fehler mehrerer Beobachter zusammenfassen | Befunde haben ein Schema und Review-Runden; eine Gruppierung nach Ursache gibt es nicht | offen |
| T22 | Neue Regeln zuerst beobachten | Ein Beobachtungsmodus ist nicht umgesetzt | offen |
| T25 | Dateien, die nie automatisch freigegeben werden | `.gitattributes` und `.gitmodules` sind erfasst; Symlinks, Submodul-Zeiger und `CODEOWNERS` fehlen | teilweise |
| T27 | Protokoll außerhalb der Reichweite des Agenten | Das Protokoll liegt lokal und ist nicht im Repository | offen |
| T15 | Angriffstests durch Agenten in jeder Phase | Kein Teil des Wächters | bewusst nicht |
| T16 | Agenten-Transkripte als Prüfobjekt | Der Anspruch ist, den Ablauf zu prüfen, ohne ein Modell zu rufen | bewusst nicht |
| T23 | Prüfung nach dem Deployment | MergeWarden endet am Merge | bewusst nicht |

## Wie belastbar die Einordnung ist

Die Einordnung stützt sich auf Tageszusammenfassungen von Fachmeldungen. Ein Teil
der Quellen sind Herstellerangaben, Einzelmeinungen oder nicht begutachtete
Berichte; die Spalte „Belastbarkeit“ gibt das an. Zahlen aus Herstellerangaben
sind als solche zu lesen. Die Einordnung wird bei jeder neuen Zusammenfassung
fortgeschrieben; diese Seite gibt den Stand zum Zeitpunkt des Releases wieder und
ist vor jedem Release gegen die interne Fassung und das Handbuch zu prüfen.
