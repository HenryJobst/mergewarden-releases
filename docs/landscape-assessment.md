# Assessment against the state of AI-assisted development

> [Deutsch](landscape-assessment.de.md) · **English**

> Status: version 0.3.1, 2026-12-28

> This assessment is the project's own judgment, not an independent review.

## Key finding

The sources we have evaluated daily since November 2026 converge on the same line:

- Control belongs in deterministic structures outside the agent (permissions,
  gates, CI), not in prompts.
- Code generation is no longer the bottleneck, verification is.
- Approvals must be tied to objective signals. Otherwise an agent optimizes the
  metric literally and, for example, weakens tests.

This is where MergeWarden starts: an agent plans, implements and delivers. A state
machine enforces the course of the run, and the approvals that cannot be delegated
stay with people. The checks run without a model.

## What the sources say and what MergeWarden does about it

"Covered" means the behavior is implemented and described in the handbook.
"Partly" means the core is implemented and a part is missing.

| No. | Finding | Sources (reliability) | MergeWarden's answer | Status |
| --- | --- | --- | --- | --- |
| T1 | Control belongs outside the agent, not in the prompt | AWS, Duncan, Kumawat (late November to early December 2026, medium) | State machine with roles; the run enforces mandatory steps, and an addition to the prompt cannot bypass them | covered |
| T2 | Configuration from the repository is input an attacker controls | Adversa (medium); Codex 0.169 (medium) | Configuration, rules, prompts and approval rules come from the base branch, never from the working tree | partial: `init` writes the template of the approval rules with a path rule for the files of the agent tooling and the protection for Claude Code and OpenCode |
| T4 | Tie internal approvals to CI results | Duncan (December 2026, medium) | A red pipeline refuses completion even with a valid approval; an unreadable state blocks | covered |
| T5 | Proxy metrics are optimized literally, tests get weakened | Duncan, Karpathy, Kumawat (medium); Anthropic on the Rust migration (self-reported, high for the method): 98 % green tests at about 25 % parity with production | Rules against deleted, disabled or weakened tests; "red before green"; protection of the tester role's tests; mutation evidence | partly: the test command the caller passes is not checked against the configured one; "red before green" no longer counts a state with a failure and a pass; any change between a flaky red and green stays open |
| T6 | Agent patches are larger than necessary | Microsoft Research (high for the benchmark, medium for transferability) | The scope is stated in the ticket and checked against the diff | partial: branches covered, files only with a scope in the ticket |
| T7 | The volume of unread agent code does not replace human approval | METR (medium): about half of the benchmark-green PRs would not have been merged by maintainers | Only a human approves plan, code and exceptions; the review material and the obligation by path rules make reading targeted | covered |
| T8 | Secrets do not belong in prompts and logs | NordLayer, SemiAnalysis (medium) | Secret scan before posting; tokens only through the broker, never on the command line or in the environment | covered |
| T10 | Merge duplicate reports of several observers | OpenAI (medium, self-reported): 37 % of findings were duplicates; Duncan (medium) | Before rework, blocking findings are grouped by rule and file, without a model | covered |
| T14 | Cost and consumption are controllable and must be measured | AWS, Dohmke (low to medium) | Mandatory budget per agent run, cost and consumption per phase | covered |
| T18 | An agent's own report is unreliable | FrontierHarness (vendor benchmark, medium to high): 68 to 82 % of failures ended with a "done" message | The result comes from the run (tests, diff, pipeline), not from the agent's report | partly: same point as the test command |
| T20 | A model as reviewer judges too mildly; only a substantiated finding should block | METR (high to medium); Netflix (medium) | Every finding carries its origin; only a confirmed mandatory finding with a location in the diff blocks | covered |
| T22 | Observe new rules first, then enforce | Claude Ship (vendor claim); OpenAI (medium); Uber (medium to high) | A single rule or approval duty can first only observe: its findings appear in the log, but do not block and ask for no approval | covered |
| T26 | Requirements get lost when they exist only in the prompt | "Formalize or Lose It" (hackathon, not peer-reviewed, medium) | Criteria are an artifact; acceptance demands a verdict with evidence per criterion, bound to the diff | covered |

## Where MergeWarden does not yet meet the findings

The page ["How it works and the trust model"](how-it-works.md) names the same points as limits and as
planned features. They are listed by number here; how much
a gap weighs for productive use is given as a rank in the table below.

- **Isolation (T3).** The sources name the boundary outside the agent as a
  precondition for trust. By default, Claude Code runs in a local virtual machine
  ([sandbox](sandbox.md)). An independent review is pending, and so are more agent tools,
  Windows and the Kubernetes cluster with OpenSandbox.
- **Test command (T5).** The configured test command is to take precedence over the
  caller's.
  Also, a failure is to count as "red" only if the later pass runs on changed
  code.
- **Supply chain of the agent tooling (T9).** MergeWarden does not check the agent's
  skills, plugins and MCP servers.
- **More critical paths (T25).** These include symlinks, submodule pointers and
  `CODEOWNERS`.

MergeWarden leaves some topics out on purpose: attack tests by agents (T15), agent
transcripts as an object of review (T16), and the check after deployment (T23). The claim is
to check the course of work up to the merge without calling a model itself.

The table summarizes the gaps and omissions with their status:

Legend for the column "Rank" (weight of the gap for productive use):

- **1**: weighs most,
- **2 to 5**: the higher the number, the lower the weight,
- **same number**: same weight,
- **–**: left out on purpose, therefore not ranked.

| No. | Finding | What is missing, or left out on purpose | Rank | Status |
| --- | --- | --- | --- | --- |
| T3 | Isolation outside the agent | Claude Code runs in a local virtual machine on request or when the project demands it; an independent review, more agent tools, Windows and the cluster are missing | 1 | partly |
| T5 | Proxy metrics are optimized literally | The test command passed by the caller is not checked against the configured one; "red before green" no longer counts a state with a failure and a pass; any change between a flaky red and green stays open | 2 | partly |
| T9 | Supply chain of the agent tooling | The repository itself is protected; MergeWarden does not check the agent's skills, plugins and MCP servers | 5 | partly |
| T15 | Attack tests by agents in every phase | Not part of the guardian | – | deliberately not |
| T16 | Agent transcripts as an object of review | The claim is to check the course of work without calling a model | – | deliberately not |
| T23 | Check after deployment | MergeWarden ends at the merge | – | deliberately not |
| T25 | Files that are never approved automatically | `.gitattributes` and `.gitmodules` are covered; symlinks, submodule pointers and `CODEOWNERS` are not | 4 | partly |
| T27 | Protocol outside the agent's reach | The protocol is committed in the run's branch, pushed and compared with the host; in the working tree it stays writable | 3 | partly |

## How reliable the assessment is

The assessment is based on daily summaries of trade news. Part of the sources are
vendor statements, single opinions or reports that have not been peer-reviewed;
the "reliability" column says which. Figures from vendor statements are to be read
as such. The assessment is updated with every new summary; this page reflects the
state at the time of the release and is to be checked against the internal version
and the handbook before each release.
