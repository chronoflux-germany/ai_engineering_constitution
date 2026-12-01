![AI Engineering Constitution v5 — from one disciplined agent to a team of agents: governance, determinism, verification, operator control](assets/banner.png)

# AI Engineering Constitution — Deutsche Kurzfassung

> Kanonisch ist die englische [README.md](README.md) samt der Dokumente in `framework/` — Agenten arbeiten mit den englischen Quellen. Diese Seite ist die Kurzübersicht für menschliche Leser.

> **Anweisungen ersetzen keine Werkzeuge.** Ein Agent kann eine Regel lesen und sie trotzdem brechen; ein Gate lässt sich sein Urteil nicht ausreden. Jede Regel hier soll dort landen, wo jeder Lauf vorbeikommt — in einer Vorlage, einem Prüfer, einem CI-Gate. Und jedes Gate braucht den Beweis, dass es greift: einen bekannten Fehler, den es fängt. → [Was das bei uns erzwingt](OPERATING.md#what-enforces-it-here)

**v5 — vom einen disziplinierten Agenten zum Team von Agenten, das denselben Standard hält.**

Version 4.1 beantwortete eine Frage: Wie bringt ein einzelner KI-Agent eine Änderung vom Auftrag bis zu einem beweisbar ausgelieferten Ende? Seitdem arbeiten bei uns viele Agenten nebeneinander — sie planen, bauen, prüfen und mergen, jeden Tag, seit Monaten. Der Ausführungskern ist unverändert. Was wir gelernt haben, liegt darum herum:

- **[OPERATING.md](OPERATING.md)** — das Betriebsmodell: Rollen, Übergabe per Label statt Zuruf, Freigabe an genau einen Commit gebunden, Beobachter statt Nachfragen, Kanäle zwischen Agenten.
- **[CASEBOOK.md](CASEBOOK.md)** — die Fallsammlung: echte Fehlschläge, anonymisiert, und die Regel, die aus jedem entstanden ist.
- **[ESSENCE.md](ESSENCE.md)** — die Essenz, jetzt in 37 Sätzen: 25 für den einzelnen Run, 12 aus dem Betrieb.

Regeln ohne ihre Fehlschläge lesen sich wie Meinungen. Die Fallsammlung ist der Grund, warum diese keine sind.

## Der Ausführungskern

Dieses Repository liefert **DEF v5** — das Deterministic Execution Framework. Sein Ausführungskern ist seit v4.1 unverändert: operative Disziplin für KI-gestützte Engineering-Arbeit, als vollständiger, durch Gates abgesicherter Lebenszyklus. Es schließt die Lücke, die die meisten Agenten-Frameworks an beiden Enden offen lassen: einen prüfbaren Intake **vor** der Planung und einen verpflichtenden Abschluss (die Delivery-Phase) **nach** der Ausführung — jeder Run endet als archiviertes, berichtetes Ergebnis mit Learnings für den nächsten Run. Kein Run endet in einer offenen Schleife.

```
QUELLE                    PLAN                      AUSFÜHRUNG                DELIVERY
Spec / Issue /       →    PLAN.md              →    Gated Execution      →    Delivery-State  →  done
Freitext-Intake           + Run Meta (1/3)          feasibility_check             │
+ max. 5 Klärfragen       + Coverage (AC→Gate)      … integration_gate            ├─ REPORT.md (Ergebnis, Evidenz, Gaps)
+ Constitution/Learnings  + Delivery (Modus+Auth)        ↑    ↓                   ├─ Learnings → def/constitution.md
                                                    begrenztes Re-Planen          ├─ Git: PR/Merge/Tag oder DELIVERY_GAP
                                                    (max. 3 Pläne, PLAN.v<k>)     └─ Archiv → run_dir; Root beweisbar leer
                                                         ↓ bei 3/3
                                                    DESCOPE|PARTIAL|ABANDON ──────┘  (alle drei durch dasselbe Gate)
```

## Die Bausteine

- **Checkpoint** (CP1…CPn): die Ausführungseinheit des Frameworks — eine *Haltelinie*: An ihrem Gate muss die Ausführung anhalten und darf erst bei bestandenem, binärem Werkzeug-Beweis weiterfahren.
- **Gate**: ein ausführbares, read-only/idempotentes Kommando mit binärem PASS-Kriterium — nie „sieht gut aus".
- **current_task.md**: die einzige kanonische Zustandsdatei; sie benennt jederzeit den exakten Fortsetzungspunkt (Resume-fähig nach jedem Abbruch).
- **Delivery**: der Pflicht-Endzustand jedes Runs — Bericht, autorisierte Git-Auslieferung, Archivierung, Learnings. `done` ist ausschließlich durch dieses Gate erreichbar.

## Kernprinzipien (unverhandelbar)

1. **Objektive Gates** — jeder Schritt wird von einem Werkzeug binär validiert.
2. **Wahrheitshierarchie** — Live-Abfrage > Konfiguration > Dokumentation; eine Annahme ist nie alleinige Basis. Funktionale Gesundheit schlägt Prozess-Liveness: `active` ist nicht gesund, wenn Logs oder Requests widersprechen.
3. **Begrenzte Wiederholung** — max. 3 Retries pro Gate, max. 3 Planversionen pro Run; danach erzwungene, protokollierte Nutzerentscheidung (Descope | Teilabnahme | Abbruch).
4. **Eine Zustandsdatei** — `current_task.md` im Repo-Root.
5. **Kulmination** — Erfolg, Teilerfolg und Abbruch laufen alle durch dasselbe Delivery-Gate.
6. **Persistenz-Ehrlichkeit** — keine unautorisierten Commits; Lücken werden als `PERSISTENCE_GAP`/`DELIVERY_GAP` protokolliert und bleiben stehende Verpflichtungen.
7. **Sicherheit schlägt Autonomie** — destruktive Aktionen, Credentials und freigabepflichtige Aktionen stoppen die Ausführung immer, auch in der Nachtschicht.

## Installation (Kurzform)

- **Cursor**: `.cursor/rules/`, `framework/` und `AGENTS.md` ins Projekt-Root kopieren. Die Rules greifen automatisch bei passenden Anfragen („erstelle Plan", „führe Plan aus", „Nachtschicht" — oder englisch).
- **Claude Code**: `.claude/skills/`, `framework/`, `AGENTS.md` und `CLAUDE.md` ins Projekt-Root kopieren. Aufruf per `/deterministic-planning` und `/deterministic-execution` (ab der nächsten Session) oder per Trigger-Phrase.
- **Mit [spec-kit](https://github.com/github/spec-kit)**: `specs/NNN-slug/spec.md` ist die ranghöchste Intake-Quelle; der Run archiviert ins selbe Feature-Verzeichnis. Ausschlussregel: ein Feature-Verzeichnis mit `PLAN.md` gehört DEF, eines mit `tasks.md` gehört spec-kit — nie beides.

Beide Adapter sind inhaltsidentisch — mechanisch bewiesen durch `python3 scripts/check-parity.py`.

## Die Essenz in 37 Sätzen

### Teil I — Der einzelne Run

1. Ein KI-Agent darf behaupten, was er will — zählen darf nur, was ein Werkzeug beweist.
2. Deshalb ist jeder Schritt ein Checkpoint: eine Haltelinie, an der die Ausführung zwingend anhält und erst weiterfährt, wenn ein binäres Gate PASS sagt.
3. „Sieht gut aus" ist kein Ergebnis.
4. Wahrheit hat eine Rangordnung: Live-Abfrage vor Konfiguration vor Dokumentation — und eine Annahme ist niemals alleinige Grundlage.
5. Ein Prozess, der läuft, ist nicht gesund; gesund ist, was Logs, Health-Checks und echte Requests bestätigen.
6. Vor dem ersten Edit steht der Machbarkeitsbeweis: Ziel erreichbar, Abhängigkeiten vorhanden, Quellen erreichbar, Ziel widerspruchsfrei — sonst wird gefragt statt gebastelt.
7. Geplant wird gegen eine fixierte Quelle — Spec vor Issue vor Freitext; Unklarheit wird mit höchstens fünf protokollierten Fragen getilgt, nicht mit stillen Annahmen.
8. Der Plan ist ein Vertrag: Jeder Checkpoint deklariert Eintrittsbedingungen, Scope, Wahrheitsquelle, Aktionen, Gate, Retry-Budget, Persistenz und Abbruchbedingung.
9. Jedes Akzeptanzkriterium ist einem Gate zugeordnet — ein Kriterium ohne Beweisort macht den Plan ungültig.
10. Auch das Ende wird vor dem Anfang festgelegt: Liefermodus und Autorisierung stehen im Plan, damit nachts um drei niemand fragen muss.
11. Ausgeführt wird ein Checkpoint nach dem anderen, ein atomarer Edit nach dem anderen, validiert nach jedem Schritt.
12. Scheitert ein Gate: analysieren, gezielt fixen, erneut prüfen — höchstens dreimal, dann wird der Mensch gefragt.
13. Ein bestandener Checkpoint macht den nächsten nicht bereit; Bereitschaft wird aus Live-Quellen neu bewiesen.
14. Ein entdeckter Blocker wird niemals als Randnotiz mitgeschleppt.
15. Der gesamte Laufzeitzustand lebt in einer einzigen Datei, die jederzeit den exakten Fortsetzungspunkt benennt — jeder Absturz ist deshalb nur eine Pause.
16. Auch das Planen selbst ist begrenzt: drei Planversionen, physisch belegt durch archivierte Vorgänger — dann erzwingt das Framework eine protokollierte Nutzerentscheidung: Descope, Teilabnahme oder Abbruch.
17. Zähler kann man fälschen, Dateien schwerer — Belege auf der Platte schlagen Behauptungen im Zustand.
18. Am Ende steht der Vollbeweis: Das System startet, ein echter Pfad läuft, das beobachtete Verhalten entspricht dem Ziel — „Build grün" beweist nichts.
19. Und selbst das genügt nicht: `done` ist ausschließlich durch das Delivery-Gate erreichbar.
20. Delivery heißt: Bericht mit Evidenz je Checkpoint und Kriterium, autorisierte Git-Auslieferung oder ehrlich protokollierte Lücke, Archivierung des gesamten Runs, Learnings für den nächsten.
21. Erfolg, Teilerfolg und Abbruch verlassen den Run durch dasselbe Gate — es gibt keine offene Schleife, in der ein Run wohnen könnte.
22. Ehrlichkeit ist Pflicht: Unautorisierte Commits existieren nicht; unpersistierte Arbeit heißt `PERSISTENCE_GAP`, unausgelieferte `DELIVERY_GAP` — und Lücken sind stehende Verpflichtungen, keine Logzeilen.
23. Unterbrechungen sind begrenzt, denn Fragen aus Bequemlichkeit sind auch eine Form von Drückebergerei — aber Sicherheit übersteuert Autonomie immer: destruktive Aktionen, Credentials und freigabepflichtige Schritte stoppen jede Nachtschicht.
24. Die Learnings jedes Runs werden Constraints des nächsten Plans: Die Verfassung lernt.
25. Kurz: anhalten können, beweisen müssen, ehrlich Buch führen, jeden Run abschließen — `done` ist ein Beleg, kein Gefühl.

### Teil II — Gelernt im Betrieb

26. Ein Agent beweist seine Schritte; ein Team von Agenten muss auch seine Übergaben beweisen — per Label, nicht per Zuruf.
27. Eine Freigabe gehört zu genau einem Commit: Wandert der Kopf, fällt die Freigabe.
28. Wer prüft, liest den Diff, nicht die Beschreibung — und prüft, dass die Tests gelaufen sind, nicht dass sie grün gemeldet wurden.
29. Ein Test zählt nur, wenn er gelaufen ist, nichts übersprungen hat und rot wird, sobald man einen Fehler in den Quelltext einbaut.
30. Eine leere Antwort beweist nichts, solange dieselbe Abfrage nicht einen bekannten Treffer findet; eine Liste ohne genanntes Limit ist eine Stichprobe, keine Zählung.
31. Gemergt ist nicht ausgerollt, und ausgerollt ist nicht wirksam — ob etwas „live" ist, beantwortet nur das laufende System.
32. Ein Gate, das eine Ausnahme braucht, misst das Falsche: Eine Kennzahl mit Ventil ist disqualifiziert, nicht entschuldigt.
33. Eine Regel, die gewirkt hat, gehört an die Stelle, die jeder Lauf passiert — Vorlage, Prüfer, Gate —, niemals in jemandes Gedächtnis.
34. „Ich kann das nicht" ist eine Behauptung wie jede andere: einmal messen und das Scheitern zitieren.
35. Beobachter schweigen, solange nichts passiert, und filtern nie das Ereignis, auf das sie warten — und ein toter Beobachter meldet seinen Tod nie.
36. Freigabepflichtige Aktionen werden nie zwischen Agenten weitergereicht; sie werden zu einem einzigen Gate für den Menschen gebündelt.
37. Kurz: viele Hände, ein Standard — die offenen PRs sind die Warteschlange, die Wahrheit liegt auf der Platte, und der Mensch entscheidet nur, was nur ein Mensch entscheiden kann.

Details, Vertrag und Verfassung: [README.md](README.md) · [ESSENCE.md](ESSENCE.md) · [OPERATING.md](OPERATING.md) · [CASEBOOK.md](CASEBOOK.md) · [framework/plan-contract.md](framework/plan-contract.md) · [framework/def-v4.md](framework/def-v4.md)

---

Entwickelt und im Produktionseinsatz erprobt bei [maerkische.works](https://maerkische.works). Maintainer: Tommy Sauermann — AI Systems & Infrastructure.
