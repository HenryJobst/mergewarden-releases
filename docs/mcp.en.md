# MCP server

> [Deutsch](mcp.md) · **English**

> Status: version 0.1.0, 2026-12-04

`mergewarden-mcp` exposes the same run as the CLI through the
[Model Context Protocol](https://modelcontextprotocol.io/). An agent calls tools
instead of starting subprocesses and interpreting text output. The application
layer is the same; there is no second truth about transitions.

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
| `--rules-dir <DIR>` | `MERGEWARDEN_RULES_DIR` | `.mergewarden` | Directory with `rules.json`, `rules/*.md` and `rules/*.json` |
| `--rule-language <LANG>` | `MERGEWARDEN_RULE_LANGUAGE` | none | Language sets the severity of findings is bound against |
| `--role <analyst\|developer\|reviewer\|tester\|human>` | `MERGEWARDEN_ROLE` | `developer` | Role the server executes commands as; decides the rights |
| `--max-reworks <N>` | – | `3` | Rework budget of new runs |
| `--max-reviews <N>` | – | `3` | Review rounds over new changes; a reuse costs nothing |
| `--max-test-seconds <SECONDS>` | – | none | Time budget of a test run; exceeding it is a finding |
| `--lang <de\|en>` | `MERGEWARDEN_LANG` | locale, otherwise German | Language of every answer |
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
option but a start option.

With an agent role the server reaches the host only through the broker that
serves the run (`mergewarden agent`): `open_mr` and `close` fail without it with
a fixed sentence instead of working with the token from the environment
(ADR 0079).

The former `--actor` flag is replaced and is not carried on as an alias: a call
with `--actor` breaks at the argument parser instead of silently running as
`developer`. The migration replaces `--actor agent` with `--role developer` (or
`analyst`/`reviewer`/`tester`), `--actor human` with `--role human`, and
`MERGEWARDEN_ACTOR` with `MERGEWARDEN_ROLE`; a still-set `MERGEWARDEN_ACTOR`
(even empty) aborts the start. The role still stands in the
protocol field `actor`.

## Tools

| Tool | Argument | Effect |
| --- | --- | --- |
| `start` | `ticket` (reference, e.g. `42`, `local:7`, `gitlab:host/project#42`) | Creates a run and puts it into `Planning` |
| `status` | – | Reports the stored run or a hint |
| `timeline` | – | Prints the protocol of the run as a timeline, oldest record first |
| `metrics` | – | Metrics over all runs of the project: reworks, duration, median, time per phase |
| `audit` | – | Decisions of all runs as an audit: what was decided and how it ended |
| `classes` | – | Rules that came back in more than one run, how they are enforced, and the longest chain per run |
| `drift` | – | Compares every plan approval with today's state: a moved commit and a changed rules digest |
| `init` | `harness` (optional: list of `claude-code`, `opencode`; all without it) | Only a person (`--role human`): creates `.mergewarden/config.json`, the template of the approval rules, the protection of the agent harnesses (`.claude/settings.json`, `opencode.json`; the parameter `harness` names the ones to write, all without it) and the labels at the host; never overwrites an existing file |
| `doctor` | – | Only a person (`--role human`): checks read-only configuration, rules, CI checks missing under `tests`, host, rights of the credential, branch protection, approval setting and labels and names the remedy for each defect; a defect is the content of the answer (`structuredContent.healthy`, `defects`), no failure of the tool |
| `approval_evaluate` | `kind` (optional: `diff` as the pipeline does, the default, or `plan` as a preview only), `judgement` (optional: judgement file of the reviewer for the preview only; an agent role names a file inside the project or the runs directory) | Read-only, for every role: shows whether the change needs an approval (required, not required, judgement missing), the reasons with their source (label, configuration change, critical path, path rule with identifier and at most ten paths, verbal rule) and the conflicts of the rules as `MW-APPROVAL-001` to `003` (not blocking). Rules, `critical_paths` and the label setting come from the base branch, never the working tree; the files come from the diff against it. Only the pipeline checks the label on the merge request. An invalid rules file is an error; with `code_approval: off` nothing is read. CLI: `mergewarden approval-evaluate`. The judgement on verbal rules is written by the project's review job, never by MergeWarden; format and duties are in the [guide](guide.en.md#judgement-of-the-reviewer) (ADR 0089) |
| `open_mr` | – | Developer and human only: creates the branch and the commit, pushes, and opens or updates the pull request. With `diff_review_before_mr` it publishes nothing until a person has confirmed the diff and names what is missing; without the setting it checks the plan approval, review and acceptance itself (ADR 0087) |
| `close` | – | Developer and human only: deletes the branch of a finished run, locally and at the host; the run directory stays |
| `discuss` | – | Opens a discussion thread at the pull request for every blocking finding; a finding that already has one stays untouched; role `reviewer` or `human` |
| `pipeline_retrigger` | `pr` (optional; without it the pull request of the run) | Only a person (`--role human`): restarts the job `approval` of the pipeline when a valid approve of a second person holds for the head, and only that job; without an approve it does nothing and says so. It does not wait; waiting is offered by `mergewarden pipeline retrigger --wait` at the CLI. An agent asks the broker (`pipeline.retry`) |
| `sync` | – | Only a person (`--role human`): asks the ticket for the approval of the plan; a label of an authorized person or `/approve-plan` as the first line of a comment after the request is taken over by the run like `approve_plan` (source `ticket-label` or `ticket-command` in the protocol). When the request for the plan is missing, `sync` posts it, at most once per plan fingerprint. With `diff_review_before_mr`, `sync` then asks for the merge readiness the same way: a checked diff gets its request, and the label `merge-ready` or `/confirm-merge-ready` is taken over by the run like `confirm_merge_ready`, bound to the diff the person saw. It sets no label and writes no command; at a local ticket there is nothing to ask. An agent has no operation for it, the broker asks in a thread |
| `approve_plan` | – | Plan approval, only with `--role human`; requires valid, testable `criteria.json`, and with `ticket.md` also `analyse.json` and criteria with a matching source, plus a plan without open questions that passes the plan check; binds its fingerprint. In the implementation the same call renews the approval when the rule files of the base branch changed since the approval and the plan is the same; the phase stays. Every renewal checks the plan again in every project, with the tester on or off, and binds the plan it checked. In the `merge-request` stand there is nothing to renew (ADR 0088) |
| `revoke_plan` | – | Withdraws the plan approval and returns to `Planning`, only with `--role human` |
| `run_tests` | `command` (program and arguments; empty runs the configured test commands `tests` for the changed files) | Runs the command without a shell, times it and writes `tests.json`; without `command` the configured parts run as one evidence (`parts` in the answer, a red part makes the evidence red), a `command` is refused when tests are configured, after `max_test_attempts` failed runs the tool blocks, and `test_timeout_seconds` ends a command that runs too long (`timed_out`); the command runs in a cleaned environment (allow list, secrets as `<REDACTED>`), new files without a `.gitignore` entry are named in `new_files`; a red test is no error, exceeding the time budget is a finding |
| `except` | `rule`, `location`, `reason` | Only with `--role human`: human exception to exactly one blocking finding; stands in the protocol and lifts the finding at the finish |
| `mutate` | `command` (program and arguments) | Applies `mutation.json` in a copy of the project tree and runs the command there; a surviving mutant is a finding about the tests, no error |
| `skeleton_done` | `command` (program and arguments) | Developer and human only, only with the tester on in the stage `skeleton` (or in `interface-review`, to hand a changed skeleton over again; the stage stays or moves to `tests`, without counting a repetition): checks `interfaces.json` (every criterion with the evidence `test` needs an entry, every criterion named has to exist), requires `criteria.json`, runs the command without a shell (the run has to pass; it only proves that the skeleton builds and is no test evidence), writes role and diff fingerprint of the skeleton into the accepted protocol line and moves the stage on: to `interface-review` when `interface_review` asks for it, otherwise to `tests`. A refusal stands in the protocol |
| `interface_review` | – | Reviewer and human only, only with the tester on in the stage `interface-review`: reads `interface-review.json` (a verdict `testable` or `not-testable` per criterion with the evidence `test`, one `hollow` or `has-logic` on the skeleton), requires its `diff` to equal the skeleton handed over and the current diff, and moves the stage on: to `tests` with a clean verdict, otherwise back to `skeleton`; the third failed review escalates. A refusal stands in the protocol with the role |
| `tests_done` | `command` (program and arguments) | Tester and human only, only with the tester on in the stage `tests`: compares the working tree with `tester-base.json` and refuses a new, changed or deleted file outside the test paths with `MW-TESTER-003` (without a test run; a human exception `except` for `MW-TESTER-003` with the path as location takes the file out), as well as a hand-over without a new or changed test file, runs the command without a shell, refuses with `MW-TESTER-003` when the run changed or deleted an existing file (test or not) or created a new one outside the test paths and with `MW-TESTER-002` when it passes; a red run counts for "red before green", the test files go with their hash into `tester-tests.json` and the stage moves to `build`. A refusal stands in the protocol with the role |
| `reject_tests` | `reason` (required, at most 8000 characters) | Developer and human only, only with the tester on in the stage `build`: rejects the tests of the tester; the stage goes back to `tests`, `test_rejections` rises by one, MergeWarden takes a new `tester-base.json` and leaves the old `tester-tests.json` as a reference; the next accepted `tests_done` rewrites it and keeps the tests of the earlier rounds (after a rejection a fully passing run there is no `MW-TESTER-002` any more). Before anything changes the call refuses for a base that is too large, without `tester-tests.json`, for a changed plan and with `MW-TESTER-001` when a handed-over test file no longer matches its fingerprint (no exception). The reason stands as a `noted` line with the role in the protocol (`timeline`), where the tester reads it; the third rejection escalates with the cause `tests-rejected`, leaves the stage as it is and does not count itself. A refusal stands in the protocol with the role |
| `evidence` | – | Reads the test evidence from the protocol: red before green proven or not. The structured content additionally carries `red_first_missing` (boolean) and `unproven_criteria` (criteria without a caught mutant on the current diff), measured against the switch `test_evidence`; the text names the shortfall |
| `check_plan` | – | Checks criteria, analysis and plan like the approval, without approving or changing anything; names the first defect (every role) |
| `brief` | – | Reads the pre-check from `ticket.md` and `analyse.json`: explicit criteria, path patterns, quotes and open questions; without a model and without a state change |
| `review` | – | Opens a review round for `diff.patch`; the same diff again reuses the newest verdict and costs no budget |
| `rule_catalogue` | `language` (optional, e.g. `rust`, `web`) | Shows the effective rule catalogue with severity, target and origin (mechanical or judgment): built-in rules, security rules, the project set and the sets of the language |
| `usage` | `action`, `model`, `harness`, `input`, `output`, optional `effort`, `cache_write`, `cache_read`, `cost_usd`, `duration_ms` | Records what one agent call spent; without the five required fields the tool prints the sum over the runs and the agent actions without a report |
| `confirm_merge_ready` | – | Merge readiness, only with `--role human`; a duty only with `diff_review_before_mr`. The label `merge-ready` and the comment `/confirm-merge-ready` at the ticket give the same confirmation, bound to the diff fingerprint the person saw |
| `export` | `redacted` (optional) | Writes the run as `tar.gz` (state, protocol, artefacts) to `export/` in the run directory and names path, mode and size; with `redacted` absolute paths are replaced and long outputs shortened. The place is fixed; there is no path like `--out` at the CLI |
| `pipeline_status` | – | Names the pipeline state of the pull request the run published (`failed`, `running`, `succeeded` or `unknown`), with phase and number; it writes no protocol record and may therefore be polled, for instance after `pipeline_retrigger`. A run without a pull request is an error. Matches `mergewarden pipeline-status` |
| `resume` | – | Takes up an interrupted run: checks out the branch of the run as far as it exists, names the phase, the approval waited for (`plan`, `hold`, `code`, `answer`), the next step, a foreign actor and a red pipeline at "done", and asks the ticket for a person (`sync`); agents skip the sync. A ticket that cannot be read never aborts (ADR 0097) |
| `review_package` | – | Writes the review package `review/index.html` in the run directory (diff per file, the chain from ticket and plan to the criteria, findings, test evidence, hints) and names path, branch and base, so the same change opens with `git difftool` or a tool like Codiff |
| `rework` | `reason` or `from` | Developer and human only: back to `Planning`, escalates above the budget. `from` takes the text of a Markdown file as the reason (up to 8000 characters, `reason` up to 500; exactly one of them); the server reads only regular files below the project or the run directory, checks them for secrets and gives the same sentence for every refusal (the same function as the CLI for an agent role) |
| `finish` | – | Completion after an accepted merge request, only with `--role human`; requires `diff.patch`, denies files outside the ticket scope and blocking findings in the diff; checks the evidence requirement after the last test run (switch `test_evidence`, ADR 0099): with `block` it rejects, with `warn` the text of the result gets one line `note: …` per shortfall. The structured content of `finish` does not carry the notes |
| `abort` | `reason` | Aborts the run, only with `--role human` |
| `reopen` | – | Reopens an escalated run, only with `--role human` |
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
localised.

## Role and errors

Rejected commands set `isError: true` and name the reason in the same sentence as
the CLI, for example `cannot approve the plan in phase Planning; expected Implementation`. The state stays
unchanged. `status` without a stored run is a success answer
with the root of the run directories.

## Language and measurement

The language follows `--lang`, then `MERGEWARDEN_LANG`, then the locale and
otherwise falls back to German; details are in [Language](language.en.md). With
`--timings` the server writes a line such as `timing: tool status in 0.412 ms` to
stderr after every call. The numbers serve development and do not appear in the
answer to the agent.

## Limits

- One server process drives exactly one run per run directory. For several
  tickets the client starts several servers with different `--state-file` paths.
- There is no HTTP transport, no port and no authentication; the server is a
  local tool.
- Model and effort of an agent are chosen by `mergewarden agent` (CLI only, ADR 0090); the server
  starts no agent. It reads the key `agents` with the rest of the configuration and does not start
  when it is invalid (ADR 0100).
- The tools of the tester stages (`skeleton_done`, `interface_review`, `tests_done`, `reject_tests`)
  equal the commands of the CLI; the role comes from `--role` as always. The known limits of the
  protection of the tests (such as the unkeyed seal in the run directory) stand in
  ADR 0104.
- The SDK negotiates the protocol version. The server supports the versions the
  installed `rmcp` offers; a client asking for an older one is told the closest
  match.
