# MCP server

> [Deutsch](mcp.de.md) · **English**

> Status: version 0.3.2, 2026-12-30

`mergewarden-mcp` exposes the same run as the CLI through the
[Model Context Protocol](https://modelcontextprotocol.io/). An agent calls tools
instead of starting subprocesses and interpreting text output. The application
layer is the same; there is no second truth about transitions.

On this page:

<!-- toc -->
- [Installation](#installation)
- [Start](#start)
- [Connecting an agent](#connecting-an-agent)
- [Tools](#tools)
- [Results](#results)
  - [Recording of the run](#recording-of-the-run)
- [Role and errors](#role-and-errors)
- [Language and measurement](#language-and-measurement)
- [Limits](#limits)
<!-- /toc -->

## Installation

The binary is built from the workspace or installed directly:

```bash
cargo install --path crates/mergewarden_mcp
cargo build -p mergewarden_mcp --release
```

`cargo install` puts `mergewarden-mcp` into `~/.cargo/bin`; the release build
lands in `target/release/mergewarden-mcp`. The pinned toolchain
(`rust-toolchain.toml`) is the prerequisite, at least Rust 1.89.

## Start

The server speaks JSON-RPC over stdin and stdout only. It runs until the client
closes the connection.

```bash
mergewarden-mcp --lang en --role developer
mergewarden-mcp --state-file .mergewarden/runs --max-reworks 5 --timings
```

| Option | Environment | Default | Effect |
| --- | --- | --- | --- |
| `--state-file <DIR>` | `MERGEWARDEN_STATE_FILE` | `.mergewarden/runs` | Root of the run directories |
| `--run <RUN>` | `MERGEWARDEN_RUN` | – | Run to use when there are several: directory name or ticket reference |
| `--expected-git-dir <DIR>` | `MERGEWARDEN_EXPECTED_GIT_DIR` | – | Expected common git directory; the server does not start when it differs |
| `--rules-dir <DIR>` | `MERGEWARDEN_RULES_DIR` | `.mergewarden` | Directory with `rules.json`, `rules/*.md` and `rules/*.json` |
| `--rule-language <LANG>` | `MERGEWARDEN_RULE_LANGUAGE` | none | Language sets the severity of findings is bound against |
| `--role <analyst\|developer\|reviewer\|tester\|human>` | `MERGEWARDEN_ROLE` | `developer` | Role the server executes commands as; decides the rights |
| `--max-reworks <N>` | – | `3` | Rework budget of new runs |
| `--max-reviews <N>` | – | `3` | Review rounds over new changes; a reuse costs nothing |
| `--max-test-seconds <SECONDS>` | – | none | Time budget of a test run; exceeding it is a finding |
| `--lang <de\|en>` | `MERGEWARDEN_LANG` | locale, otherwise English | Language of every answer |
| `--timings` | `MERGEWARDEN_TIMINGS=1` | off | Duration of every tool call on stderr |

## Connecting an agent

Every MCP client configures the server as a command with arguments. A typical
entry looks like this:

```json
{
  "mcpServers": {
    "mergewarden": {
      "command": "mergewarden-mcp",
      "args": ["--role", "developer", "--lang", "en"]
    }
  }
}
```

For approvals a human starts the same server with `--role human`. An agent that
could approve itself would defeat the rule; that is why the role is not a tool
option but a start option. Inside an agent run the server does not start with
`--role human`: if `MERGEWARDEN_AGENT_RUN` is set or a `mergewarden agent` is in the
parent chain, it ends with exit code 1 and a sentence on the error output before it
reads anything (ADR 261222-213739).

With an agent role the server reaches the host only through the broker that
serves the run (`mergewarden agent`): `open_mr` and `close` fail without it with
a fixed sentence instead of working with the token from the environment
(ADR 261122-162820).

With `MERGEWARDEN_STATE=broker` the server sends every tool call of an agent that reads or changes the run to the
broker as a command (ADR 261224-002848). The answer is then the text of the CLI, without
structured fields; it is an error when the command does not end with exit code 0. The server refuses the tools of a
person on this way. In the [sandbox](sandbox.md) this way always applies; on the host nothing
changes without the variable.

The former `--actor` flag is replaced and is not carried on as an alias: a call
with `--actor` breaks at the argument parser instead of silently running as
`developer`. The migration replaces `--actor agent` with `--role developer` (or
`analyst`/`reviewer`/`tester`), `--actor human` with `--role human`, and
`MERGEWARDEN_ACTOR` with `MERGEWARDEN_ROLE`; a still-set `MERGEWARDEN_ACTOR`
(even empty) aborts the start. The role still stands in the
protocol field `actor`.

The server starts no agent and therefore has no tool and no parameter for the addition to the prompt of a
call (`mergewarden agent --prompt-append`, CLI only; ADR 261206-184949, point 12).
The project files (`append.md`, `<role>.append.md`) and the output language (`prompts.output_language`)
act the same for every agent that `mergewarden agent` starts, whether it uses the MCP server or the CLI. A
later tool that starts an agent would get the parameter `prompt_append` for the role `human` only.

## Tools

| Tool | Argument | Effect |
| --- | --- | --- |
| `start` | `ticket` (reference, e.g. `42`, `local:7`, `gitlab:host/project#42`) | Creates a run and puts it into `Planning` |
| `status` | `json` (optional, boolean) | Reports the stored run or a hint; below it the blocking findings of `findings.json`, grouped by rule and file (ADR 261207-090903), without excepted findings and without `MW-CHECK-01`, the human exceptions of the run, and a line with the rules that only observed in the newest review round (ADR 261207-073109). In planning after `reopen` also the feedback on the merge request: the count of threads and comments, the first three, and in the payload `host_feedback` with `threads`, `comments`, `omitted`, `unchecked` and `unchecked_authors` (authors whose rights could not be checked; ADR 261207-115121). In the implementation it also names what `open_mr` still lacks (plan approval, rule evaluation, review, acceptance, with the hold the confirmation, each with its role), in the payload `open_readiness` with `ready` and `missing` (`plan_approval`, `rules_not_evaluated`, `review`, `acceptance`, `confirmation`, `plan_changed`, `basis_changed`, `blocking_findings`), a read error as `open_readiness_error` (#216). With `json: true` it returns the JSON document of `status --json` instead of the text (phase chain, steps, `waiting_for`, `next_step`; ADR 261214-113222) |
| `timeline` | – | Prints the protocol of the run as a timeline, oldest record first |
| `metrics` | – | Metrics over all runs of the project: reworks, duration, median, time per phase; observed rules stand in a line of their own, apart from the counted ones (ADR 261207-073109) |
| `audit` | – | Decisions of all runs as an audit: what was decided and how it ended |
| `classes` | – | Rules that came back in more than one run, how they are enforced, and the longest chain per run |
| `drift` | – | Compares every plan approval with today's state: a moved commit and a changed rules digest |
| `init` | `harness` (optional: list of `claude-code`, `opencode`; all without it) | Only a person (`--role human`): creates `.mergewarden/config.json`, the template of the approval rules, the protection of the agent harnesses (`.claude/settings.json`, `opencode.json`; the parameter `harness` names the ones to write, all without it) and the labels at the host; never overwrites an existing file |
| `doctor` | – | Only a person (`--role human`): checks read-only configuration, rules, CI checks missing under `tests`, host, rights of the credential, branch protection, approval setting and labels and names the remedy for each defect; a defect is the content of the answer (`structuredContent.healthy`, `defects`), no failure of the tool |
| `approval_evaluate` | `kind` (optional: `diff` as the pipeline does, the default, or `plan` as a preview only), `judgement` (optional: judgment file of the reviewer for the preview only; an agent role names a file inside the project or the runs directory) | Read-only, for every role: shows whether the change needs an approval (required, not required, judgment missing), the reasons with their source (label, configuration change, critical path, path rule with identifier and at most ten paths, verbal rule) and the conflicts of the rules as `MW-APPROVAL-001` to `003` (not blocking) and the hits of observed rules (`Mode: observe`), which ask for no approval. Rules, `critical_paths` and the label setting come from the base branch, never the working tree; the files come from the diff against it. Only the pipeline checks the label on the merge request. An invalid rules file is an error; with `code_approval: off` nothing is read. CLI: `mergewarden approval-evaluate`. The judgment on verbal rules is written by the project's review job, never by MergeWarden; format and duties are in the [guide](guide.md#judgment-of-the-reviewer) (ADR 261126-104955) |
| `open_mr` | – | Developer and human only: commits the code with the paths of the diff, pushes, and opens or updates the pull request. In a recorded run (ADR 261207-115121) its branch must be checked out, otherwise the error names `resume`; without recording `open_mr` creates the branch as before. With `diff_review_before_mr` it publishes nothing until a person has confirmed the diff and names what is missing; without the setting it checks the plan approval, review and acceptance itself (ADR 261125-235734). Except on GitHub, the pass that opens the merge request compares the run record with the state at the host and refuses on a finding `MW-RECORD-001` to `-003`; the message names the `except` command for each. An agent asks the host through its broker; without a broker `open_mr` fails (ADR 261209-061215). When the merge request is open already and there is no new code, the call changes nothing at the host and answers `already_open: true` (#206) |
| `advance` | – | Does the next step the role of the server may do, or says who is up (#152): when nothing is missing and the role may publish, the same answer as `open_mr`; otherwise, without a protocol line, `structuredContent` with `action` `waiting` (and `missing` as `open_readiness` in `status`), `next` (with `command` and `role`) or `nothing`. `waiting` and `next` correspond to exit code 3 of the CLI (`mergewarden advance`); with `diff_review_before_mr` the tool never publishes |
| `close` | – | Developer and human only: deletes the branch of a finished run, locally and at the host; the run directory stays. A branch that is gone is no error: `branch` in the payload names `local` and `host` with `deleted` or `absent`. A checked-out branch is an error that suggests switching to the base branch (ADR 261208-204622). Under the broker an agent deletes the branch at the host only after its merge request was merged (ADR 261209-061215) |
| `discuss` | – | Opens a discussion thread at the pull request for every blocking finding; a finding that already has one stays untouched; role `reviewer` or `human` |
| `pipeline_retrigger` | `pr` (optional; without it the pull request of the run) | Only a person (`--role human`): restarts the job `approval` of the pipeline when a valid approve of a second person holds for the head, and only that job; without an approve it does nothing and says so. It does not wait; waiting is offered by `mergewarden pipeline retrigger --wait` at the CLI. An agent asks the broker (`pipeline.retry`) |
| `sync` | – | Only a person (`--role human`): asks the ticket for the approval of the plan; a label of an authorized person or `/approve-plan` as the first line of a comment after the request is taken over by the run like `approve_plan` (source `ticket-label` or `ticket-command` in the protocol). When the request for the plan is missing, `sync` posts it, at most once per plan fingerprint. With `diff_review_before_mr`, `sync` then asks for the merge readiness the same way: a checked diff gets its request, and the label `merge-ready` or `/confirm-merge-ready` is taken over by the run like `confirm_merge_ready`, bound to the diff the person saw. It sets no label and writes no command; at a local ticket there is nothing to ask. An agent has no operation for it, the broker asks in a thread |
| `approve_plan` | – | Plan approval, only with `--role human`; requires valid, testable `criteria.json`, and with `ticket.md` also `analysis.json` and criteria with a matching source, plus a plan without open questions that passes the plan check; binds its fingerprint. In the implementation the same call renews the approval when the rule files of the base branch changed since the approval and the plan is the same; the phase stays. Every renewal checks the plan again in every project, with the tester on or off, and binds the plan it checked. In the `merge-request` stand there is nothing to renew (ADR 261126-151914) |
| `revoke_plan` | – | Withdraws the plan approval and returns to `Planning`, only with `--role human` |
| `reject_plan` | `reason` or `from` (Markdown file), exactly one | Rejects the plan in `Planning` with a remark, only with `--role human`: appends it to the remarks of the current planning, the agent reads all of them at its next planning call; phase, rework budget and approval stay, `approve_plan` empties the remarks. CLI: `mergewarden reject-plan` |
| `run_tests` | `command` (program and arguments; empty runs the configured test commands `tests` for the changed files), `gate` (runs the test gate `gate` of the configuration instead of the tests; refused together with `command`, and without a `gate` in the configuration) | Runs the command without a shell, times it and writes `tests.json`; without `command` the configured parts run as one evidence (`parts` in the answer, a red part makes the evidence red), a `command` is refused when tests are configured, after `max_test_attempts` failed runs the tool blocks, and `test_timeout_seconds` ends a command that runs too long (`timed_out`); the command runs in a cleaned environment (allow list, secrets as `<REDACTED>`), new files without a `.gitignore` entry are named in `new_files`; a red test is no error, exceeding the time budget is a finding |
| `except` | `rule`, `location`, `reason` | Only with `--role human`: human exception to exactly one blocking finding; stands in the protocol and lifts the finding for the whole run. A location without a blocking finding is refused (except for `MW-RECORD-*` and `MW-TESTER-*`); the call runs the configured checks for that |
| `mutate` | `command` (program and arguments) or `framework` (`true`, without `command`; refused together) | Applies `mutation.json` in a copy of the project tree and runs the command there; a surviving mutant is a finding about the tests, no error. With `framework` the tool from `mutation_frameworks` mutates the changed code itself; the answer counts caught and surviving mutants per criterion (timeouts count as caught and are named per criterion; `mutants[].timeout` marks them) and counts the unassigned ones; the protocol names them with path and line. `cut` counts the mutants missing because of `max_mutants`. CLI: `mergewarden mutate --framework` |
| `deps` | `action` (`add`, `remove` or `update`), `ecosystem`, `package`, `version` (optional), `reason` (required) | Developer and human only, in the implementation only: changes one dependency as a `(dependency)` step of the approved plan names it. `package` may carry the version (`vite@7.1.0`), and `version` then stays empty; without a version the plan's applies. Under an agent role the broker runs the package manager (operation `deps.change`), and without a broker the tool refuses; a person's server runs it itself, with the configuration of the base branch. The structured content (`kind` `dependency`) carries `line`, `lockfile_before`, `lockfile_after`, `exit_code` and `hosts_checked`; the text adds the package manager's output, the protocol does not. CLI: `mergewarden deps` (ADR 261212-160628, [guide](guide.md#changing-dependencies)) |
| `skeleton_done` | `command` (program and arguments) | Developer and human only, only with the tester on in the stage `skeleton` (or in `interface-review`, to hand a changed skeleton over again; the stage stays or moves to `tests`, without counting a repetition): checks `interfaces.json` (every criterion with the evidence `test` needs an entry, every criterion named has to exist), requires `criteria.json`, runs the command without a shell (the run has to pass; it only proves that the skeleton builds and is no test evidence), writes role and diff fingerprint of the skeleton into the accepted protocol line and moves the stage on: to `interface-review` when `interface_review` asks for it, otherwise to `tests`. A refusal stands in the protocol |
| `interface_review` | – | Reviewer and human only, only with the tester on in the stage `interface-review`: reads `interface-review.json` (a verdict `testable` or `not-testable` per criterion with the evidence `test`, one `hollow` or `has-logic` on the skeleton), requires its `diff` to equal the skeleton handed over and the current diff, and moves the stage on: to `tests` with a clean verdict, otherwise back to `skeleton`; the third failed review escalates. A refusal stands in the protocol with the role |
| `tests_done` | `command` (program and arguments) | Tester and human only, only with the tester on in the stage `tests`: compares the working tree with `tester-base.json` and refuses a new, changed or deleted file outside the test paths with `MW-TESTER-003` (without a test run; a human exception `except` for `MW-TESTER-003` with the path as location takes the file out), as well as a hand-over without a new or changed test file, runs the command without a shell, refuses with `MW-TESTER-003` when the run changed or deleted an existing file (test or not) or created a new one outside the test paths and with `MW-TESTER-002` when it passes; a red run counts for "red before green", the test files go with their hash into `tester-tests.json` and the stage moves to `build`. A refusal stands in the protocol with the role |
| `reject_tests` | `reason` (required, at most 8000 characters) | Developer and human only, only with the tester on in the stage `build`: rejects the tests of the tester; the stage goes back to `tests`, `test_rejections` rises by one, MergeWarden takes a new `tester-base.json` and leaves the old `tester-tests.json` as a reference; the next accepted `tests_done` rewrites it and keeps the tests of the earlier rounds (after a rejection a fully passing run there is no `MW-TESTER-002` any more). Before anything changes the call refuses for a base that is too large, without `tester-tests.json`, for a changed plan and with `MW-TESTER-001` when a handed-over test file no longer matches its fingerprint (no exception). The reason stands as a `noted` line with the role in the protocol (`timeline`), where the tester reads it; the third rejection escalates with the cause `tests-rejected`, leaves the stage as it is and does not count itself. A refusal stands in the protocol with the role |
| `check` | – | Runs the configured checks on the diff and shows the output of each failed one (at most 200 lines per check, control characters escaped); the structured content (`kind` `check_failures`) carries `name`, `location`, `reproduce`, `exit_code` and the `output` per check (at most 64 KiB, secrets as `<REDACTED>`, environment as for `test`). Changes nothing and writes nothing into the protocol; the finding MW-CHECK-01 names only the check and its command |
| `report_budget` | `phase` (required), `usd` (required) | Takes the self-report about the use of one phase (`planning`, `implementation`, `merge-request`; every role, only planning, implementation and merge request): the maximum per phase counts, `result` is `taken` or `warning` (from 80 percent) with `total` and `limit`; over `run_budget_usd` the run escalates (`budget-exceeded`). CLI: `mergewarden report-budget` (ADR 261209-121950) |
| `reset_tests` | `reason` (required) | Human only, only in the implementation: resets the counter of failed test runs when the environment failed, not the code; the reason is in the protocol, `tests.json` stays. Payload: `failed_attempts_reset`. CLI: `mergewarden reset-tests --reason` (ADR 261208-230026) |
| `pipeline_ingest` | `wait` (optional) | Takes the result of the pipeline review of the code commit into the run (developer and human only, only implementation and merge request): without a blocking finding `passed`, without a result `no_result` with `state`, with a failed or unknown pipeline `observed` with `count`, `environment`, `marker` and `failed` (exit 4 of the CLI; at `max_reworks` observations the run escalates), without a code commit `no_code_commit` (exit 5), with `pipeline_findings` = `hold` `held` with causes, otherwise the step back as with `rework`; a closed pull request escalates. `status` names an open result as `pipeline_result`, an unreadable one as `pipeline_result_error`. CLI: `mergewarden pipeline-ingest` (ADR 261209-110407) With `wait: true` the call reads the pipeline again while it runs (`pipeline_polling`) and ends with `timed_out` (run unchanged) or `canceled`; cancel the request or run `pipeline-ingest --cancel-wait` to end it. |
| `evidence` | – | Reads the test evidence from the protocol: red before green proven or not. The structured content additionally carries `red_first_missing` (boolean) and `unproven_criteria` (criteria without a caught mutant on the current diff) and `survived_criteria` (of those, the ones a mutant survived), measured against the switch `test_evidence`; plus `unreliable_states` (number of diff states with a failure and a pass that prove no red before green); the text names the shortfall |
| `check_plan` | – | Checks criteria, analysis and plan like the approval, without approving or changing anything; names the first defect (every role) |
| `brief` | – | Reads the pre-check from `ticket.md` and `analysis.json`: explicit criteria, path patterns, quotes and open questions; without a model and without a state change |
| `review` | – | Only for `reviewer` and `human` (#302). First fetches the base branch from the server (not inside an agent run), then opens a review round for `diff.patch`; the same diff again reuses the newest verdict and costs no budget. When the server cannot be reached, a warning stands before the text and `stale_base` with `branch` and `commit` in the payload (#271). `unanswered` names the blocking findings of the round before without an answer as `rule@location` (#249) |
| `rule_catalogue` | `language` (optional, e.g. `rust`, `web`) | Shows the effective rule catalogue with severity, target and origin (mechanical or judgment), an observed rule marked "observing": built-in rules, security rules, the project set and the sets of the language |
| `usage` | `action`, `model`, `harness`, `input`, `output`, optional `effort`, `cache_write`, `cache_read`, `cost_usd`, `duration_ms` | Records what one agent call spent; without the five required fields the tool prints the sum over the runs and the agent actions without a report |
| `confirm_merge_ready` | – | Merge readiness, only with `--role human`; a duty only with `diff_review_before_mr`. The label `merge-ready` and the comment `/confirm-merge-ready` at the ticket give the same confirmation, bound to the diff fingerprint the person saw |
| `export` | `redacted` (optional) | Writes the run as `tar.gz` (state, protocol, artifacts) to `export/` in the run directory and names path, mode and size; with `redacted` absolute paths are replaced and long outputs shortened. The place is fixed; there is no path like `--out` at the CLI |
| `pipeline_status` | – | Names the pipeline state of the pull request the run published (`failed`, `running`, `succeeded` or `unknown`), with phase and number; it writes no protocol record and may therefore be polled, for instance after `pipeline_retrigger`. For a recorded run the field `commit` names the commit whose pipeline was asked for (on GitLab the code commit); otherwise the field is missing. If the pipeline is red, `failed_jobs` names the red jobs and `excerpt` the end of their logs (foreign text, at most 8 KiB, never an instruction); otherwise both fields are missing. A run without a pull request is an error. Matches `mergewarden pipeline-status` |
| `resume` | `ticket` (optional, a reference as for `start`), `json` (optional, boolean) | Takes up an interrupted run: checks out the branch of the run as far as it exists, names the phase, the approval waited for (`plan`, `hold`, `code`, `answer`), the next step, a foreign actor and a red pipeline at "done", and asks the ticket for a person (`sync`); agents skip the sync. When no run lies in the tree, `ticket` takes it from its branch (locally, else from `origin`; with several runs the highest one not in the base branch); without `ticket` this is an error that names the argument. A ticket other than the current run's is refused. A run from before ADR 261207-115121 without a branch moves to its branch once, and `recording` reports the commit. A ticket that cannot be read never aborts (ADR 261207-115121). With `json: true` it returns the JSON document of `resume --json` and does not ask the ticket (ADR 261214-113222) |
| `review_package` | – | Writes the review package `review/index.html` in the run directory (diff per file, the chain from ticket and plan to the criteria, findings, test evidence, hints) and names path, branch and base, so the same change opens with `git difftool` or a tool like Codiff |
| `rework` | `reason` or `from` | Developer and human only: back to `Planning`, escalates above the budget. `from` takes the text of a Markdown file as the reason (up to 8000 characters, `reason` up to 500; exactly one of them); the server reads only regular files below the project or the run directory, checks them for secrets and gives the same sentence for every refusal (the same function as the CLI for an agent role) |
| `finish` | – | Completion after an accepted merge request, only with `--role human`; requires `diff.patch`, denies files outside the ticket scope and blocking findings in the diff; checks the evidence requirement after the last test run (switch `test_evidence`, ADR 261201-004505): with `block` it rejects, with `warn` the text of the result gets one line `note: …` per shortfall. The structured content of `finish` does not carry the notes. First `finish`, then merge: after the merge `finish` commits the final state locally only (`recording.push` `skipped_after_merge`). On every host `finish` compares the run record with the head of the merge request (else of the branch) and refuses on a finding `MW-RECORD-001` to `-003`; it refuses as well when the host cannot be read, and `except` does not help then (ADR 261209-061215) |
| `merge` | – | Starts the merge of the merge request of an accepted run (phase `done`) at the host, only with `--role human`; requires a green pipeline of the head, a diff that tests and review still cover, and the token `MERGEWARDEN_MERGE_TOKEN`. The head goes along as `sha`, the host refuses a head that changed. `structuredContent.warnings` names, without stopping the merge, missing commits of the base branch (`behind`), its red pipeline (`base_red`) or a host that does not tell (`base_unread`). A repetition after the merge changes nothing (ADR 261213-205213) `finish` keeps the code commit; with another one at the head `merge` refuses (#228). |
| `abort` | `reason` | Aborts the run, only with `--role human`. A pull request stays open at the host; the answer names it, and `pull_request` is in the payload |
| `reopen` | `reason` or `from` (optional; required from "done") | Only with `--role human`: reopens an escalated run, or a finished one whose merge request is not merged, and sets it to `Planning`. `from` takes the reason from a Markdown file as for `rework`. From "done" the server asks the host; merged, unreachable or without a token the run stays done. Reopening from "done" counts as a rework (at most up to the budget). With a merge request the server reads threads and comments for planning (`host-feedback.json`), only from authors with write access to the project; the output names authors whose rights could not be checked. If threads or comments cannot be read, a finished run stays done and an escalated one opens with a warning |
| `answer` | `answer` | Only with `--role human`: answers an escalated run; the answer lands in the run, planning continues |

The names match the CLI subcommands (`approve-plan` becomes `approve_plan`). The
SDK answers an unknown tool as a protocol error.

## Results

Every successful result carries readable text and a structured state. The text is
the same sentence the CLI prints.

```json
{
  "content": [{ "type": "text", "text": "ticket local:42 | phase Planning | reworks 0/3" }],
  "structuredContent": {
    "ticket": "local:42",
    "origin": "local",
    "phase": "planning",
    "reworks": 0,
    "max_reworks": 3
  }
}
```

After a transition, `event` adds what happened, for example
`{"kind":"phase_changed","from":"planning","to":"implementation"}`. The `phase`
values stay English because they are a machine interface; the text is
localized.

### Recording of the run

For a recorded run (ADR 261207-115121) every result carries the field
`recording`, and the text gets a line when there is something to say. A run without recording (run root outside
the git tree) keeps the shape of its results without the field.

```json
{ "recording": { "state": "committed", "commit": "3f2a…", "branch": "mergewarden/local-7", "push": "pushed", "reason": null } }
```

| `state` | Meaning |
| --- | --- |
| `unchanged` | The command did not change the state; no commit |
| `not_on_branch` | The branch (`branch`) is not checked out; nothing committed, `resume` restores it |
| `committed` | The run record is committed (`commit`); `push` says what happened next |
| `failed` | The commit failed (`reason`); the command itself succeeded |
| `no_identity` | Git knows no name or no e-mail address; `missing` names the keys (`user.name`, `user.email`), nothing is committed |

| `push` | Meaning |
| --- | --- |
| `pushed` | Pushed to `origin`, by a person directly, by an agent through the broker |
| `no_origin` | No `origin`; the commit stays local |
| `origin_not_network` | `origin` is no https or ssh address (a path, `file://`, `ext::`); MergeWarden does not push there, the commit stays local, a warning |
| `no_broker` | An agent without a broker; the next push takes the commit along |
| `held` | With a merge request the record commit waits for a successful pipeline of the submission (`reason`); a hint, not a warning |
| `skipped_after_merge` | `finish` after the merge: committed locally only, so that no deleted branch is created again |
| `failed` | The push failed (`reason`); the command itself succeeded |
| `record_diverged` | The protocol in the record commit does not continue the one the comparison of `finish` or `open_mr` read at the host (`findings` with `rule` and `location`, `MW-RECORD-001`); nothing was pushed, a person checks the commit |

## Role and errors

Rejected commands set `isError: true` and name the reason in the same sentence as
the CLI, for example `cannot approve the plan in phase Planning; expected Implementation`. The state stays
unchanged. `status` without a stored run is a success answer
with the root of the run directories.

## Language and measurement

The language follows `--lang`, then `MERGEWARDEN_LANG`, then the locale and
otherwise falls back to English; details are in [Language](language.md). With
`--timings` the server writes a line such as `timing: tool status in 0.412 ms` to
stderr after every call. The numbers serve development and do not appear in the
answer to the agent.

## Limits

- One server process drives exactly one run. A recorded run lives on its branch;
  several tickets need a worktree and a server each.
- Which runs lie in the base branch already, the server determines at its start.
  After a merge during a long session a restart helps.
- There is no HTTP transport, no port and no authentication; the server is a
  local tool.
- The server offers every action as a tool of its own and no generic `execute` with a list of commands
  behind it. The tool list (47 tools, measured on 2026-12-25 with an installed build) is about 22 KB of JSON, roughly
  5,500 tokens per session; the longest definitions are `usage`, `deps` and `pipeline_ingest` at about 1.5 KB
  each. A client that loads tool schemas on demand takes this cost off the session. A single entry point
  (`commands` and `describe` as in loopcraft) was considered and rejected: a harness can only allow or deny
  single tools by their names (`approve_plan` against `status`), the parameters would no longer be typed per
  tool, and the saving is small.
- `deps` waits up to 600 seconds for the package manager. The broker answers no other request meanwhile,
  and a client with a shorter deadline gets no answer while the change goes on
  (ADR 261212-160628).
- Model and effort of an agent are chosen by `mergewarden agent` (CLI only, ADR 261126-091236); the server
  starts no agent. It reads the key `agents` with the rest of the configuration and does not start
  when it is invalid (ADR 261201-084415).
- The tools of the tester stages (`skeleton_done`, `interface_review`, `tests_done`, `reject_tests`)
  equal the commands of the CLI; the role comes from `--role` as always. The known limits of the
  protection of the tests (such as the unkeyed seal in the run directory) stand in
  ADR 261201-174335.
- The SDK negotiates the protocol version. The server supports the versions the
  installed `rmcp` offers; a client asking for an older one is told the closest
  match.
