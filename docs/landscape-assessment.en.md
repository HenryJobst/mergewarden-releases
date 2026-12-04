# Assessment against the state of AI-assisted development

> [Deutsch](landscape-assessment.md) · **English**

> Status: version 0.1.0, 2026-12-04

> **Draft.** This page is meant to be published alongside the programs. It explains
> why MergeWarden follows what is currently known about AI-assisted software
> development, and names the places where it does not yet. It is an excerpt from an
> internal assessment that is kept up to date. The ratings are the project's own
> judgment, not an independent review.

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
| T4 | Tie internal approvals to CI results | Duncan (December 2026, medium) | A red pipeline refuses completion even with a valid approval; an unreadable state blocks | covered |
| T5 | Proxy metrics are optimized literally, tests get weakened | Duncan, Karpathy, Kumawat (medium); Anthropic on the Rust migration (self-reported, high for the method): 98 % green tests at about 25 % parity with production | Rules against deleted, disabled or weakened tests; "red before green"; protection of the tester role's tests; mutation evidence | partly: the test command the caller passes is not checked against the configured one |
| T7 | The volume of unread agent code does not replace human approval | METR (medium): about half of the benchmark-green PRs would not have been merged by maintainers | Only a human approves plan, code and exceptions; the review material and the obligation by path rules make reading targeted | covered |
| T18 | An agent's own report is unreliable | FrontierHarness (vendor benchmark, medium to high): 68 to 82 % of failures ended with a "done" message | The result comes from the run (tests, diff, pipeline), not from the agent's report | partly: same point as the test command |
| T20 | A model as reviewer judges too mildly; only a substantiated finding should block | METR (high to medium); Netflix (medium) | Every finding carries its origin; only a confirmed mandatory finding with a location in the diff blocks | covered |
| T6 | Agent patches are larger than necessary | Microsoft Research (high for the benchmark, medium for transferability) | The scope is stated in the ticket and checked against the diff | covered for files and branches |
| T26 | Requirements get lost when they exist only in the prompt | "Formalize or Lose It" (hackathon, not peer-reviewed, medium) | Criteria are an artifact; acceptance demands a verdict with evidence per criterion, bound to the diff | covered |
| T8 | Secrets do not belong in prompts and logs | NordLayer, SemiAnalysis (medium) | Secret scan before posting; tokens only through the broker, never on the command line or in the environment | covered |
| T14 | Cost and consumption are controllable and must be measured | AWS, Dohmke (low to medium) | Mandatory budget per agent run, cost and consumption per phase | covered |
| T2 | Configuration from the repository is input an attacker controls | Adversa (medium); Codex 0.169 (medium) | Configuration, rules, prompts and approval rules come from the base branch, never from the working tree | covered: `init` writes the template of the approval rules with a path rule for the files of the agent tooling and the protection for Claude Code and OpenCode |

## Where MergeWarden does not yet meet the findings

The page ["How it works and the trust model"](how-it-works.en.md) names the same points as limits and as
planned features. In order of their weight for productive use:

1. **Isolation (T3).** The sources name the boundary outside the agent as a
   precondition for trust. Today the agent runs without a sandbox. OpenSandbox is
   planned as the solution.
2. **Test command (T5).** The configured test command is to take precedence over the
   caller's.
3. **Protocol in the repository (T27).** The protocol is stored locally and can be
   forged by anyone who can write the run directory. The plan is for MergeWarden to
   write it into the repository itself; that makes a run resumable on another
   device and provides a trail against which the local protocol can be checked.
4. **Observe mode (T22).** New rules should first observe before they block.
5. **More critical paths (T25) and grouped findings (T10).** These include symlinks,
   submodule pointers and `CODEOWNERS`, and grouping findings by cause.
6. **Supply chain of the agent tooling (T9).** MergeWarden does not check the agent's
   skills, plugins and MCP servers.

MergeWarden leaves some topics out on purpose: attack tests by agents (T15), agent
transcripts as an object of review (T16), and the check after deployment (T23). The claim is
to check the course of work up to the merge without calling a model itself.

The table summarizes the gaps and omissions with their status:

| No. | Finding | What is missing, or left out on purpose | Status |
| --- | --- | --- | --- |
| T3 | Isolation outside the agent | The agent runs without a sandbox; OpenSandbox is planned | open |
| T9 | Supply chain of the agent tooling | The repository itself is protected; MergeWarden does not check the agent's skills, plugins and MCP servers | partly |
| T10 | Merge duplicate reports of several observers | Findings have a schema and review rounds; grouping by cause does not exist | open |
| T22 | Observe new rules first | An observe mode is not implemented | open |
| T25 | Files that are never approved automatically | `.gitattributes` and `.gitmodules` are covered; symlinks, submodule pointers and `CODEOWNERS` are not | partly |
| T27 | Protocol outside the agent's reach | The protocol is stored locally and not in the repository | open |
| T15 | Attack tests by agents in every phase | Not part of the guardian | deliberately not |
| T16 | Agent transcripts as an object of review | The claim is to check the course of work without calling a model | deliberately not |
| T23 | Check after deployment | MergeWarden ends at the merge | deliberately not |

## How reliable the assessment is

The assessment is based on daily summaries of trade news. Part of the sources are
vendor statements, single opinions or reports that have not been peer-reviewed;
the "reliability" column says which. Figures from vendor statements are to be read
as such. The assessment is updated with every new summary; this page reflects the
state at the time of the release and is to be checked against the internal version
and the handbook before each release.
