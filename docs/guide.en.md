# User handbook

> [Deutsch](guide.md) · **English**

> Status: version 0.1.0, 2026-12-04

MergeWarden drives one work run: a ticket, a plan, approvals, tests, review and
a protocol. The agent works, MergeWarden checks and records what happened. This
page describes the use; the technical documentation is in
arc42, the language choice in
[language](language.en.md), the MCP tools in [MCP server](mcp.en.md).

## Installation

```bash
cargo install --path crates/mergewarden
mergewarden --lang en status
```

A run lives under `.mergewarden/runs/<ticket>/`. `--state-file` or
`MERGEWARDEN_STATE_FILE` moves the root; no other variables are needed while the
defaults fit. `--lang de` and `--lang en` switch the texts, `--role human` is
required for approvals.

A project states its configuration in `.mergewarden/config.json`:

```json
{
  "$schema": "../docs/schema/config.schema.json",
  "base_branch": "main",
  "max_reworks": 3,
  "test_timeout_seconds": 900,
  "max_test_attempts": 5,
  "tests": [
    {"name": "backend", "paths": ["**"], "command": ["cargo", "test"], "always": true},
    {"name": "frontend", "paths": ["frontend/**"], "command": ["npm", "test"], "directory": "frontend"}
  ],
  "checks": [
    {
      "name": "format",
      "paths": ["crates/**", "src/**"],
      "command": ["cargo", "fmt", "--check", "--", "{files}"],
      "directory": "."
    }
  ]
}
```

`base_branch` is the branch the change is compared against (default `main`),
`max_reworks` the rework budget (default 3), `approval_max_age_hours` the
deadline of the plan approval in hours (default 24, `0` means no deadline),
`draft_pull_requests` whether a merge request or pull request is born a draft (default `false`;
GitHub offers drafts in private repositories only on a paid plan, a project there leaves it off). The
file is read from the branch `--base-branch` or `MERGEWARDEN_BASE_BRANCH` names
(default `main`); `--project` or `MERGEWARDEN_PROJECT` names the project
directory (default `.`). Reading checks the file against
the schema; an unknown key or a wrong type is an
error with its location, not a silent default. Without the file in the branch
the defaults apply. When the branch lists it but it cannot be read (a missing or
damaged object, a git that stops while reading, a repository git refuses), that
is an error, not the defaults
(ADR 0092).

`checks` describes checks of your own: `name` (a–z, 0–9, `-`, `_`), `paths` with
path patterns (`*` per directory, `**` across directories), `command` as a list
of program and arguments (`{files}` stands as its own word for the changed files)
and `directory` relative to the project root. They run without a shell; a check
runs only when a pattern matches a changed file, and a failure becomes a
`MW-CHECK-01` finding with the command that repeats it.

`tests` names the test commands of the sub-projects: `name`, `paths`, `command` (program and
arguments, no shell), `directory` relative to the project root and `always` (runs on every
change). `mergewarden test` without a command picks the parts whose pattern matches a changed file
and runs them one after the other; all parts together are one test evidence, and a red part makes it
red. A changed file that no entry is responsible for aborts the call: a sub-project without tests
enters an entry with `["true"]`. MergeWarden reads the commands from the base branch, so a change to
the file in the branch does not change them for this run; a command in the call (`test -- …`) is
refused as soon as `tests` is configured. `test_timeout_seconds` (60 to 7200, default 900) ends a
command that runs too long together with its process group; the result counts as not passed and
spends an attempt. `max_test_attempts` (default 5) blocks `test` after that many failed runs until
`rework` takes the run back to planning
(ADR 0014, addendum 2026-12-01).

### Set up and check a project

```bash
mergewarden --role human init
git add .mergewarden .claude/settings.json opencode.json && git commit -m "mergewarden: set up the project"
mergewarden --role human doctor
```

`init` creates `.mergewarden/config.json` (with `$schema` and the defaults), the template of the approval
rules `.mergewarden/approval-rules.md` and the three labels at the host (`plan-approved`, `merge-ready`,
`approval-required`, or the names the configuration gives). It also writes the protection for every known agent harness: `.claude/settings.json` for Claude Code and
`opencode.json` for OpenCode, both with denials for `WebFetch`/`webfetch`, `WebSearch`/`websearch` and reading
`.env`, `.env.*` and files with `token` or `credential` in the name. `mergewarden init --harness opencode`
(several names with a comma, `claude-code` and `opencode`) writes only the named ones; an unknown or empty name stops
before a file is created (then `git add` only the files `init` names); the rules template has the path rule `APPROVAL-06` for the files that give an
agent tools or rights. Adapt both to your project: the denials are a base, not a seal. `Bash` stays allowed (`cat .env`, `curl`), `.env` is named only for the project root, and the name patterns `token` and `credential` also hide source files such as `token.rs`. The same holds for OpenCode (`bash` stays open), and `grep`, `glob` and `list` are separate permissions that the `read` patterns do not cover: the `grep` tool may still show the content of a `.env`. The last matching rule wins there, `*.env` also hits `production.env` and subpaths, `*.env.*` also denies `.env.example`, so `*: allow` comes before the denials, and an `opencode.jsonc` next to the file is merged by OpenCode itself, `init` does not read it. A file that exists stays untouched (a directory or a dangling symlink in its place is an error; `init` tries every protection and names every failure, even when an obstacle lies at `.claude`), and so does
a label that exists; a second call changes nothing. When the host cannot be asked (no `origin`, no
credential), the files are created anyway, and the output says why the labels are missing. The test
commands stand under `tests` in the configuration (`mergewarden test` without a command); a project
without `tests` hands them over at every `mergewarden test -- <program> <arguments>`. MergeWarden reads configuration and rules from the base
branch; the files must be there before they apply.

`doctor` changes nothing and asks, each answer with the remedy when something is missing:

- Does the configuration load against the schema?
- Do the approval rules and the rules directory load?
- Do plan label and merge label differ?
- Does the CI run checks (`.gitlab-ci.yml`, `.github/workflows/*.yml`) that are missing under `tests`? This is
  a heuristic: `doctor` reads the files line by line (`script:`, `run:`) and knows only known check tools
  (`cargo fmt|clippy|test|nextest`, `npm test` and `npm run lint|format|typecheck`,
  `npx eslint|prettier|tsc`, `eslint`, `prettier`, `ruff`, `flake8`, `mypy`, `pytest`, `go vet|test`,
  `mvn test|verify`, `gradle test|check`). A script that wraps the check, an `include:` and a matrix stay
  unseen; then `doctor` says nothing about them. A test command that is itself a script covers no line of the CI; those lines then stand as a defect.
- Is the host reachable and does it take the credential (`GITHUB_TOKEN`, `GITLAB_TOKEN`, also
  `MERGEWARDEN_GITHUB_TOKEN` and `MERGEWARDEN_GITLAB_TOKEN`)?
- May the credential write (GitHub `push`, GitLab Developer and above)?
- Is the base branch protected?
- Do approvals lapse with new commits?
- Are the three labels at the host?

A question the host does not answer (for instance without the administration right) stands as "not
checked" and is no defect. On a defect `doctor` ends with exit code 1. The credential never appears in the
output. Both commands are the work of a person (`--role human`); the MCP server offers them as `init` and
`doctor` (ADR 0095).

## A run

```bash
mergewarden start 42
mergewarden status
```

Phases: `Planning`, `Implementation`, `MergeRequest`, `Done`, `Escalated`,
`Aborted`. `start` creates the run directory; a second start next to an occupied
run is an error. Rework (`rework`) counts against the budget and escalates once
it is spent; the latest rework reason appears in `run.json`, in `status` during planning,
and as the reason of the accepted `rework` in `log.jsonl` and `timeline`. `reopen` grants exactly one more cycle. `answer` records a human's
answer and continues planning with a fresh counter. An acceptance criterion the
diff neither proves nor refutes escalates with the cause `question` instead of a
rework; the answer names the missing fact. What the run did when stands in
`log.jsonl`, the state in `run.json`; `mergewarden timeline` prints the protocol
as a timeline, `mergewarden metrics` counts the runs of the project: reworks,
duration per phase and median; `mergewarden audit` lists the decisions of all runs
and how they ended; `mergewarden classes` shows the rules that came back in more
than one run, how they are enforced, and the longest chain per run;
`mergewarden drift` compares every plan approval with today's basis;
`mergewarden open-mr` creates the branch and the commit, pushes, and opens or
updates the pull request at GitHub (token from `GITHUB_TOKEN` or
`MERGEWARDEN_GITHUB_TOKEN`); `.mergewarden/` belongs into `.gitignore`, otherwise
the command stops. `mergewarden close` deletes the branch of a finished run,
locally and at the host; the run directory stays as its record.
`mergewarden discuss` opens a discussion thread at the pull
request for every blocking finding (role `reviewer` or `human`); `mergewarden finish` denies the end while a
thread is open or the target branch is unprotected. A GitLab project books the
run's duration as time spent at the end, and a remote ticket carries exactly one
status comment that every phase change rewrites
(ADR 0070).
`mergewarden pipeline prepare --criteria <path>` reads the acceptance criteria
from the prepared revision, not from the working tree, and writes the mechanical
steps of the base branch configuration into `schritte.json`. The CI job runs
them and writes `{"name", "befehl", "rc"}` per step into `pruefschritte.json`;
`pipeline evaluate` turns a failed step, and a step without a result, into a
blocking `MW-CHECK-01` finding (ADR 0061).
`mergewarden export [--redacted] [--out file]` writes the run
as `tar.gz` with state, protocol and artefacts; `--redacted` replaces absolute
paths and shortens long output.

## Artefacts

The agent writes, MergeWarden reads:

| File | Content |
| --- | --- |
| `plan.md` | steps `- S1 (test): …` (classes `test`, `code`, `docs`, `reuse`; with the tester also `interface`), `- Goal:`, `- Question:` |
| `criteria.json` | acceptance criteria with strength and evidence kind |
| `ticket.md` | ticket text, `## Abnahmekriterien`, `## Umfang` |
| `analyse.json` | required with `ticket.md`: coverage and questions |
| `diff.patch` | the change under review; the tool writes it from `git` (see below) |
| `findings.json` | findings of the review |
| `mutation.json` | one mutant that is meant to prove a test |
| `tests.json` | report of the last test run |

## Check beforehand

`mergewarden status` names in planning which files are there (`ticket.md`, `analyse.json`,
`criteria.json`, `plan.md`) and what is missing next. `mergewarden check-plan` runs, for every
role, the same checks as `approve-plan` (plan, criteria, testability, ticket, analysis, plan shape)
and names the first defect with the same message; on success it names criteria, steps and steps
without a criterion. The command changes nothing, writes no protocol and approves nothing: a human
approves with `approve-plan`
(ADR 0083).

MergeWarden writes `diff.patch` itself before `test`, `review`, `finish`, `discuss` or `open-mr`
read it: from the working tree against the base branch, new files included, the directory of the
runs left out. An agent needs no `git` for that, and a file it writes itself is overwritten.
The tool never calls `git add` for it and lets no filter, attribute or configuration of the
checkout run a program or hide content (ADR 0083, item 6). Without a `.git` the file the caller
puts there still applies; in a repository whose base branch does not resolve the command ends
with an error.

## Approvals

```bash
mergewarden --role human approve-plan
mergewarden --role human confirm-merge-ready
mergewarden --role human finish
```

A false alarm can be lifted:

```bash
mergewarden --role human except --rule MW-REVIEW-001 --location src/a.rs:12 --reason "the rule sees a test double"
```

The exception applies word for word to that location, stands in the protocol and
lifts only this finding at the finish.

Approvals are human: `approve-plan`, `revoke-plan`, `confirm-merge-ready`,
`finish`, `reopen`, `answer` reject an agent. `approve-plan` checks criteria, ticket,
analysis and plan and binds the fingerprint of `plan.md`; a change afterwards
voids the approval.

`confirm-merge-ready` is a duty only with the setting `diff_review_before_mr: true`: then
`open-mr` waits until a person confirmed the diff, by command, at the MCP server or at the ticket
with the label `merge-ready` or the comment `/confirm-merge-ready` (ADR 0087). Without the setting
(the default) `open-mr` checks by itself that plan approval, rule evaluation, review and acceptance
match the current diff, and moves the phase on its own.

The approval also records which state of the base branch it applies to, and it
holds for a limited time: after 24 hours `finish` refuses the acceptance, and a
change to the rule files of the base branch makes `confirm-merge-ready` refuse
(ADR 0088). What is compared is the digest of the approval rules,
of `.mergewarden/config.json` and of `rules.json` and the files under `rules/` in the
rules directory (`--rules-dir`, default `.mergewarden`), not the commit: a base branch that moves without a rule change
voids nothing. An expired approval demands a new approval. As long as no git is connected, the run compares
nothing.

MergeWarden resolves the base branch the same way for configuration, rules and this comparison: first
`origin/<branch>`, as the host knows it, then the local branch, and only by the full name
(`refs/remotes/origin/<branch>`, `refs/heads/<branch>`), so a tag of the same name replaces nothing
(ADR 0093). A stale local `main` thus hides
no change any more. MergeWarden fetches nothing from the server: `origin/<branch>` is the state of the
last `git fetch`. When the local branch stands elsewhere than `origin/<branch>`, `sync` warns and names
both commits.

When the rules changed but the plan did not, a person renews the approval without
planning again: with `mergewarden --role human approve-plan` (MCP: `approve_plan`) or
at the ticket (see below). This works in the implementation only; the phase stays, and the
expiry of the approval starts anew. Every renewal checks the plan again as the rules stand now, in
every project, with the tester on or off: a plan that no longer passes the plan check refuses the
renewal. The renewal binds the plan it checked; if `plan.md` changes during the call, a renewal at the
ticket writes nothing and one at the CLI or MCP refuses because the plan is no longer the approved one. In the `merge-request` stand there is nothing to renew: `open-mr`
compares no basis there any more.

## Approvals at the ticket

Whoever reads the plan at the ticket approves it there (ADR 0087).
When a run waits for the plan approval and `plan.md` passes the plan check, MergeWarden posts a comment at
the ticket. Its first line is a marker with the run and the full SHA-256 of the plan; below it stands the
plan, every line quoted (a `<` is written as `&lt;` and a `&` as `&amp;`, an invisible or reordering character as U+FFFD, and every `[` becomes
`\[`, because a link definition `[x]: url` would stay invisible otherwise, also behind a list or quote
mark and over several lines; Markdown links of the plan therefore show at the ticket as plain text, not
clickable, so nothing stays hidden at the ticket), with the
criteria, their steps and the assumptions. When the comment would exceed `max_comment_bytes`, or
`plan_in_comment` is `summary`, a summary with a link to `plan.md` replaces the plan; the marker and the
link stand first and survive any cut. A plan is posted once, a changed plan asks again, and an old marker
(also one with only 16 characters of the hash) never counts for the new plan.

Two ways give the approval:

- the label `plan-approved` (setting `plan_label`), or
- a comment whose first line is exactly `/approve-plan`.

Both count only after the request and only from an authorized person. At GitLab that is a member from
Developer upward according to `members/all`; at GitHub `OWNER`, `MEMBER` or `COLLABORATOR` with write
access according to `collaborators/<login>/permission`. The user MergeWarden itself posts as never counts,
and a marker in a foreign comment is no request. When a label and a command both stand, the later one
wins. A command counts from the time its comment was created (`created_at`); a later edit never makes it
newer. An old comment that someone rewrites into a command after a new request therefore approves nothing
the person never saw; whoever wants to approve writes a new comment. When the plan changes after the request, the approval binds the state
the person saw; a new request follows.

When the rule files change after the plan approval but the plan does not, `sync` posts a renewal request in
the implementation; its marker carries `rules=<digest>` in addition. A label or command from before this
request never renews. After it, `/approve-plan` renews the approval, or the label `plan-approved`, removed and
set again for it: a label still standing from the first approval does not count. When the rules change once
more after that, the answer renews nothing and a new request follows. An old `merge-ready` or
`/confirm-merge-ready` no longer confirms after such a renewal once the renewal request stood at the ticket.
When the renewal came by CLI or MCP before a `sync` posted the request, an old `merge-ready` still confirms.
When the basis cannot be read, `sync` fails with an error; the broker thread asks again at the next beat.

The approval is recognized in two ways:

```bash
mergewarden --role human sync
```

`sync` (MCP: `sync`) asks the ticket once, takes an approval over through the same entry as
`approve-plan` (the log carries `source` `ticket-label` or `ticket-command` and the person) and posts a
missing request. A local ticket has no host; `sync` says so and ends with success. The broker of an agent
run (`mergewarden agent`) asks the ticket in its thread every `approval_polling.interval_seconds`; the
timeout `timeout_minutes` counts only while a request at the ticket waits for a decision, not during the
implementation. When it runs out, the thread says so on stderr, and `sync` goes on asking by hand. An agent
has no operation for it and can neither set a label nor write a command.

### The hold before the merge request

With `diff_review_before_mr: true` a run stays in `implementation` after review and acceptance.
`open-mr` publishes nothing, names what is missing and ends with exit code 3, like every pause at a gate
(ADR 0080); at the MCP server it is a result with `waiting_for`. The person checks the diff (see
the review package) and confirms it with the label `merge-ready` (setting `merge_label`), with a comment
whose first line is `/confirm-merge-ready`, at the CLI or at the MCP server. The request for it carries the
marker `merge-ready-request` with the fingerprint of the diff, the changed files, a summary of findings and
acceptance, and the path `review/index.html` in the run; it appears only when review and acceptance cover
the diff. Every confirmation binds the fingerprint of one diff: at the ticket the one the person saw, at
the CLI and the MCP server the one that stands now. `open-mr` compares the fingerprint with the diff it reads before publishing; when the agent
changes a file afterwards, `open-mr` refuses and publishes nothing. This is not a hard guarantee:
MergeWarden does not check the commit itself against the fingerprint, `git commit` runs hooks and filters
that the agent can place in `.git`, and a narrow window remains between reading the diff and `git add` with the
commit. Hardening stays open: commit with `-c core.hooksPath=/dev/null` and without filters, or check the diff
`base...HEAD` after the commit against the confirmed fingerprint. Then restore the confirmed state or send
the run back with `rework`, and the new diff needs a new confirmation. Without the setting (default)
`open-mr` checks itself and needs no confirmation; even then it publishes only the diff the checks covered.

The settings live in `.mergewarden/config.json`, are read from the base branch and cannot be loosened in an
agent branch:

```json
{
  "diff_review_before_mr": true,
  "ticket_approval": {
    "plan_label": "plan-approved",
    "merge_label": "merge-ready",
    "plan_in_comment": "full",
    "max_comment_bytes": 60000
  },
  "approval_polling": { "enabled": true, "interval_seconds": 60, "timeout_minutes": 60 }
}
```

`plan_in_comment` is `full` (default) or `summary`; `max_comment_bytes` (default 60000, at most 65000,
because GitHub refuses longer comments with 422) is the upper limit of a comment; the polling values apply to the code approval and to the ticket alike.

What does not hold: the flow has so far been tried in one trial run against GitLab. The GitHub side is
checked only against test servers on the own machine, not against the real host. Credentials of a GitHub
App fail at `/user` with 403: MergeWarden then does not know its own user and reads no approval at the
ticket (it closes instead of guessing); that needs the credentials of a person or of a machine account. The log in the run
directory is writable for an agent: a forged line of the role `human` would pass the check of the broker,
as it already does for the plan approval, and so would a forged fingerprint in `run.json`: the broker
checks that the state stands in `merge-request` and carries a confirmed fingerprint, but does not compute
the diff itself; `open-mr` does that with the diff it publishes. A short window remains between reading
that diff and the commit. The broker reads the setting from the `--config-branch` the person names when
starting `mergewarden agent` and hands it to the agent as `MERGEWARDEN_BROKER_HOLD`; `open-mr` at the CLI
and at the MCP server of an agent under the broker goes by it, not by its own `--config-branch`. A broker
started by hand with `mergewarden broker start` hands nothing over: then the agent must name the same
`--config-branch`. The run directory itself is opened by its path when the review package is
written; an open gap is that a link at that spot is not excluded there.

## Review package

```bash
mergewarden review-package
```

`review-package` (MCP: `review_package`) writes `review/index.html` into the run directory: a single HTML
page without script, font or reference to the outside, with the diff per file, the chain from ticket and
plan to the acceptance criteria, the findings per file and line, the test evidence and the hints. Texts
from diff, findings, ticket and plan appear masked, including characters that reorder text. The page is
also written by itself as soon as a run waits at the hold. The command names path and base.

The diff can also be checked with a tool of your own. Until `open-mr` has created the branch
`mergewarden/<run directory>`, the diff lies in the run as `diff.patch` (`git apply --check diff.patch`
checks it against the base state); after that `git difftool <base branch>...mergewarden/<run directory>` or
a tool like Codiff opens the same branch. The comments of the tool go back as rework:

```bash
mergewarden rework --from review-comments.md
```

`rework --from <file>` (MCP: `rework` with `from`) takes the text of a Markdown file as the reason, up to
8000 characters (a reason on the command line stays at 500); a reason and `--from` together, or neither,
is rejected. For an agent role the CLI and the MCP server read the file alike: only as a regular file below
the project or the run directory (links resolved, not followed at the open, no wait for a FIFO), checked
for secrets and with the same sentence for every refusal. A person (`--role human`) reads any file the
person names.
The next developer invocation during planning receives the reason in its start prompt, even when
the project has its own developer prompt; the existing plan is revised against it.

## Code approval

Some changes need the approval of a second person at the merge request: an approve that holds for
exactly the current head, comes after the request of MergeWarden, comes from an authorized person and
not from the author (ADR 0086). The approval is independent
of the draft.

The second person approves at the host with their own account; MergeWarden has no command for it on
purpose, and an agent can give none. Whether a valid approve holds, it learns only indirectly:
`pipeline.retry job=approval` is refused without a valid approve (refusals do not count towards the
limit of restarts but stand in the protocol).

- GitHub: pull request, "Files changed", "Review changes", "Approve", or `gh pr review --approve`.
  `OWNER`, `MEMBER` and `COLLABORATOR` are authorized, and the person must in addition have write
  access: for each person with an approve for the current head (at most once per call) MergeWarden asks
  `GET repos/<repo>/collaborators/<login>/permission` and admits `write`, `maintain` and `admin` (field
  `permission` or `role_name`), because a `COLLABORATOR` may have read access only and a `MEMBER` is
  every member of the organization. The prerequisite is a token that may read permissions (the right to
  read the collaborators of the repository: `Metadata: read` for a fine-grained token, `repo` for a
  classic one); when the call fails (401, 403, 404 or unreadable), the approve does not count. For
  requests it stays with `author_association`. GitHub does not let the author approve their own pull
  request.
- GitLab: merge request, the button "Approve". MergeWarden reads the system note "approved this merge
  request"; members from Developer up are authorized, and an approve counts only once the commit became
  the head of this merge request (the time of the version of the merge request with this head, else of
  the oldest pipeline of this merge request); without either no approve counts.

A new push voids the approve, and the request is posted once more for the new head. When an authorized
person asks for changes, the check refuses until they lift it; every other shortfall (no request, no
approve, an approve for an older head) means waiting.

Three keys in `.mergewarden/config.json` set it. They are read from the base branch, an agent cannot
loosen them in its branch, and the schema checks them:

- `code_approval`: `critical` (default), `always` or `off`. `always` asks for the approve at every
  merge request. `critical` asks for it when a source of the approval obligation hits (see
  [Approval obligation from rules](#approval-obligation-from-rules)): critical paths, a change of the
  configuration, the label, a rule of the rules file, a judgement of the reviewer; likewise when the merge
  request does not come from a branch of a run (`mergewarden/<origin>-<ticket>`; an ad-hoc branch has no
  run), when the acceptance falls away (the criteria of the head are missing) or when a criterion is accepted
  as existing behaviour. `off` drops the duty.
- `approval_polling`: `enabled` (default `true`), `interval_seconds` (default 60) and `timeout_minutes`
  (default 60), each at least 1. It decides whether the broker of an agent run (`mergewarden agent`)
  asks for the approve by itself and then restarts the job `approval` once; it ends with the broker and
  never holds a runner. With `code_approval: off` it does not ask.
- `agent_pipeline_retry`: `enabled` (default `true`), `max_per_head` (default 3) and `jobs` (default
  empty, so every failed job). It bounds what an agent may restart through the broker (`pipeline.retry`)
  in the pipeline of its own merge request: only failed or canceled jobs of the current head, at most
  `max_per_head` times per head. A filled list `{ "name": …, "max": … }` allows only these jobs, each at
  most `max` times. The broker starts the job `approval` only with a valid approve, and when the host
  cannot name the attempts, it refuses.

```json
{
  "code_approval": "critical",
  "approval_polling": { "enabled": true, "interval_seconds": 60, "timeout_minutes": 60 },
  "agent_pipeline_retry": { "enabled": true, "max_per_head": 3, "jobs": [{ "name": "tests", "max": 2 }] },
  "test_evidence": { "red_first": "warn", "mutation": "warn" }
}
```

The fourth key, `test_evidence`, does not belong to the code approval: `red_first` and `mutation`, each
`off`, `warn` (default) or `block`, decide whether `finish` demands the evidence requirement (see
[Checks](#checks)).

The commands of the pipeline (all with `--pr`, at GitHub and at GitLab):

```bash
mergewarden pipeline approval --pr 7
mergewarden pipeline gate --pr 7
mergewarden --role human pipeline retrigger --pr 7 --wait
```

`pipeline approval` is the first stage. It reads the setting and the rules from the base branch and the
touched paths from the diff that `pipeline prepare` stored, posts the request once per head and ends with
success only when no approval is necessary or a valid approve holds; waiting and refusing end with a
failure status and a fixed sentence with the reason. `pipeline gate` stays the final verdict: it reads
the approval as well, posts the request for the head once when the duty exists and no request holds (for
example because only the gate sees the gap) and names the reason when it is required (no run, the
acceptance falls away, the stock is accepted). Without `--pr` `pipeline gate` skips the approval check;
the template must therefore always pass `--pr`. A red pipeline holds `finish`; there is no switch of its own. A merge request that is already merged does not hold `finish`; a branch with neither an open nor a merged merge request does (ADR 0106).

The host starts no pipeline on an approve, so the job `approval` would stay red. `mergewarden pipeline
retrigger` restarts only this job, and only when a valid approve holds for the head; otherwise it does
nothing and says so. The later jobs continue on their own because they depend on it. Without `--pr` the
command takes the pull request of the run; it is a matter for a person (`--role human`, and so is the MCP
tool `pipeline_retrigger`), an agent asks its broker. With `--wait` it asks at the interval of
`approval_polling` until the timeout, also with `enabled: false`; a request for changes ends the waiting
at once. The waiting is local, never on a runner. The command ends with success when it started the job
or there was nothing to start, otherwise with a failure status. At GitHub the token needs the right for
Actions for this; when it is missing, a fixed sentence says so with the status of the host.

Every restart is in the protocol `log.jsonl` of the run as a line `pipeline.retry` with role, job, head,
number of the attempt, source (`agent`, `person`, `polling`) and result (`restarted`, `refused` with a
reason, `not_available`); timeline, audit and metrics show the restarts per job and head. A restart
without a run (for example for a foreign pull request with `--pr`) is not written to a protocol.

### Approval obligation from rules

In mode `critical` the code approval is required when at least one of these sources hits
(ADR 0089). Within one evaluation and across the `update`
calls of the domain the obligation only grows: a later step never lowers it. Every CI job recomputes, though.
A milder judgement on a rerun of the review job, or a label removed between two jobs, can lower the
obligation; the request comment an earlier job posted for the head stays. Every reason names its source.

- Built-in critical paths and `critical_paths` in `.mergewarden/config.json`: a list of patterns (`*` per
  directory, `**` across directories), relative, without a leading `/` and without `..`; default empty. The
  former directory `.workflow/` is no longer a category of its own; whoever wants to protect it lists it here.
- A change of the tool's own configuration: everything under `.mergewarden/` except `runs/`, including the
  rules file and `.mergewarden/pipeline/`.
- The label on the merge request: `approval_label` (default `approval-required`), case-insensitive. Only the
  pipeline sees it, `approval-evaluate` does not.
- The path rules of the rules file, unless explicitly exempted.
- Verbal rules of the rules file, when the judgement of the reviewer reports them as applying.

The rules file is `.mergewarden/approval-rules.md`, read from the base branch, never from the working tree.
MergeWarden does not read the reference path `.workflow/freigabe.md`. A missing file means no rules; an
invalid line with an identifier is an error with its place. Every line has the form
`- <ID> (<features>): <text>`; the features are separated by semicolons inside the parenthesis (the keywords
stay German, as in the reference):

- `Plan`, `Code` (comma-separated): when the rule applies; without either, both.
- `Pfade: <pattern>, …` (paths): the rule hits mechanically as soon as a changed file matches, without a
  judgement.
- `Frei von <ID>: <pattern>, …` (exempt from; instead of `Plan` and `Code`): lifts paths from the named path
  rule. An exemption never applies against built-in paths, `critical_paths`, the label, a configuration
  change, size, budget, a binary file or a judgement.
- A rule without `Pfade` and without `Frei von` is a verbal rule and needs the judgement of the reviewer.

```markdown
- APPROVAL-01 (Plan, Code): Authentifizierung, Sitzungen, Tokens
- APPROVAL-02 (Code; Pfade: db/migrations/**): Datenbank-Migrationen
- APPROVAL-03 (Code; Pfade: src/auth/**): Auth-Code
- EXEMPT-01 (Frei von APPROVAL-03: src/auth/generated/**): erzeugter Code
```

Here APPROVAL-01 is verbal, APPROVAL-02 and APPROVAL-03 are path rules, and EXEMPT-01 exempts generated code from APPROVAL-03 but
not from APPROVAL-02. A rule with `Pfade` gets no judgement; if the reviewer should also judge the auth code, the
file holds a verbal rule of its own without `Pfade` for that.

`mergewarden approval-evaluate [--kind plan|diff] [--judgement <file>]` (MCP: `approval_evaluate`) shows,
read-only, what the change requires: required, not required or judgement missing, with the reasons by source
(path rules with identifier and at most ten paths) and the conflicts. Rules and settings come from the base
branch, the files from the diff. `--kind plan` is a preview for the plan only; the pipeline does not
evaluate the plan, the diff decides. A judgement file counts only for this command; an agent role names only
files in the project or in the run directory. The exit code is 0 when the evaluation worked, also with
conflicts; an error (invalid rules file, unreadable judgement, unknown revision) ends with a failure status.
With `code_approval: off` nothing is read.

MergeWarden reports conflicts itself and without a model, as findings that do not block: `MW-APPROVAL-001`
(rules among themselves: duplicate identifier, same pattern), `MW-APPROVAL-002` (an exemption overlaps a rule
it does not name; the requirement stands) and `MW-APPROVAL-003` (the judgement contradicts the mechanics; the
stricter side stands). When a diff changes the rules file, the gate also checks the new version at the
prepared sha. For that it needs the revision object locally; a shallow checkout without the commit fails
(`GIT_DEPTH: "0"` is enough).

The request comment at the merge request names the reasons, once per head. `pipeline approval` and
`pipeline gate` end with a failure status while the approval is missing or refused; they end with success
when no approval is needed or a valid approve exists. Only the gate (stage Final) reads the judgement: when
it is missing or belongs to another sha, the gate ends without success and names the rules. The job
`approval` (stage BeforeReview) does not read it and knows only the mechanical sources. The gate also ends
without success when there is no prepared sha. A changed binary file raises the
obligation (`MANUAL-REVIEW-01`), because nobody reads its diff.

### Judgement of the reviewer

MergeWarden does not judge verbal rules itself, and it writes no judgement file. The project's review job
writes the judgement before `pipeline gate` runs. The job reads `approval-rules.json`, which
`pipeline prepare` put into the pipeline directory (per rule `id`, `text`, `plan`, `code`, `paths`,
`exempts`, `verbal`), and writes `approval-judgement.json` into the same directory:

```json
{
  "fingerprint": "<the value of pipeline prepare --sha>",
  "rules": [
    { "rule": "APPROVAL-01", "applies": true, "reason": "changes the login" }
  ]
}
```

- `fingerprint` must equal the prepared sha, that is the value `pipeline prepare --sha` received (GitHub: the
  head commit of the pull request; GitLab: `CI_COMMIT_SHA`). A judgement for another sha does not count.
- Every verbal rule needs an entry, `applies` is `true` or `false`. Unknown keys are an error; the file may
  be at most 1 MiB and must not be a link. `reason` is for readers; MergeWarden does not evaluate it.
- The pipeline directory must come from the artifacts of earlier jobs, never from the branch. A file in the
  branch cannot carry the hash of its own commit, and `.mergewarden/pipeline/` in the diff would be a
  configuration change anyway.
- A project with verbal rules and no producer fails the gate in mode `critical` (fail-closed) until it adds a
  review job with this file or removes the verbal rules. Projects with only path rules or no rules notice
  nothing.

The following snippet is only a sketch: the script `./scripts/judge-approval-rules.sh` does not exist, and it
and the stage names are placeholders that the project replaces with its own producer.

```yaml
review:
  stage: quality
  needs: [approval]
  script:
    # reads .mergewarden/pipeline/approval-rules.json and writes
    # .mergewarden/pipeline/approval-judgement.json for the sha of prepare --sha
    - ./scripts/judge-approval-rules.sh
  artifacts:
    paths: [.mergewarden/pipeline]
```

The gate then needs `needs: [approval, review]` so that it receives the artifacts of the review job.

### Pipeline template

The job `approval` belongs in the first stage, before the expensive jobs; these depend on it (`needs` or
a later `stage`). Without an approve it stays red, the later jobs do not run, and the host does not allow
the merge. The excerpt for GitLab CI (`MERGEWARDEN_GITLAB_TOKEN` is a masked variable of the project
with a project access token of the role Developer and the scope `api`; the access `CI_JOB_TOKEN` is not
enough):

```yaml
stages: [approval, quality]

variables:
  GIT_DEPTH: "0"
  MERGEWARDEN_GITLAB_API: $CI_API_V4_URL

approval:
  stage: approval
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
  script:
    # install mergewarden here (`cargo install --path crates/mergewarden`)
    - git diff "$CI_MERGE_REQUEST_DIFF_BASE_SHA...$CI_COMMIT_SHA" > diff.patch
    - mergewarden pipeline prepare --sha "$CI_COMMIT_SHA" --diff diff.patch
    - mergewarden pipeline approval --pr "$CI_MERGE_REQUEST_IID"
  artifacts:
    paths: [.mergewarden/pipeline]

tests:
  stage: quality
  needs: [approval]
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
  script:
    - cargo test

gate:
  stage: quality
  needs: [approval, tests]
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
  script:
    - mergewarden pipeline gate --pr "$CI_MERGE_REQUEST_IID"
```

After the approve the job `approval` has to restart; GitLab does not do that by itself. `mergewarden
--role human pipeline retrigger --pr <number>` does it (by hand or with `--wait`), or, in an agent run,
the polling of the broker. The excerpt for GitHub Actions has two workflows: the one of the pull requests
and one that listens for the review (`pull_request_review`) and restarts the job:

```yaml
# .github/workflows/pipeline.yml
name: pipeline
on: pull_request
permissions:
  contents: read
  pull-requests: write
jobs:
  approval:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4 # pin to a commit SHA in the project
        with: { fetch-depth: 0 }
      # install mergewarden here (`cargo install --path crates/mergewarden`)
      - run: |
          git diff "origin/${{ github.base_ref }}...${{ github.event.pull_request.head.sha }}" > diff.patch
          mergewarden pipeline prepare --sha "${{ github.event.pull_request.head.sha }}" --diff diff.patch
          mergewarden pipeline approval --pr "${{ github.event.pull_request.number }}"
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
  tests:
    needs: approval
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: cargo test

# .github/workflows/approval-retrigger.yml
name: approval-retrigger
on:
  pull_request_review:
    types: [submitted]
permissions:
  contents: read
  pull-requests: read
  actions: write
jobs:
  retrigger:
    if: github.event.review.state == 'approved'
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with: { fetch-depth: 0 }
      # install mergewarden here
      - run: mergewarden --role human pipeline retrigger --pr "${{ github.event.pull_request.number }}"
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

The trigger `pull_request_review` starts a run of its own for every submitted review; the workflow checks
the same approve as the job through `retrigger` and restarts only the job `approval` of the run for the
head. At GitHub the token needs the right `actions: write` for this. The excerpt is a template and not
tried against a runner; it posts the request with `GITHUB_TOKEN`, and whether a request that a bot posts
this way counts is unchecked (risk: at GitHub only a comment of a person with `author_association`
`OWNER`, `MEMBER` or `COLLABORATOR` counts); until a run shows it, use the token of a person with write
access for posting. The installation of `mergewarden`, caches and further jobs (reviewers,
`pipeline evaluate`) belong to the project.

## Marking and secrets

Every text MergeWarden publishes carries, in its first visible line, the notice
that an agent wrote it:

```
> *Created by MergeWarden (AI agent) with claude-sonnet-5.*
```

MergeWarden sets the model name only when it knows it. The source is the
environment variable `MERGEWARDEN_MODEL`; without it the sentence carries no
model part. A guessed model would be worse than a missing one, because findings
are sorted by it (ADR 0071).

```bash
MERGEWARDEN_MODEL=claude-sonnet-5 mergewarden --role human finish
```

Before posting, MergeWarden checks the text for secrets: GitHub tokens
(`ghp_…`, `github_pat_…`), GitLab tokens (`glpat-…`), AWS access keys (`AKIA…`)
and private keys. A hit **prevents** the post; the error names the rule and the
line, never the value. A harmless text with a token-shaped word is therefore
refused and has to be reworded.

## Token for the push

`open-mr` pushes the branch with the token of the host of `origin` when the push goes to
`https://github.com/…` or to the GitLab host of the caller (see "GitLab"). At GitHub the
token is `GITHUB_TOKEN` or `MERGEWARDEN_GITHUB_TOKEN`, at GitLab `GITLAB_TOKEN` or
`MERGEWARDEN_GITLAB_TOKEN`; a token of the other kind is never read. The token stands
neither on the command line nor in the environment of `git` nor in a named file: `git`
asks the binary itself through `GIT_ASKPASS`, and it answers only for the host of
`origin`. If the host refuses the token, MergeWarden reports it with a fixed sentence
without an address (ADR 0072). Without a
token, with an `ssh` address and with any other host MergeWarden pushes as before.

## GitLab

Besides `github.com` MergeWarden serves one GitLab host: `gitlab.com` or a self-hosted
server. The caller names the host, never the repository: the variable
`MERGEWARDEN_GITLAB_API` carries the address of the API, for example
`https://gitlab.example.com/api/v4`; without it the address is
`https://gitlab.com/api/v4`. If the server stands under a subpath, the subpath belongs in
the address (`https://example.org/gitlab/api/v4`). The host of `origin` must equal the host
of the address (case and the port 443 do not count), otherwise MergeWarden says the host is
not served before it reads a token. The project may lie in subgroups
(`group/subgroup/project`). `http` is allowed only for an API on `127.0.0.1`, `[::1]` and
`localhost`; the push always goes over `https`.

The token is `GITLAB_TOKEN` or `MERGEWARDEN_GITLAB_TOKEN` (in this order). Recommended is
a project access token with the role Developer, the scopes `api` and `write_repository`
and an expiry date; the token of a person makes her the author of the merge request and
reaches over her whole account. At the start the broker checks the API next to the git
access (`git ls-remote`): does it answer at the named address, and does the token have at
least the role Developer in the project or its group? Otherwise the start stops with a
fixed sentence, without address and without token.

```bash
export MERGEWARDEN_GITLAB_API=https://gitlab.example.com/api/v4
read -rs GITLAB_TOKEN && export GITLAB_TOKEN
mergewarden agent gitlab:gitlab.example.com/group/project#1 --role developer --non-interactive --time-limit 30 --harness claude-code --budget 2
```

At GitLab the broker serves push, merge request (create, find, update), branch deletion,
pipeline, time, status comment, GitLab tickets as well as comments at the merge request,
discussion threads and the protection of the target branch; `finish` has the same thread and
protection gate there as at GitHub. A thread is a general discussion with no position in the
diff. A merge request of a fork with the same branch name does not count as the one of the run.
The pipeline commands with `--pr` work at GitHub only, except `pipeline approval`, `pipeline gate` and
`pipeline retrigger`, which also work at GitLab (see "Code approval").

With `draft_pull_requests: true` in the configuration a merge request is born a draft (`Draft: `
in the title; at GitHub the field `draft`), and every new state of `open-mr` sets it back to the
draft. The draft is a merge lock at the host: while it stands, the host does not let the request be
merged. Only a person may lift it: `finish` lifts the draft after the gate passed, and
`confirm-merge-ready` does so when the merge request exists already. An agent has neither the
right nor an operation for it. If lifting fails, the run stays finished, a fixed sentence says so,
and the person lifts the draft at the host
(ADR 0085). The code approval by an approve at the
host is independent of this (see "Code approval").

A trial run
against GitLab managed push, merge request and deleting the
branch; deleting it closed the open merge request. The token held `api` and `write_repository`;
whether `api` alone suffices is open (ADR 0082). The
project must ignore the run directory (`.mergewarden/` in `.gitignore` or `.git/info/exclude`);
otherwise `open-mr` stops with "the working tree holds files the run did not write".

## Broker

`mergewarden broker start <ticket>` starts the broker of a task, the one process
meant to hold the token. It checks the run, `origin` and the token variable
before it creates anything, and reports every shortcoming in one line without
token and address. Then it locks the task, writes "Broker is running." and
answers the requests from `broker/requests/` in the run directory until
`broker.stop` arrives. A second broker for the same run fails with one line that
names the process from the lock file as unverified. Which operations exist and
what the documents look like is in ADR 0073
and in the schema `docs/schema/broker.schema.json`.

`mergewarden agent <ticket> --role <role> -- <command…>` starts broker and
agent together: it checks like `broker start`, asks the host with
`git ls-remote` whether it takes the login, and starts the command without
`GITHUB_TOKEN`, `GITLAB_TOKEN`, `GH_TOKEN`, `GIT_ASKPASS`, `SSH_AUTH_SOCK`,
`GIT_CONFIG_*` and the askpass variables in its environment;
`MERGEWARDEN_ROLE` and `MERGEWARDEN_STATE_FILE` are set. When the command ends,
the broker ends and with it the process group of the agent. The role is required
(`--role` or `MERGEWARDEN_ROLE`), for `broker start` too. Allowed are `analyst`,
`developer`, `reviewer` and `tester`; an analyst only reads, a reviewer writes threads and
comments, a tester writes and runs tests, a developer pushes and publishes
(ADR 0078).

An agent role reaches the host only through this broker: `open-mr`, `close` and
`pipeline-status` end without a running broker with a sentence that names
`mergewarden agent`, and threads, branch protection, time and status comment go
through it as well. A person works with `--role human`; without `--role` the
role is `developer`
(ADR 0079).

### Running without a terminal

A script, a cron job or a CI runner starts a run with `--non-interactive`; the exit
code tells what happened:

`mergewarden agent <ticket> --role developer --non-interactive --time-limit 120 -- <command…>`

`--time-limit` is required: whole minutes from 1 to 1440, no default. Without a
limit, with a limit out of bounds and with a limit without `--non-interactive` the
command stops before anything starts. The command of the agent gets no terminal
(`stdin` comes from `/dev/null`); when the time is up it is ended. MergeWarden reads
the outcome from the phase of the run, not from what the agent prints.

| Code | Meaning |
| --- | --- |
| 0 | The run stands at the merge request (or is finished) |
| 1 | Failed: the command ended with an error, even when the run reached the merge request, or the run cannot be read |
| 3 | Paused at a gate: a human has to approve the plan, decide an escalation or confirm the diff at the hold |
| 4 | The limit (time or budget) is used up before the run reached a gate or the merge request |

The 2 stays with the argument check. One line on `stderr` names the outcome, the
phase and how the command ended. The switch approves nothing: approvals stay actions
of a human, and `--role human` stays forbidden for `agent`. Without
`--non-interactive` the exit code of the command applies as before
(ADR 0080).

### Claude Code as the agent

Instead of a command of your own, MergeWarden starts Claude Code itself:

`mergewarden agent <ticket> --role developer --non-interactive --time-limit 120 --harness claude-code --budget 5`

`--harness` replaces the command behind `--` (both together are an error), requires
`--non-interactive` and `--budget` (dollars, greater than 0) and knows only
`claude-code`; the command refuses `opencode`, `pi-dev` and `aider-desk`. Before the
start it checks that `claude` is in the `PATH` and that a login exists
(`CLAUDE_CODE_OAUTH_TOKEN`, `ANTHROPIC_API_KEY` or `~/.claude/.credentials.json`; on
macOS it lives in the keychain and is not checked); if something is missing, one line
names it, without a value, and nothing is created. The call is `claude -p` with
`--permission-mode acceptEdits`, the one allowed tool `Bash(mergewarden:*)` and the budget.
`acceptEdits` lets the agent change files in the working directory (it files the plan and the
change itself) and denies the rest; `--permission-mode dont-ask` denies that too,
`--permission-mode auto` lets Claude Code decide itself. `--model <NAME>` chooses the
model (`--model haiku`), `--effort <LEVEL>` the effort (`low`, `medium`, `high`, `xhigh`, `max`);
without the switches the model category of the role applies (see "Model and effort per role"
below). The directory
of the `mergewarden` binary stands before the `PATH` for the agent, and the start prompt gives
it the task of its role and names tools, working directory and run directory (see "Prompts per
role" below). The result of `claude` goes
unchanged to `stdout`; `stderr` carries the outcome of the run, the cost and the
actions Claude Code was not allowed to take.

The phase of the run still decides the exit code. An error of the call, or a result
that cannot be read, gives 1; a spent budget gives 4, unless the run stands at the
merge request (0) or at a gate (3). If Claude Code has to refuse even one action (a
block), the command ends with 1, even at the merge request; the line on `stderr`
names the actions. A block together with a spent budget gives 1.

**Risks.**

- The mode denies what is not allowed; it does not protect against a text in the
  ticket or the code talking the agent into something that is allowed. With `acceptEdits`
  that includes changing files in the working directory and running file commands of the
  shell there (checked: `echo > file` runs, `curl` and `git` do not). The agent can
  run all `mergewarden` commands of its role.
- `bypassPermissions` is not used and cannot be chosen.
- There is no sandbox and no security profile: the agent runs with the `HOME` of the
  caller, with its files and keychain. The filtered environment only keeps host tokens
  away. Whoever does not want that starts the command in a container or under a user of
  its own (open until 12.4).
- The budget is a limit with overhang: Claude Code stops only after a turn and then
  costs more than stated.
- Trial run with a small model and a tight budget (`mergewarden agent` for analysis and plan,
  implementation, review, merge request and `close`): The agents kept the rules of
  their role. A mixed Bash command (`ls && git …`) was refused every time and cost turns. A run
  with a `criteria.json` without strength stopped, because the prompt leaves existing files
  unchanged; a human replaces it
  (ADR 0081, ADR 0084).

### Model and effort per role

A role names a model category, never a model; a table says which model and which effort stand
behind it. Three categories are built in: `schnell` (`haiku`/`low`), `standard`
(`sonnet`/`medium`) and `gruendlich` (`sonnet`/`high`). Every role uses `standard` as long as the
project says nothing else. A project changes this in the key `agents` of `.mergewarden/config.json`,
read from the base branch:

```json
{
  "agents": {
    "categories": {
      "standard": { "model": "sonnet", "effort": "medium" },
      "gruendlich": { "model": "opus", "effort": "high",
                      "by_harness": { "claude-code": { "model": "claude-opus-5" } } }
    },
    "roles": { "reviewer": "gruendlich" }
  }
}
```

- `categories` replaces the built-in table completely; what is missing there does not exist. Without
  `standard`, `roles` must name all four roles, or the reading of the configuration stops.
- `roles` knows `analyst`, `developer`, `reviewer` and `tester` and names only categories of the table in force;
  another key or an unknown category stops the reading of the configuration.
- `model` is an alias or a fixed ID; only the name is checked: not empty, no leading `-`, no
  whitespace and no control character. The provider can remap an alias. `effort` is `low`, `medium`, `high`, `xhigh` or `max`.
- `by_harness` gives a model name of its own per harness (`claude-code`, `opencode`, `pi-dev`,
  `aider-desk`); without an entry `model` applies.

Precedence: `--model` and `--effort` (each on its own) over the role's category, which comes before
the built-in table. Only the Claude Code adapter turns the choice into `--model` and
`--effort`; a harness that cannot choose refuses instead of dropping the choice. A change under
`.mergewarden/` needs the code approval (`CONFIG-CHANGE`) (ADR 0100). The
agent gets the chosen model as `MERGEWARDEN_MODEL`, and a published text names it.

### Prompts per role

The start prompt depends on the role (`--role analyst|developer|reviewer|tester`) and the language
(`--lang`); it is the task of the role, in the formats and commands of
MergeWarden (ADR 0084):

| Role | Task |
| --- | --- |
| `analyst` | `analyse.json` and `criteria.json` from the ticket; no questions to a human, but `questions` in the analysis |
| `developer` | Plan (`plan.md`), test-first implementation, tests with `mergewarden test`, publishing with `open-mr`; if analysis or criteria are missing, it writes them first; with the tester first the skeleton and `interfaces.json`, ending with `skeleton-done` |
| `reviewer` | Review (`findings.json`, `mergewarden review`) and acceptance (`abnahme.json`), without changing code; in the stage `interface-review` the interface review (`interface-review.json`, `mergewarden interface-review`) |
| `tester` | Tests for the criteria in files of their own, against the skeleton, without changing skeleton or production code; ends with `tests-done` |

All four check their files beforehand (`status`, `check-plan`), stop at the gates and end with a
result report. The examples in the prompts are those of the parser: a test reads them from the
default texts and has the real adapters check them.
After rework, MergeWarden adds the stored reason as quoted text to the developer prompt;
the analyst and reviewer do not receive this addition.

**Prompts per project.** A project replaces the whole default text of a role and language by a
file `<rules-dir>/prompts/<role>.<language>.md`, by default
`.mergewarden/prompts/developer.en.md`. It is read from the base branch (`--config-branch`), never
from the working tree: an agent that writes files under `acceptEdits` does not change the prompt of
later runs with it; its change applies only after the merge. The text may hold the placeholders
`{ticket}`, `{role}`, `{directory}` and `{request}`; the first three are required. An unknown or
missing placeholder, more than 10 KB and a text that is no UTF-8 end the start with one line that
names the file, before a token is read or a process is started. To adapt one, copy a default text
from `crates/mergewarden_adapters/src/harness_claude_code/prompts/` (blocks `head`, `analysis`,
`plan`, `skeleton`, `reviewer`, `interface-review`, `tail` per language) and change it.

## Checks

```bash
mergewarden test
mergewarden test -- cargo test
mergewarden mutate -- cargo test
mergewarden evidence
mergewarden review
mergewarden rules --language rust
```

`test` runs the command (or the configured parts) without a shell and writes `tests.json`; a red test is no
error. The command gets only `PATH`, `HOME`, the locale variables, `TMPDIR`, `TZ`,
`TERM`, `USER`, `LOGNAME`, `SHELL` and the toolchain places `RUSTUP_HOME`, `CARGO_HOME`, `RUSTUP_TOOLCHAIN`; the value of a secret (names like `*_TOKEN`,
from 8 characters on) stands as `<REDACTED>` in the output and the report. If the run
creates files that `.gitignore` does not know, `test` names them as a hint
(`new_files` in `tests.json`). This protects against accidents and is no sandbox. `mutate` applies `mutation.json` in a copy of the tree: if the tests fail
there, the guarantee is proven, otherwise the mutant survived. `evidence` reads
from the protocol whether a test was red before it was green. `review` binds a
round to the diff, `rules` shows the rule catalogue. Blocking findings stop
`finish` only from the acceptance on (milestone 5).

### Evidence requirement

After the last test run, `finish` checks two pieces of evidence, each with its own switch under
`test_evidence` in `.mergewarden/config.json` (see [configuration](#code-approval)):

- `red_first`: A test run failed before the first one passed (over the whole protocol of the run; it
  stays valid across rework).
- `mutation`: Every criterion with the evidence kind `test` and the strength `must` has a caught mutant
  (`mutate`) that belongs to the current diff. If the diff changes afterwards, `mutate` has to run
  again; a line without a fingerprint from an old protocol counts as stale.

With `off` the check does not run. With `warn` (default) `finish` succeeds and names the shortfall as a
hint (once per shortfall and diff in the protocol; `evidence` and the review package always show it).
With `block`, `finish` rejects and names evidence and criteria. A run without a criterion of the
evidence kind `test` has nothing to prove. If `rules.json` switches off the rule `MW-TEST-001` or
`MW-TEST-005`, the matching evidence counts as `off`. `finish` never runs `mutate` itself. Limit:
`pipeline gate` and the job `approval` do not check the evidence, because they do not read the
protocol (ADR 0099).

### Tester

A project can switch on a separate agent in the role `tester` that writes the tests. The key lives in
`.mergewarden/config.json` and is read from the base branch like all others:

```json
{
  "tester": { "mode": "off", "interface_review": "auto" }
}
```

`mode` is `off` (default) or `on`. `interface_review` is `off`, `auto` (default) or `always` and decides
when the reviewer judges the interfaces of the skeleton: `auto` asks for it when the developer designed
the interfaces in full or in part. An unknown value or key stops reading the configuration. The decisions behind it stand in
ADR 0101 (role), ADR 0102 (stages),
ADR 0103 (contract and review) and
ADR 0104 (protection of the tests, with the known limits).

With the tester on, the first plan approval of a run leads into the stage `skeleton` of the phase
`Implementation`; the stages `interface-review`, `tests` and `build` follow. A later approval (after
`rework`, `revoke-plan` or `answer`) keeps the stage the run already has and starts no new skeleton.
Without the tester a run is always in `build`; a run an older version wrote enters its first stage with
its next approval. Outside `Implementation` the stage reads as `build`. With the tester on, `open-mr`
and `confirm-merge-ready` refuse while the run is not in `build`; with the tester off a recorded stage
does not count. `rework` and `reopen` do not change the stage: an unfinished stage stays and is not
skipped, the tests of the tester stay, and a reopened run resumes the stage it escalated in after its
next approval. `reopen` also frees one more attempt
for the repetitions of the interface review and for the rejections of the tests.

| Stage | Role | Ends with | Next stage |
| --- | --- | --- | --- |
| `skeleton` | `developer` | `skeleton-done` | `interface-review` when the review is required, otherwise `tests` |
| `interface-review` | `reviewer` | `interface-review` | `tests` when every criterion is testable and the skeleton is hollow, otherwise back to `skeleton` |
| `interface-review` | `developer` | `skeleton-done` (hands a changed skeleton over again) | `interface-review` when the review is required, otherwise `tests` |
| `tests` | `tester` | `tests-done` | `build` |
| `build` | `developer` | as without the tester | – |

#### Skeleton and interface contract

In the stage `skeleton` the developer creates the skeleton (shells without logic) and writes the
interface contract `interfaces.json` into the run directory:

```json
{
  "source": "plan",
  "interfaces": [
    { "path": "crates/x/src/lib.rs", "name": "parse_rule", "signature": "fn parse_rule(&str) -> Result<Rule, RuleError>", "criteria": ["CRITERION-1"] }
  ]
}
```

`source` is `plan` (every entry comes from a plan step of the class `interface`), `developer` (the
developer designed everything) or `mixed` (the plan names a part). Every entry names the path (relative
to the project, without `..`), the name, the signature and the criteria it helps to prove. An unknown
key, an empty field or a criterion the run does not know is an error; the file may be at most 64 KB.

`mergewarden skeleton-done -- cargo test` (MCP: `skeleton_done`) ends the stage. Only `developer` and
`human` may do that, and only with the tester on in the stage `skeleton` or `interface-review`; with
`mode: off` the command refuses. In `interface-review` it hands a changed skeleton over again (see
below). It checks the contract: every criterion with the evidence `test` needs at least one entry,
otherwise the refusal names every criterion without one. Without `criteria.json` the command refuses,
because there is nothing to measure the contract against. Then MergeWarden runs the test command itself; the run has
to pass, because it shows that the skeleton builds. A failed run is refused with its exit status. The
test run stands in the protocol with the action `skeleton-done` but is no test evidence: it counts
neither for "red before green" nor for the coverage of the diff at finish and publication nor in the
review package, because it only shows that the skeleton builds. The accepted `skeleton-done` line names
the role and the fingerprint of the diff, the fingerprint of the skeleton. Then the run moves to `interface-review` when
`interface_review` asks for it (`always` always, `auto` for `developer` and `mixed`, `off` never),
otherwise straight to `tests`. Every refusal stands in the protocol.

#### Interface review

In the stage `interface-review` a reviewer judges the interfaces before the tester writes the tests. The
reviewer writes the verdict `interface-review.json` into the run directory:

```json
{
  "diff": "<fingerprint of the skeleton, 64 characters>",
  "criteria": [
    { "id": "CRITERION-1", "verdict": "testable", "evidence": "parse_rule takes the text and returns the rule" },
    { "id": "CRITERION-2", "verdict": "not-testable", "evidence": "no interface returns the kind of error" }
  ],
  "skeleton": { "verdict": "hollow", "location": null }
}
```

`criteria` names exactly the criteria with the evidence `test`, each once: `testable` when a test can
prove it through the interfaces, otherwise `not-testable` with `evidence` (required). `skeleton` is
`hollow` (shells without logic) or `has-logic` with `location` (required). A missing or additional
criterion, an unknown key or value is an error; the file may be at most 64 KB. `diff` is the
fingerprint of the skeleton from the accepted `skeleton-done` line in the protocol.

`mergewarden interface-review` (MCP: `interface_review`) records the verdict. Only `reviewer` and
`human` may do that, and only with the tester on in the stage `interface-review`; a refusal for role,
stage or switch reads no file. The verdict holds only for the skeleton as it was handed over and as it
stands: `diff` has to equal the fingerprint of the accepted `skeleton-done` line and the one of the
current diff, otherwise the command refuses; a changed skeleton thus voids the verdict. When every
criterion is `testable` and the skeleton `hollow`, the run moves to `tests`. Otherwise it goes back to
`skeleton`, the developer reworks the skeleton and reports it again with `skeleton-done`. The review may
repeat at most twice this way: the third failed review escalates the run to a human (cause
`interface-review`, the causes name the criteria and `skeleton`). The stage stays; `reopen` frees one
more attempt, and after the next approval the reviewer judges again. If the skeleton changes while the
run stands in `interface-review` (after `reopen` the developer fixes what the review found, say), every
verdict on the old fingerprint is stale; the developer then hands the skeleton over again with
`skeleton-done`. That runs the same checks, records the new fingerprint and keeps the stage (or moves to
`tests` when the review is no longer required); it records no verdict and does not count as a
repetition. The accepted line names the role
and the fingerprint of the skeleton, every refusal stands in the protocol with the role.

#### Tests of the tester

When a run enters the stage `tests` (after `skeleton-done` without a review or after a clean interface
review), MergeWarden records the state of the working tree: every file Git tracks or that is not
ignored, with the fingerprint of its content (`git hash-object`), in `tester-base.json` in the run
directory. Only the run directory does not count; configuration and rules under `.mergewarden/` count
like any other file. There is no size limit per file. A file the process may not read makes the change
fail with its path; a human fixes the read permission. If `tester-base.json` would be larger than 8 MB, the
change to `tests` refuses before the tester begins. The tester writes the tests in files of their own in
a test path: a directory `tests`, `test`, `__tests__` or `spec`, or a name like `test_*`, `*_test.*`,
`*.test.*`, `*.spec.*` or `*Test.java`. Files that build, check or guard the project are never a test
path, even in a test directory and regardless of case: build and manifest files like `build.rs`,
`Cargo.toml`, `Cargo.lock`, `package.json`, `Makefile`, `CMakeLists.txt`, `go.mod`, `pom.xml`,
`build.gradle`, `requirements.txt`, `Dockerfile`, `.gitignore` and `.gitlab-ci.yml` (the full list is
`NEVER_TEST_FILES`) and everything under `.github/`, `.gitlab/`, `.circleci/`, `.buildkite/`, `.cargo/`,
`.husky/`, `.mergewarden/` or `xtask/`. The list excludes what would otherwise look like a test; a build
or CI file it does not name counts as a test in a test path.
If the ticket names a scope (`## Umfang`), it has to include the test paths of the tester, for
example `tests/**`; otherwise `review` and `finish` report every test file as a blocking finding
`SCOPE-01` (ADR 0027).

`mergewarden tests-done -- cargo test` (MCP: `tests_done`) ends the stage. Only `tester` and `human` may
do that, and only with the tester on in the stage `tests`; a refusal for role, stage or switch reads
nothing and runs nothing. The command compares the working tree with `tester-base.json`: if a file
outside the test paths is new, changed or deleted, it refuses with `MW-TESTER-003`, names the files and
runs no test. A test module in a source file counts as a change of the code. If the tester needs such a
change (a test dependency, say), a human takes the file out with an exception; the location is the path,
word for word:

```bash
mergewarden --role human except --rule MW-TESTER-003 --location Cargo.toml --reason "test dependency"
```

If there is no new or changed test file, the command refuses as well, without running tests. Otherwise
MergeWarden runs the test command itself and records the run with the role of the caller and the action
`tests-done` in the protocol. Then it records the tree once more: if the test run changed or deleted an
existing file, test or not, or created a new file outside the test paths, the command refuses with
`MW-TESTER-003` and names the files; otherwise the test command could empty the tests while they run.
The line of the test run stays in the protocol. A human exception for the path (for a formatter that runs
with the tests, say) accepts the change. If the run passes completely, the command refuses with
`MW-TESTER-002`: the skeleton then already holds logic, or the tests prove nothing. Such a green run
counts as no test evidence. If the run fails, it is the red run of "red before green". MergeWarden writes the new and changed test files with the fingerprint the tester
handed them over with (an accepted change with the fingerprint after the run), plus every file the run
newly wrote into a test path (a snapshot, say), to `tester-tests.json`, and the run moves to `build`:

```json
{
  "files": [
    { "path": "tests/parse_rule.rs", "hash": "<fingerprint of the content>" }
  ]
}
```

Only MergeWarden writes both files; a path in them serves only to compare fingerprints. They lie in the
run directory, which the agent can write as well
(ADR 0087, point 9). So MergeWarden seals every write in
the protocol: a line `sealed` names the file and the SHA-256 digest of what it wrote (in `timeline`:
`sealed tester-tests.json (3a7bd3e2360a)`). Every later read compares the file with its newest seal; a
file that was rewritten, removed, never sealed or that does not parse refuses `tests-done` and
`reject-tests` and names the file; `review`, `finish` and the gate before the pull request report it as a
finding of `MW-TESTER-001`. The location names the file, the full digest of the newest seal and the
full digest of the file as it reads now, such as `tester-tests.json@3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b..9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08`
(`unsealed` when nobody sealed the file, `removed` when it is gone). A person decides how the run goes
on: `except --rule MW-TESTER-001 --location <location>` with exactly the location the refusal or the
finding names lifts the seal finding for this content against this seal; the sealed entries of `tester-tests.json` keep counting (for the two commands the exception also has to
come after the newest seal), or `abort` ends the run. The exception holds for that content only: a
further rewrite or a new seal is a new finding, which the old exception does not cover. The
protocol itself lies in the run directory as well;
the seal raises the bar from editing a JSON file to forging the protocol. The accepted line names the role and the fingerprint of the diff,
every refusal stands in the protocol with the role. Limits: MergeWarden does not tell a failed test from a
build that does not compile; both are red. The test command is the agent's: `tests-done -- false` fails
and so counts as "red against the skeleton" and as the red run of "red before green", and
`skeleton-done -- true` "proves" that the skeleton builds. The protocol line does not record the
command, and every run overwrites the test report `tests.json`. A `run-tests` that passes in `skeleton`
or `interface-review` is the first passed run without a red one before it, so "red before green" stays
missing for the rest of the run, also after the red run of `tests-done`
(ADR 0104).

In the stage `build` the developer can reject the tests: `mergewarden reject-tests "reason"` (or
`--reason`; MCP: `reject_tests` with `reason`). Only `developer` and `human` hold the right
`RejectTests`, and only with the tester on in the stage `build`; phase, right, switch and stage are
checked before anything is read or written, and every refusal stands in the protocol with the role. The
reason is required (at most 8000 characters; control characters other than the line feed and the tab are
dropped; a line break in the reason shows in `timeline` as `\n`). The run goes back to the stage `tests`,
`test_rejections` rises by one, and MergeWarden takes the working tree as a new `tester-base.json`. The
command refuses before anything changes if the file would be too large, if the run has no
`tester-tests.json` (nothing to reject), if the plan is no longer the approved one and if a handed-over
test file in the tree no longer matches its fingerprint (`MW-TESTER-001`, the files are in the message,
there is no exception): the developer cannot weaken a protected test and then reject. The old
`tester-tests.json` stays as a reference; the next accepted `tests-done` rewrites it, keeps the tests of the
earlier rounds (with the fingerprint they have now, so the tester can correct a misread test; a file that
is gone drops out) and adds the new and changed ones. After a rejection the implementation is in the tree:
a run that passes completely no longer makes `tests-done` refuse with `MW-TESTER-002`; the command still
needs a new or changed test file. The reason stands as a `noted` line with the role and the action
`reject-tests` in the protocol; the tester reads it with `mergewarden timeline` (MCP: `timeline`), and its
start prompt says so. At most two rejections go back to the stage `tests`: the third escalates the run
with the cause `tests-rejected`, leaves the stage `build` as it is and does not count itself
(`test_rejections` stays at two). `reopen` lowers `test_rejections` by one, so a reopened run may reject
exactly once more.

In the stage `build` the tests of the tester stay protected (`MW-TESTER-001`). The developer may add
tests in new files but may not change a file from `tester-tests.json`. `review`, `finish` and the check
before the pull request hold the working tree against the file: each handed-over test whose fingerprint
changed or that is gone becomes a finding of the rule `MW-TESTER-001` with the path as location. The
finding blocks even when the diff does not name the file (a deleted test leaves no line in it). The way
out of a wrong test is `reject-tests`; if a person agrees to the change, they except it per file:

```bash
mergewarden --role human except --rule MW-TESTER-001 --location tests/parse_rule.rs --reason "agreed with the tester"
```

A project that switches the rule off in `rules.json` (`{"id": "MW-TESTER-001", "enabled": false}`) gets
no finding at `review`, `finish` and the gate; a person sees that switch when deciding the finish. With
the tester off nothing is checked. The refusals of `tests-done` (`MW-TESTER-002`, `MW-TESTER-003`) and of
`reject-tests` (`MW-TESTER-001`) do not follow `rules.json`: the file lies in the checkout the agent
writes, and switching it off there must not let the tests be weakened.

## Limits

- One checkout runs exactly one active run; two run directories under one root
  make the access fail.
- MergeWarden calls no model and no network: the checks are deterministic.
- The mutation copy skips `.git`, `.mergewarden`, `target`, `node_modules`,
  `dist` and `.venv`; the first test run in it builds cold.
- A finding outside the changed files never blocks; the only exception is a changed test of the
  tester (`MW-TESTER-001`).
