# Einordnung zum Stand der KI-gestützten Entwicklung

> **Deutsch** · [English](landscape-assessment.md)

> Stand: Version 0.3.1, 2026-12-28

> Diese Einordnung ist eine Selbsteinschätzung des Projekts, keine unabhängige
> Prüfung.

## Kernaussage

Die Quellen, die wir seit November 2026 täglich auswerten, stimmen in drei Punkten überein:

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
| T1 | Kontrolle gehört außerhalb des Agenten, nicht in den Prompt | AWS, Duncan, Kumawat (Ende November bis Anfang Dezember 2026, mittel) | Zustandsmaschine mit Rollen; Pflichtschritte erzwingt der Durchlauf, eine Ergänzung im Prompt kann sie nicht umgehen | abgedeckt |
| T2 | Konfiguration aus dem Repository ist Eingabe, die ein Angreifer kontrolliert | Adversa (mittel); Codex 0.169 (mittel) | Konfiguration, Regeln, Prompts und Freigaberegeln kommen aus dem Basis-Branch, nie aus dem Arbeitsbaum | teilweise: `init` schreibt die Vorlage der Freigaberegeln mit einer Pfadregel für die Dateien des Agenten-Werkzeugs und den Schutz für Claude Code und OpenCode |
| T4 | Interne Freigaben an CI-Ergebnisse koppeln | Duncan (Dezember 2026, mittel) | Eine rote Pipeline verweigert den Abschluss, auch bei gültiger Freigabe; ein unlesbarer Stand blockiert | abgedeckt |
| T5 | Proxy-Metriken werden wörtlich optimiert, Tests werden aufgeweicht | Duncan, Karpathy, Kumawat (mittel); Anthropic zur Rust-Migration (Selbstbericht, hoch für die Methode): 98 % grüne Tests bei etwa 25 % Parität mit der Produktion | Regeln gegen gelöschte, deaktivierte oder abgeschwächte Tests; „rot vor grün“; Schutz der Tests der Tester-Rolle; Mutationstests | teilweise: der Testbefehl, den der Aufrufer mitgibt, wird nicht gegen den konfigurierten geprüft; „rot vor grün“ zählt einen Stand mit Fehlschlag und Erfolg nicht mehr; offen bleibt eine beliebige Änderung zwischen wackeligem Rot und Grün |
| T6 | Agenten-Patches sind größer als nötig | Microsoft Research (hoch für den Benchmark, mittel für die Übertragbarkeit) | Der Umfang steht im Ticket und wird am Diff geprüft | teilweise: Verzweigungen abgedeckt, Dateien nur mit Umfang im Ticket |
| T7 | Das Volumen ungelesenen Agentencodes ersetzt die menschliche Freigabe nicht | METR (mittel): rund die Hälfte der benchmark-grünen PRs hätten Maintainer nicht gemergt | Plan, Code und Ausnahmen gibt nur ein Mensch frei; die Prüfunterlage und die Pflicht nach Pfadregeln machen das Lesen gezielt | abgedeckt |
| T8 | Geheimnisse gehören nicht in Prompts und Protokolle | NordLayer, SemiAnalysis (mittel) | Geheimnisprüfung vor dem Posten; Tokens nur über den Broker, nie in Befehlszeile oder Umgebung | abgedeckt |
| T10 | Gleiche Fehler mehrerer Beobachter zusammenfassen | OpenAI (mittel, selbstberichtet): 37 % der Befunde waren Duplikate; Duncan (mittel) | Vor der Nacharbeit werden blockierende Befunde nach Regel und Datei zusammengefasst, ohne Modell | abgedeckt |
| T14 | Kosten und Verbrauch sind steuerbar und müssen gemessen werden | AWS, Dohmke (gering bis mittel) | Pflichtbudget je Agentenlauf, Kosten und Verbrauch je Phase | abgedeckt |
| T18 | Die Selbstauskunft des Agenten ist unzuverlässig | FrontierHarness (Hersteller-Benchmark, mittel bis hoch): 68 bis 82 % der Fehlschläge endeten mit einer „erledigt“-Meldung | Das Ergebnis kommt aus dem Durchlauf (Tests, Diff, Pipeline), nicht aus der Meldung des Agenten | teilweise: derselbe Punkt wie beim Testbefehl |
| T20 | Ein Modell als Prüfer urteilt zu mild; blockieren soll nur ein belegter Befund | METR (hoch bis mittel); Netflix (mittel) | Jeder Befund trägt seinen Ursprung; blockierend ist nur ein bestätigter Pflichtbefund mit Fundstelle im Diff | abgedeckt |
| T22 | Neue Regeln zuerst beobachten, dann durchsetzen | Claude Ship (Herstellerangabe); OpenAI (mittel); Uber (mittel bis hoch) | Eine einzelne Regel oder Freigabepflicht kann zunächst nur beobachten: Ihre Befunde stehen im Protokoll, blockieren aber nicht und verlangen keine Freigabe | abgedeckt |
| T26 | Anforderungen gehen verloren, wenn sie nur im Prompt stehen | „Formalize or Lose It“ (Hackathon, nicht begutachtet, mittel) | Kriterien sind ein Artefakt; die Abnahme verlangt je Kriterium ein Urteil mit Beleg, gebunden an den Diff | abgedeckt |

## Wo MergeWarden die Erkenntnisse noch nicht erfüllt

Die Seite [„Funktionsweise und Vertrauensmodell“](how-it-works.de.md) nennt dieselben Punkte als Grenzen
und als geplante Funktionen. Hier nach Nummern geordnet; wie schwer
eine Lücke für den produktiven Einsatz wiegt, steht als Rang in der Tabelle
darunter.

- **Isolation (T3).** Die Quellen nennen die Grenze außerhalb des Agenten als
  Voraussetzung für Vertrauen. Claude Code läuft als Vorgabe in einer lokalen
  virtuellen Maschine ([Sandbox](sandbox.de.md)). Eine unabhängige Prüfung steht aus,
  ebenso weitere Agenten-Werkzeuge, Windows und der Kubernetes-Cluster über OpenSandbox.
- **Testbefehl (T5).** Der konfigurierte Testbefehl soll Vorrang vor dem des
  Aufrufers haben. Außerdem soll ein Fehlschlag nur dann als „rot“ zählen, wenn
  der spätere Erfolg auf geändertem Code läuft.
- **Lieferkette des Agenten-Werkzeugs (T9).** Skills, Plugins und MCP-Server des
  Agenten prüft MergeWarden nicht.
- **Weitere kritische Pfade (T25).** Dazu zählen Symlinks, Submodul-Zeiger und
  `CODEOWNERS`.

Einige Themen lässt MergeWarden bewusst aus: Angriffstests durch Agenten (T15),
Agenten-Transkripte als Prüfobjekt (T16) und die Prüfung nach dem Deployment (T23). Der
Anspruch ist, den Ablauf bis zum Merge zu prüfen, ohne selbst ein Modell zu
rufen.

Die Tabelle fasst die Lücken und Auslassungen mit ihrem Stand zusammen:

Legende zur Spalte „Rang“ (Gewicht der Lücke für den produktiven Einsatz):

- **1**: wiegt am schwersten,
- **2 bis 5**: je höher die Zahl, desto geringer das Gewicht,
- **gleiche Zahl**: gleiches Gewicht,
- **–**: bewusst ausgelassen, daher ohne Rang.

| Nr. | Erkenntnis | Was fehlt oder fehlt bewusst | Rang | Stand |
| --- | --- | --- | --- | --- |
| T3 | Isolation außerhalb des Agenten | Claude Code läuft auf Wunsch oder auf Verlangen des Projekts in einer lokalen virtuellen Maschine; es fehlen eine unabhängige Prüfung, weitere Agenten-Werkzeuge, Windows und der Cluster | 1 | teilweise |
| T5 | Proxy-Metriken werden wörtlich optimiert | Der Testbefehl, den der Aufrufer mitgibt, wird nicht gegen den konfigurierten geprüft; „rot vor grün“ zählt einen Stand mit Fehlschlag und Erfolg nicht mehr; offen bleibt eine beliebige Änderung zwischen wackeligem Rot und Grün | 2 | teilweise |
| T9 | Lieferkette des Agenten-Werkzeugs | Das eigene Repository ist geschützt; Skills, Plugins und MCP-Server des Agenten prüft MergeWarden nicht | 5 | teilweise |
| T15 | Angriffstests durch Agenten in jeder Phase | Kein Teil von MergeWarden | – | bewusst nicht |
| T16 | Agenten-Transkripte als Prüfobjekt | Der Anspruch ist, den Ablauf zu prüfen, ohne ein Modell zu rufen | – | bewusst nicht |
| T23 | Prüfung nach dem Deployment | MergeWarden endet am Merge | – | bewusst nicht |
| T25 | Dateien, die nie automatisch freigegeben werden | `.gitattributes` und `.gitmodules` sind erfasst; Symlinks, Submodul-Zeiger und `CODEOWNERS` fehlen | 4 | teilweise |
| T27 | Protokoll außerhalb der Reichweite des Agenten | Das Protokoll wird im Branch des Durchlaufs committet, gepusht und mit dem Host verglichen; im Arbeitsbaum bleibt es beschreibbar | 3 | teilweise |

## Wie belastbar die Einordnung ist

Die Einordnung stützt sich auf Tageszusammenfassungen von Fachmeldungen. Ein Teil
der Quellen sind Herstellerangaben, Einzelmeinungen oder nicht begutachtete
Berichte; die Spalte „Belastbarkeit“ gibt das an. Zahlen aus Herstellerangaben
sind als solche zu lesen. Die Einordnung wird bei jeder neuen Zusammenfassung
fortgeschrieben; diese Seite gibt den Stand zum Zeitpunkt des Releases wieder und
ist vor jedem Release gegen die interne Fassung und das Handbuch zu prüfen.
