# Glossary

> [Deutsch](glossary.de.md) · **English**

> Status: version 0.1.1, 2026-12-04

Code uses English identifiers so that interfaces and implementation share the
same names. The table lists the English terms; in parentheses stand the German
terms used in the German documentation. Where a term means something else in the
domain literature, the explanation names the distinction.

| Term | Meaning |
| --- | --- |
| **Run** (Durchlauf) | A single pass for exactly one ticket through all phases. Aggregate root of the domain. |
| **Ticket** | Unit of work a run refers to; named by a ticket reference (`TicketRef`). |
| **Ticket reference** (Ticket-Referenz) | Origin, project and key of a ticket, canonically `local:7` or `gitlab:host/project#42`; a bare input counts as a local ticket. |
| **Ticket origin** (Ticket-Herkunft) | Where a ticket comes from: `Local`, `GitLab`, `GitHub` or `Jira`. |
| **Ticket snapshot** (Ticket-Momentaufnahme) | What the host answered about the ticket at the start: title, description, author, URL, closed state, raw answer, reference and instant; lives as `ticket.json` in the run directory and is not read for another reference. |
| **Phase** | State of a run: `Planning`, `Implementation`, `MergeRequest`, `Done`, `Escalated`, `Aborted`. |
| **Planning** (Planung) | Phase where the agent drafts a plan and waits for human approval. |
| **Implementation** (Umsetzung) | Phase of actual work after plan approval. |
| **MergeRequest** (Merge-Request) | Phase where the merge checks run (pipeline, review, approvals) and merge readiness is decided. |
| **Done** (Abgeschlossen) | Successfully completed run. |
| **Escalated** (Eskaliert) | Run that waits for a human: because the same findings stood twice, the rework budget is reached or a question is open (cause `question`). It carries the cause, the causes and the phase it came from; a human reopens it or finishes it with the acceptance – it cannot be aborted. |
| **Standstill** (Stillstand) | The same blocking findings as at the last rework; the run escalates at once, with the cause `stillstand`. |
| **Aborted** (Abgebrochen) | Run that was deliberately aborted. |
| **Rework** (Nacharbeit) | Work sent back from `Implementation` or `MergeRequest` to `Planning`, always with a reason. |
| **Acceptance** (`Abnahme`) | One judgement per acceptance criterion with evidence, bound to the diff fingerprint; `finish` demands it as soon as criteria exist. |
| **Rework budget** (Nacharbeitsbudget) | Allowed number of reworks (`RunLimits::max_reworks`, default 3); a rework escalates when the counter has reached it, without counting itself. |
| **Reason** (Begründung) | Non-empty, length-limited justification for a rework or abort. |
| **Resumption** (`resume`, Wiederaufnahme) | An interrupted run goes on with the same state: the branch is restored, the phase, the approval waited for (plan, hold, code) and the next step are reported and the ticket is synced; the state does not lie in the branch (ADR 0097). |
| **Actor** (Akteur) | Field name in the protocol for the role that acted. Today the word names only that one place; at the CLI and at the MCP the switch is `--role`. Not the UML actor, which describes a role towards the system. |
| **Broker** (`Broker`) | The one process per run that holds the access token and answers the requests of the agent; it checks each against the run before a port is called. |
| **Broker operation** (`BrokerRequest`) | One of the fifteen fixed requests to the broker, one per port method that needs a token (`worktree.push`, `host.publish`, `pipeline.retry`, …); approvals and `threads.resolve` are not among them. The 15th is `pipeline.retry` (ADR 0086). |
| **Code approval** (`approve_code`, `CodeApprovals`) | The approve of a second, authorized person at the merge request: bound to the head, after the request, not from the author. Whether it is needed is set by `code_approval` (`always`, `critical`, `off`); the second person approves at the host, never through MergeWarden (ADR 0086). |
| **Approval check** (`pipeline approval`, `ApprovalCheck`) | The job `approval` as the first stage of the pipeline: it checks the code approval, posts the request once per head and ends without success while it is missing; the expensive jobs depend on it. |
| **Approval obligation** (`obligation_of`, `ObligationVerdict`) | Whether the code approval is needed in mode `critical`: the union of all sources (critical paths, configuration change, label, path rules, judgement on verbal rules). It only grows and names the source of each reason (ADR 0089). |
| **Path rule** (`ApprovalRule::paths`) | Line of the rules file `.mergewarden/approval-rules.md` with `Pfade: <pattern>, …`: it hits mechanically as soon as a changed file matches and needs no judgement. |
| **Exemption** (`ApprovalRule::exempts`) | Line `Frei von <ID>: <pattern>, …`: lifts paths from exactly the named path rule, never from built-in paths, the label, size, budget, a binary file or a judgement. |
| **Judgement** (`ApprovalJudgement`, `approval-judgement.json`) | The answer of the reviewer per verbal rule (`applies`, `reason`), bound to the prepared sha; the project's review job writes it, never MergeWarden. If it is missing or the fingerprint does not match, the gate does not let the change through. |
| **Unreadable file** (`Diff::unreadable_files`, `MANUAL-REVIEW-01`) | A changed file without a readable text diff (a binary file); it demands the code approval, reference `SICHT-01` (ADR 0098). |
| **Conflict** (`Conflict`, `MW-APPROVAL-001` to `003`) | A contradiction between rules, between an exemption and a rule, or between judgement and mechanics; the guardian reports it deterministically as a finding that does not block. |
| **Restart** (`pipeline retrigger`, `pipeline.retry`) | Starting a job of the pipeline again: `retrigger` restarts only the job `approval`, only with a valid approve; the broker operation `pipeline.retry` lets an agent restart jobs of its own pipeline, bounded per head. Every restart is in the protocol as `pipeline.retry`. |
| **Launcher** (`mergewarden agent`) | The command that starts broker and agent in one process: it holds token and lock, runs the broker loop and starts the command of the agent as a child without a way to the host. |
| **Non-interactive run** (`RunOutcome`) | `mergewarden agent --non-interactive --time-limit <minutes>`: the command runs without a terminal and with a required limit, and the exit code names the outcome from the phase of the run: 0 merge request reached, 1 failed, 3 paused at a gate, 4 limit used up. |
| **Model category** (Modellkategorie, `ModelChoice`, `agents.categories`) | A name for a pair of model and effort (`schnell`, `standard`, `gruendlich` built in); a role names only the category, and only the harness adapter turns it into switches. |
| **Harness adapter** (`harness_claude_code`) | The module that builds the call of an agent program (`claude -p …`) and reads its result; for now Claude Code only. The phase of the run takes precedence over the result. |
| **Prompt of the role** (`PromptRole`, `default_prompt`) | The text `claude -p` starts with: per role (`analyst`, `developer`, `reviewer`, `tester`) and language, put together from built-in blocks, with the placeholders `{ticket}`, `{role}`, `{directory}` (required) and `{request}`. At most 10 KB. |
| **Prompt of the project** (`read_project_prompt`) | The file `<rules-dir>/prompts/<role>.<language>.md` that replaces the default text of a role and language entirely. It is read from the base branch, never from the working tree, and checked at the start. |
| **Lock** (`BrokerLock`) | `flock` on `broker/broker.lock`: exactly one broker per run; it falls away with the process. |
| **Role** (Rolle) | Who works on a run: `Analyst`, `Developer`, `Reviewer`, `Tester` or `Human`. The role decides the rights and is set at the CLI and at the MCP with `--role`. `run.json` holds no role yet; it comes per call from `--role`. |
| **Tester** (`Role::Tester`) | Optional agent role: writes tests for the criteria in files of their own, against the skeleton, changes neither skeleton nor production code and holds only the rights `Read`, `Tests` and `WriteTests` (`tests-done`) (ADR 0101). |
| **Tester switch** (Schalter des Testers, `tester`, `TesterSettings`) | Key in `.mergewarden/config.json`, read from the base branch: `mode` (`off` default, `on`) switches the tester on, `interface_review` (`off`, `auto` default, `always`) decides when the reviewer judges the interfaces of the skeleton. |
| **Stage** (Stufe, `RunStage`, `stage`) | Sub-state of the phase `Implementation` with the tester on: `skeleton`, `interface-review`, `tests`, `build`. Not a phase of its own; the first plan approval sets it, a later one keeps it. Without the tester, before the first approval and outside `Implementation` it reads as `build`. With the tester on, `open-mr` and `confirm-merge-ready` require `build`; `rework` and `reopen` do not change the stage, an unfinished stage stays. Not to be confused with the stage of a code approval (`Stage`). |
| **Skeleton** (Stubs, `skeleton`) | What the developer creates in the stage `skeleton`: the interfaces of the interface contract as shells without logic, which the tester writes against. It has to build: `skeleton-done` requires a passed test run; the fingerprint of the diff is the fingerprint of the skeleton. |
| **Interface contract** (Schnittstellenvertrag, `interfaces.json`, `Interfaces`) | Artifact of the run: per entry path, name, signature and the criteria it helps to prove, plus the origin `source` (`plan`, `developer`, `mixed`). Every criterion with the evidence `test` needs an entry; with `interface_review: auto`, `developer` and `mixed` require the interface review. |
| **Interface review** (Schnittstellen-Review, `interface-review`, `interface-review.json`) | Stage and command of the reviewer before the tests: per criterion with the evidence `test` a verdict `testable` or `not-testable`, on the skeleton `hollow` or `has-logic`, bound to the fingerprint of the skeleton. A defect sends the skeleton back; after two repetitions the run escalates (cause `interface-review`). |
| **Tester base** (Basis des Testers, `tester-base.json`, `TreeSnapshot`) | Snapshot of the working tree at the entry into the stage `tests`: path and fingerprint of the content of every tracked or not ignored file, without the run directory. `tests-done` measures against it what the tester changed. |
| **Protected tests** (Geschützte Tests, `tester-tests.json`) | The test files the tester handed over with `tests-done`, with path and fingerprint. `tests-done` refuses a change outside the test paths (`MW-TESTER-003`) and tests that pass against the skeleton (`MW-TESTER-002`). In the stage `build` each of them that changed or is gone is a finding (`MW-TESTER-001`, `ProtectedTests`) that a human can except per path. |
| **Seal** (Siegel, `sealed`, `LogOutcome::Sealed`) | Protocol line that names a file the guardian wrote into the run directory (`tester-base.json`, `tester-tests.json`) and the SHA-256 digest of its bytes. Every later read compares the file with its newest seal; a file that differs, was removed or carries no seal refuses `tests-done` and `reject-tests` (`TesterFileUnsealed`) and is a finding of `MW-TESTER-001` at the finish, which a human can except for exactly that content: the location is `<file>@<sealed>..<read>` with the full digests of the seal and of the bytes read. For `tester-tests.json` the seal also keeps the entries, which count when the file is gone or does not parse. |
| **Tester counters** (Zähler des Testers, `review_repeats`, `test_rejections`) | How often the interface review was repeated and the tests were rejected; in the state of the run, never reset. `reopen` lowers each by one and so frees one more attempt. |
| **Test rejection** (Rückweisung der Tests, `reject-tests`, `reject_tests`, `Command::RejectTests`) | Command of the developer in the stage `build`: rejects the tests of the tester with a required reason and sends the run back to the stage `tests` (new base, `test_rejections` plus one). The third rejection escalates with the cause `tests-rejected` and does not count itself, so `reopen` frees exactly one more; a changed protected test refuses it with `MW-TESTER-001`. |
| **Right** (Recht) | Protected action a role may perform, for instance `ApprovePlan`, `Push` or `Review`. The table `Role::allows` in the domain is the only place that knows rights; a request without the right changes no state. Step 10.2a checks the commands of the run (`rework`, `test`, `mutate`, `open-mr`, `close` and the approvals); `review` and the analysis follow later. |
| **Broker** | Process outside the agent sandbox that works through a fixed directory of requests and is the only one holding the host token. It serves only an agent role, and none of its operations sets an approval; its ticket thread, however, takes over the decision of an authorized person at the ticket and writes it with the role `Human` (ADR 0087). |
| **Operation** (Operation) | A fixed action of the broker with argument rules, for instance `worktree.push` or `host.publish`; every operation corresponds to a port method that needs a token and carries a `Right`. |
| **IPC per task** (IPC je Aufgabe) | Storage of the broker requests and answers in the run directory (`broker/requests`, `broker/answers`) together with the lock `broker/broker.lock`. Two runs in the same working tree therefore do not collide. |
| **Hold** (Haltepunkt, `diff_review_before_mr`) | Project setting: with it `open-mr` waits in `implementation` until a person confirms the diff (`confirm-merge-ready`, label `merge-ready` or command at the ticket); without it (default) `open-mr` checks by itself and moves the phase (ADR 0087). |
| **Ticket approval** (Ticket-Freigabe, `decide_ticket_approval`) | An approval at the ticket instead of the CLI: a label (`plan-approved`, `merge-ready`) or a comment with `/approve-plan`, `/confirm-merge-ready` as the first line, from an authorized person after the request of MergeWarden; the pure decision function of the domain judges an input the port `TicketApprovals` supplies (ADR 0087). |
| **Review package** (Prüfunterlage, `review/index.html`) | Self-contained HTML page in the run directory with the diff per file, the chain from ticket and plan to the criteria, findings and test evidence; `mergewarden review-package` writes it, and at the hold it appears by itself. |
| **Human approval** (Menschliche Freigabe) | Decision only a human may make: plan approval, merge readiness, completion, reopening. |
| **Command** (Befehl) | Requested transition (`ApprovePlan`, `ConfirmMergeReady`, `Rework`, `Finish`, `Abort`, `Reopen`) that the aggregate accepts or rejects and that an error names. |
| **Transition** (Zustandswechsel) | Change between two phases; `RunEvent::PhaseChanged` records it. |
| **Domain event** (Fachliches Ereignis) | Outcome of an accepted command (`PhaseChanged`, `Reworked`, `Escalated`, `Aborted`); describes what happened. The enum carrying it is `RunEvent`. |
| **Ubiquitous language** (Ubiquitäre Sprache) | Shared domain language of experts, code and documentation; terms are not reinterpreted privately. |
| **Human-in-the-loop** (Mensch in der Schleife) | Design principle that critical decisions require human approval; here the four human approvals. |
| **Language** (Sprache) | Interface term, not domain: language of user text (`De` or `En`), resolved from `--lang`, environment and locale. |
| **Port** | Trait in the application layer abstracting the outside world (e.g. `RunRepository`). |
| **Adapter** | Implementation of a port (e.g. `FileRunRepository`). |
| **Driving adapter** (Treibender Adapter) | Adapter that drives the application from outside: CLI and MCP server. |
| **Model Context Protocol** (MCP) | Open standard an agent uses to call the tools of a server; MergeWarden speaks it over stdio. |
| **Tool** (Werkzeug) | A command callable over MCP with an input schema and a structured result; corresponds to a CLI subcommand. |
| **Driven adapter** (Getriebener Adapter) | Adapter the application calls (persistence, external systems). |
| **Composition root** (Kompositionswurzel) | The only place where concrete adapters are wired to use cases (`crates/mergewarden`). |
| **Architecture test** (Architekturtest) | Test in `crates/mergewarden_architecture` that checks each crate's allowed dependencies as a positive list against `cargo metadata`; a violation fails `cargo test`. |
| **Use case** (Anwendungsfall) | Application operation in `RunService` orchestrating domain logic. |
| **Aggregate root** (Aggregatwurzel) | Entry point into a consistency boundary; here `Run`. |
| **Value object** (Wertobjekt) | Immutable type defined by its value (`TicketRef`, `Reason`, `RunLimits`). |
| **Run directory** (Laufverzeichnis) | Directory `.mergewarden/runs/<ticket>/` with `run.json` and the other artefacts of a run. |
| **Instant** (`Timestamp`) | Point in time as milliseconds since the Unix epoch in UTC. Enters the domain as data; `Clock` supplies the current one. |
| **Phase duration** (`PhaseDurations`) | Time accumulated per phase across all visits; the running phase stays open and follows from `phase_since`. |
| **Waiting time** (`waiting`) | Part of the phase duration the run spends waiting for a human – in `MergeRequest` and `Escalated`. It ends as soon as an agent starts the rework or a human reopens the escalated run. |
| **Net time** (`net_duration`) | Elapsed time minus waiting time: what the run actually worked. |
| **Plan** (`plan.md`) | Document of the agent in the run directory that describes the planning. MergeWarden reads it and never changes it; a missing plan blocks the approval. |
| **Basis** (`Basis`) | Value of commit and rules digest of the base branch that a plan approval records. Only the digest of the rule files is compared (approval rules, `.mergewarden/config.json`, `rules.json` and `rules/` of the rules directory, default `.mergewarden`); the commit stays stored and visible (ADR 0088). |
| **Renewal** (`renew_approval`) | A person with the role `human` binds the new digest to the plan approval when the rules digest changed and the plan did not, in the implementation only; the phase stays, the expiry clock restarts. CLI and MCP: `approve-plan`; at the ticket: label or command after the renewal request. |
| **Plan fingerprint** (Planfingerabdruck) | SHA-256 digest of `plan.md` in hexadecimal. The approval binds it; if the current digest differs, the approval no longer holds. |
| **Acceptance criterion** (Abnahmekriterium, `Criterion`) | A checkable requirement with identifier, text, strength, source and an optional scenario; the whole set sits as `criteria.json` in the run directory. |
| **Criterion source** (Kriterienquelle, `CriterionSource`) | Where a criterion comes from: `ticket` for a verbatim entry under the acceptance criteria, `derived` for a derived one; a missing field counts as `derived`. |
| **Ticket text** (Tickettext, `ticket.md`) | The ticket document in the run directory; the approval compares the explicit criteria with it. Without it the check is skipped. |
| **Requirement analysis** (Anforderungsanalyse, `analyse.json`) | The agent's document: status, coverage per category, at most five questions and assumptions. The domain checks shape and limit. |
| **Coverage** (Abdeckung, `Coverage`) | Seven categories (`scope`, `data`, `edge-cases`, `non-functional`, `integration`, `boundaries`, `terms`) with `clear`, `partial` or `missing`. A sufficient ticket may not have a missing scope. |
| **Question** (Rückfrage, `Question`) | A question to a human with category, impact and uncertainty (1–3) and a recommended answer. The five heaviest stay, the rest are counted. |
| **Assumption** (Annahme, `assumption`) | A statement the analysis makes without proof; it is trimmed and feeds the brief. |
| **Evidence kind** (Belegart, `CriterionEvidence`) | How a criterion is proven: `test`, `diff`, `mechanical`, `existing` or `plan-statement`. `existing` needs a location. |
| **Scope** (Umfang, `Scope`) | The allowed file scope from `## Umfang` in the ticket. Every file outside is a `SCOPE-01` finding whose location is the path; it blocks like any `must` finding and can be excepted or switched off. Without the section the check is skipped; an empty section is an error. |
| **Path pattern** (Pfadmuster, `ScopePattern`) | Pattern in the scope: `*` stays in the directory, `**` crosses it, `?` matches one character. Absolute paths, `..` and backslashes are invalid. |
| **Plan pre-check** (Planprüfung vorab, `check-plan`) | The same checks as the plan approval, readable for every role: plan, criteria, ticket, analysis. It changes nothing and approves nothing. |
| **Pre-check** (Vorprüfung, `brief`) | A deterministic look at the ticket without a model: explicit criteria, path patterns, quotes and open questions. It changes no state. |
| **Strength** (Verbindlichkeit) | How binding a criterion is: `must`, `should` or `may` – spoken MUSS, SOLL, KANN. Without a strength the plan approval is rejected. |
| **Scenario** (Szenario) | Optional given/when/then part of a criterion; all of it or none. |
| **Plan step** (Planpunkt, `PlanStep`) | Numbered step of the plan with a class and a text, written as `- S1 (test): …`. Without plan steps there is no plan check, only a rejection. |
| **Step class** (Schrittklasse, `StepKind`) | What a plan step does: `test`, `code`, `docs` or `reuse`, with the tester on also `interface` (skeleton; a test follows before the first `code` step, `MW-PLAN-014`). The class makes the order checkable. |
| **Reuse evidence** (Wiederverwendungsbeleg) | Plan step naming the existing code the plan builds on; at least one is required. |
| **Testability** (Prüfbarkeit, `ensure_testable`) | Property of a criterion that names a number, a threshold or a visible behaviour. A criterion with a word from the blocklist and no digit is not testable and blocks the approval. |
| **Question** (Rückfrage) | Open design question in the plan, written as `- Question: …`. As long as one sits in the plan, the approval is rejected. |
| **Goal** (Soll-Zustand) | Target of the run, written as `- Goal: …`; every plan holds at least one so that after a rework it stays readable where the run is heading. |
| **Revocation** (Widerruf, `revoke_plan`) | Human command that takes the plan approval back: back to `Planning`, fingerprint deleted, no rework counter. |
| **Review target** (Prüfziel, `PipelineTarget`) | Kind of check in the pipeline mode: `plan`, `tests`, `review` or `acceptance`, with the judgment rules of the catalogue that apply to the diff. A target without a rule does not exist. |
| **Pipeline artifact** (Pipeline-Artefakt, `FilePipelineWorkspace`) | File one CI step leaves for the next: `meta.json`, `diff.patch`, `ziele.json`, `ergebnis/<target>.json`, `bewertung.json` and `kommentar.md`. |
| **Pipeline state** (Pipeline-Stand, `PipelineStatus`) | State of the pipeline of one revision: `failed`, `running`, `succeeded` or `unknown`, with the jobs and a log excerpt. Only `failed` blocks the completion; `GitHubHost` knows no state, `GitLabHost` reads it for the head of the open merge request. |
| **Pipeline comment** (Pipeline-Kommentar, `HostComment`) | Comment at the pull request that `pipeline evaluate` posts with `--pr` and `pipeline gate` reads back from there. It starts with the marker `<!-- mergewarden:pipeline sha=<sha> -->`, followed by the JSON block of the assessment. Only an own comment of that revision counts; a foreign or missing one is no assessment. |
| **Pipeline assessment** (Pipeline-Bewertung, `PipelineEvaluation`) | Result of `pipeline evaluate`: per target the findings with the severity from the catalogue, the missing targets and the number of blocking findings. A missing target makes it incomplete. |
| **Pipeline verdict** (Pipeline-Urteil, `PipelineVerdict`) | Decision of `pipeline gate` from the assessment: `allowed`, or denied because no assessment stands, a target is missing, a `must` finding blocks or the assessment names another commit. |
| **Plan length** (Planlänge, `MAX_LENGTH`) | Maximum length of a plan: 58,000 characters, counted in characters. Beyond that the plan check rejects with `PlanError::TooLong`. |
| **Plan style** (Planstil, `HEDGING_WORDS`) | Blocklist of hedging words ("could", "maybe", "might", "könnte") that goals and steps of a plan must not contain. |
| **Usage** (Verbrauch, `usage`) | What one agent call cost: step, model and harness, input and output tokens, optionally effort, cache write, cache read, amount and duration. Stands in the protocol as an outcome of its own; missing values stay missing. |
| **Usage comparison** (Verbrauchsabgleich, `UsageSource`) | A read-only check against the harness logs: the reported and the measured sum plus gaps per agent action. Writes nothing into the protocol. |
| **Sub-step** (Teilschritt, `StepDurations`) | The duration of a step inside a phase (`test`, `review`, `mutate`, `exception`), read from the protocol: run start, phase transitions and step evidence form a time axis, and every interval counts for the step that ends it. Not part of the state and never estimated. |
| **Kind of waiting time** (Art der Wartezeit, phase) | Why a run waits for a human: planning (`plan`), merge request (`code`), escalation (answer). The reference also separates the exception; in MergeWarden the run does not wait for it. |
| **Finding rule frequency** (Befund-Regel-Häufigkeit, `RuleCounts`) | How often a rule was named in review rounds, per run and in total. A round counts an ID once; a reused round counts nothing. Not a failure class: that needs two runs (`Failures`). |
| **Test commands** (Testbefehle, `tests`) | List in `.mergewarden/config.json` of the base branch: per sub-project name, path patterns, command, directory and `always`. `test` without a command runs the parts whose pattern matches a changed file; all parts together are one evidence, and a red part makes it red. |
| **Attempt counter** (Versuchszähler, `max_test_attempts`) | The most failed test runs (default 5), counted from the protocol since the last `rework`, `answer` or `reopen`; after that `test` blocks. |
| **Time limit of a test run** (Zeitlimit, `test_timeout_seconds`) | Hard limit for a test command (60 to 7200 seconds, default 900): after it the process group ends, the report carries `timed_out`, and there is no test result. Unlike the time budget `--max-test-seconds`, which only measures. |
| **Test run** (Testlauf, `run_tests`) | Execution of a test command in implementation or merge request; the result is the report `tests.json`, no phase change. The protocol record carries the diff fingerprint; without `diff.patch` no test runs. |
| **Cleaned environment** (Bereinigte Umgebung) | The environment of a test run: only an allow list of variables reaches the command, values of secrets from 8 characters on appear as `<REDACTED>`, and files the run creates that `.gitignore` does not know give a hint (`new_files`). Protection of the guardian, no sandbox; ADR 0094. |
| **Setup** (Einrichtung, `init`) | Creates `.mergewarden/config.json`, the template of the approval rules and the labels at the host and never overwrites an existing file. Only the role `human`; MCP tool `init`. |
| **Health check** (Gesundheitsprüfung, `doctor`, `diagnose`) | Read-only check of a project: configuration and rules load, host reachable, the credential may write, base branch protected, approvals lapse with new commits, labels exist and differ. Each defect names its remedy; secrets never appear. Only the role `human`; MCP tool `doctor`. |
| **Test command** (Testbefehl, `TestCommand`) | Program plus argument list, never a shell line; that removes quoting and shell interpretation. |
| **Test report** (Testbericht, `TestReport`) | Record of a test run: command, instant, exit code, cut output. `status` follows from the exit code alone. |
| **Test level** (Testebene, `unit`, `integration`, `e2e`) | Level a test step checks on; every test step names exactly one. |
| **Unit under test** (Prüfgegenstand) | The checked unit, noted as a code span in the test step (`Run::approve_plan`); without it the plan is rejected. |
| **Test file** (Testdatei) | A file that a directory (`tests`, `test`, `__tests__`, `spec`) or its name (`test_`, `_test.`, `.test.`, `.spec.`, `Test.java`) marks as a test. Only there `checks::TestQuality` checks. |
| **Assertion** (Prüfaussage) | A line in a test that checks a result (`assert`, `expect(`, `t.Errorf`). `TEST-QUALITY-02` reports a newly added test without an assertion or with a constant as its only assertion. |
| **Branch count** (Zweigzahl) | Number of lines with a branch in the body of a function (`checks::Complexity`). The limit is a parameter of the project, `DEFAULT_MAX_BRANCHES = 10` the fallback; a `match` counts once. |
| **Exception** (Ausnahme, `except`) | Human lifting of exactly one blocking finding, word for word for rule and location, with a reason in the protocol. An agent cannot grant it. |
| **Handbook** (Handbuch) | One-page guide to using MergeWarden (`docs/guide.md`, in English `docs/guide.en.md`); the technical documentation stays arc42. |
| **Mutant** (Mutante, `mutation.json`) | Described change to one line: criterion, path, line, current text, replacement. `mutate` applies it in a copy and runs the tests there. |
| **Mutation evidence** (Mutationsbeleg, `MutationEvidence`) | Result of a mutation run: criterion, path, line and `caught`. Caught means a test fails because of the change; survived is a finding about the tests. |
| **Test runtime** (Testlaufzeit) | Measured duration of a test run per target project, as `duration` in `tests.json`; `MW-TEST-002` checks it against the budget. |
| **Boundary case** (Grenzfall) | An input at the edge of the value range or an error path. `TQ-04` (`MW-TEST-003`) requires a test to cover it; property-based tests cover boundaries systematically. |
| **Level choice** (Ebenenwahl) | Choice of test level a change is checked on. `TQ-06` (`MW-TEST-004`) requires the whole path at an integration boundary, not only its ends. |
| **Criterion reference** (Kriterienbezug) | Identifier of the shape `CRITERION-<digits>` in a plan step. Only identifiers from `criteria.json` are allowed; a foreign one blocks with `PlanError::UnknownCriterion`, and the comparison is case sensitive. |
| **Unused step** (Ungenutzter Schritt) | Plan step without a criterion reference. It does not block, but it is written into the protocol as the `PLAN-04` note (`LogOutcome::Noted`). |
| **Foreign scope** (Fremder Umfang) | Target, package or script run in the plan that the ticket does not name: `ForeignNetworkTarget`, `ForeignDependency` or `ScriptExecution`. A `curl`/`wget` into a shell always blocks. |
| **Time budget** (`--max-test-seconds`) | Upper limit for the duration of a test run. The report carries it next to the measured duration; exceeding it is a finding, not an error. |
| **Test evidence** (Testbeleg, `TestEvidence`) | Evaluation of the test verdicts in the protocol: number of runs and whether a failure stood before the first pass (red before green). The acceptance additionally demands that the newest run passed and carries the fingerprint of the diff under review (`TestsStale`). |
| **Evidence requirement** (Nachweispflicht, `test_evidence`) | Condition of `finish`: red before green and, per `must` criterion with the evidence kind `test`, a caught mutant on the current diff. The switch `test_evidence` in `.mergewarden/config.json` sets each of the two to `off`, `warn` (default) or `block`; if `rules.json` switches off `MW-TEST-001` or `MW-TEST-005`, it counts as `off`. The test evidence (`TestEvidence`) is the evaluation, the evidence requirement the obligation. |
| **Caught mutant** (Gefangene Mutante, `caught`) | A mutant on which a test failed; the `mutated` protocol line carries `caught: true` and the fingerprint of the diff (`diff`). It counts only on that diff; a line without a fingerprint counts as stale, a surviving mutant counts for nothing. |
| **Red before green** (Rot vor grün, `red_first`) | Order that proves a test: failed first, passed afterwards. A green run without a previous failure proves nothing. |
| **Finding** (Befund) | Record of a review: target, rule, location, description and verdict. Only a valid finding arises from a draft. |
| **Verdict** (Verdikt) | How sure a finding is: `confirmed`, `open` or `refuted`. A missing verdict counts as `confirmed`. |
| **Severity** (Schwere) | Bindingness of the violated rule: `must` blocks, `should` asks for a reason. Only confirmed must findings block. |
| **Target** (Ziel) | Area a finding is about: `plan`, `tests`, `review` or `acceptance`. |
| **Location** (Fundstelle, `location`) | Where the rule was violated: a path, optionally with a line or free text. Only the leading path counts; if it names no changed file, the finding never blocks. |
| **Blocking finding** (Blockierender Befund, `blocks`) | Confirmed violation of a must rule whose location names a changed file. It denies the acceptance until it is fixed or refuted. |
| **Finish** (Abschluss, `finish`) | Human decision at the end of the merge request. It reads the findings from `findings.json` and the diff from `diff.patch`; it blocks while a blocking finding in the diff is open and requires the diff. |
| **Configured check** (`ConfiguredCheck`) | A project's check from `checks` in the configuration: name, path patterns, the command as an argument list and a working directory. Selected over the changed files, executed without a shell; a failure reports `MW-CHECK-01` with `reproduce`. |
| **Rule catalogue** (`RuleCatalogue`) | The rules in force for a review, ordered by identifier. It is assembled from the built-in rules, the 54 rules of the reference (`reference()`, ADR 0036), `rules.json` and the plugins under `rules/`; a later set overrides an earlier one. |
| **Rule identifier** | English words and a number (`SCOPE-01`, `TEST-QUALITY-02`, `CRITERION-1`). The mapping from the German abbreviations of the reference stands in ADR 0035; number and severity stay. |
| **Rule binding** (`bind_severities`) | At the acceptance the domain replaces the reported severity of every confirmed finding with the severity of its rule; an unknown identifier denies the acceptance. |
| **Rule set** (`RuleSet`) | One file of the catalogue: name, optional language, excluded path patterns and rules. A set with a language applies only to a review of that language. |
| **Applicability** (`Rule::applies_to`) | Whether a rule judges the change. It holds while one changed file lies outside its `Ausgeschlossen:` patterns; a diff without a file switches nothing off. The acceptance sets findings of rules that do not apply aside and notes them in the protocol. |
| **Excluded** (`Ausgeschlossen:`) | Line of a legacy target file with path patterns the set does not judge (for example `**/*.md, docs/**`). The last line wins; `*` and `?` stay inside one directory, `**` crosses directories. |
| **Check** (`checks::TestQuality`, `checks::Complexity`) | Mechanical check over the diff: a new test without an assertion (`TEST-QUALITY-02`) and a function above the branch limit (`MW-CODE-QUALITY-001`). `review` and `finish` mix their findings into the reviewer's. |
| **Check candidate** (`CheckFinding`) | Candidate of a check: rule, location, description. Only `Findings::from_checks` turns it into a finding with target, severity and reproduction command from the catalogue. |
| **Mechanical finding** (`Origin::Mechanical`) | A finding of a tool that anyone can repeat with the named `reproduce` command. It proves a violation instead of claiming it. |
| **Judgment** (`Origin::Judgment`) | A finding from a reviewer's assessment. It may name no reproduction command because a repeated review may decide differently; it grounds itself with `ground`. |
| **Review round** (`ReviewRound`) | One review of a change with a given fingerprint, recorded in the protocol. A second request with the same fingerprint inherits the verdict and costs no budget. |
| **Diff fingerprint** (`DiffHash`) | SHA-256 digest of the diff under review, in hexadecimal. It binds findings to exactly the change they arose from. |
| **Diff** (`Diff`) | The change under review as a unified diff from `diff.patch`. The adapter hands over text and fingerprint together, the domain reads the changed files from it. |
| **Plan check** (Planprüfung, `PlanCheck`) | Deterministic check of the plan before the approval: coverage of the criteria, test first, reuse evidence. |
| **Revision** | Counter of a run's accepted transitions. The use case reads it with the state and hands it back on save; if it differs from the stored value, the write counts as stale and is discarded. |
| **Clock** (Uhr) | Outbound port of the application for the current instant. The domain reads no clock, and `SystemClock` is the only adapter that touches system time. |
| **Run log** (Protokoll) | Append-only `log.jsonl` in the run directory: per action the time, actor, action, result and artifacts – rejections included. |
| **MergeWarden** | Name of the tool and of this project; it replaces the predecessor project, a Python implementation. |
| **FSL** | Functional Source License: allows non-commercial and non-competing use, becomes Apache-2.0 after two years. |
| **Architecture decision record** (`ADR`) | Briefly argued architecture decision under `docs/adr/`; the index in chapter 9 is generated from it. |
| **Line coverage** (`Coverage`) | Share of the lines in production code that the tests execute; measured by `cargo xtask coverage`. |
| **Draft** (`draft`) | Merge lock at the host: state of a merge request in which it cannot be merged (GitLab: prefix `Draft: `, GitHub: field `draft`). With `draft_pull_requests: true`, `open-mr` creates it and sets it back with every new state; only a person may lift it, through `finish` or `confirm-merge-ready`, never an agent and never the broker (ADR 0085). |
| **Review thread** (`ReviewThread`) | Discussion at the pull request that carries a finding. A marker in the body binds the thread to `rule@location`; an open thread denies `finish`, a resolved one does not (ADR 0070). |
| **Branch protection** (`BranchProtection`) | Protection of the target branch at the host. When the host reports it as unprotected, `finish` denies the end; "cannot tell" blocks nothing. |
| **GitLab host of the caller** (`GitLab-Host des Aufrufers`, `HostTarget::GitLab`) | The one GitLab host MergeWarden trusts with a token: the address in `MERGEWARDEN_GITLAB_API` (`gitlab.com` without it). The host of `origin` must equal it; the repository never decides it. |
| **Time spent** (`Zeiterfassung`) | Duration of a run that `finish` books at the merge request when the host can (GitLab). A refused booking leaves a note in the protocol and denies nothing. |
| **Ticket comment** (`Statuskommentar`) | Exactly one comment per ticket, rewritten by the start and every phase change. The marker in the first line finds it again; comments of people stay untouched. |
| **Marking** (`marking`) | Notice at the top of every published text that names MergeWarden as its maker. It stands directly after the marker line so it is the first visible line, and a second call does not set it twice (ADR 0071). |
| **Secret check** (`marking::guard`) | Check of the text before posting against the shapes `cargo xtask secrets` knows as well. A match prevents the post and names rule and line, never the value (ADR 0071). |
| **Askpass** (`askpass`) | Helper git calls for credentials. MergeWarden is it itself, called by its path: it answers only for the host of `origin` and reads the token from a nameless file, never from a named one (ADR 0072). |

## Sources

The terms follow the German usage in the specialist literature:

- [Domain-driven Design – Wikipedia](https://de.wikipedia.org/wiki/Domain-driven_Design): ubiquitous language, value object, aggregate, domain events.
- [Hexagonal Architecture – Wikipedia](https://de.wikipedia.org/wiki/Hexagonale_Architektur): ports and adapters.
- [Hexagonal Architecture – HappyCoders](https://www.happycoders.eu/de/software-craftsmanship/hexagonale-architektur/): primary or driving and secondary or driven ports and adapters, use case.
- [Dependency Injection – OER Informatik](https://oer-informatik.de/dependency-injection): composition root.
