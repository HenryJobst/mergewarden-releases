# User handbook

> [Deutsch](guide.de.md) · **English**

> Status: version 0.3.2, 2026-12-30

MergeWarden drives one work run: a ticket, a plan, approvals, tests, review and
a protocol. The agent works, MergeWarden checks and records what happened. This
page describes the use; the technical documentation is in
arc42, the language choice in
[language](language.md), the MCP tools in [MCP server](mcp.md). How a team
works on several tickets at once is described in
Many tickets at once, a recommendation for ADR identifiers
in Naming ADRs.

On this page:

<!-- toc -->
- [Installation](#installation)
  - [Download and install](#download-and-install)
  - [Calling and choosing a run](#calling-and-choosing-a-run)
  - [Configuration](#configuration)
  - [Taking in the pipeline result](#taking-in-the-pipeline-result)
  - [Wait for the pipeline](#wait-for-the-pipeline)
  - [Starting the merge](#starting-the-merge)
  - [Pipeline on the base branch after the merge](#pipeline-on-the-base-branch-after-the-merge)
  - [Report the cost](#report-the-cost)
  - [Set up and check a project](#set-up-and-check-a-project)
  - [Set up the sandbox](#set-up-the-sandbox)
- [A run](#a-run)
- [The run in its branch](#the-run-in-its-branch)
  - [Taking a run up](#taking-a-run-up)
  - [Running a ticket again](#running-a-ticket-again)
  - [Run report for programs](#run-report-for-programs)
  - [Reopening a finished run](#reopening-a-finished-run)
  - [Pipelines on GitLab and GitHub](#pipelines-on-gitlab-and-github)
  - [Comparison with the host](#comparison-with-the-host)
  - [Notes](#notes)
- [Artifacts](#artifacts)
- [Check beforehand](#check-beforehand)
- [Approvals](#approvals)
  - [Exceptions and review findings](#exceptions-and-review-findings)
  - [Plan approval and rejection](#plan-approval-and-rejection)
  - [Confirmation before the merge request](#confirmation-before-the-merge-request)
  - [Expiry and base branch](#expiry-and-base-branch)
  - [Renewing an approval](#renewing-an-approval)
- [Approvals at the ticket](#approvals-at-the-ticket)
  - [The hold before the merge request](#the-hold-before-the-merge-request)
- [Review package](#review-package)
- [Rule draft from a rejection](#rule-draft-from-a-rejection)
- [Code approval](#code-approval)
  - [Approving at the host](#approving-at-the-host)
  - [Settings](#settings)
  - [Pipeline commands](#pipeline-commands)
  - [Approval obligation from rules](#approval-obligation-from-rules)
  - [Judgment of the reviewer](#judgment-of-the-reviewer)
  - [Pipeline template](#pipeline-template)
- [Marking and secrets](#marking-and-secrets)
- [Token for the push](#token-for-the-push)
- [GitLab](#gitlab)
- [Broker](#broker)
  - [Running without a terminal](#running-without-a-terminal)
  - [Claude Code as the agent](#claude-code-as-the-agent)
  - [OpenCode as the agent](#opencode-as-the-agent)
  - [Model and effort per role](#model-and-effort-per-role)
  - [Prompts per role](#prompts-per-role)
  - [Roles in sequence](#roles-in-sequence)
- [Changing dependencies](#changing-dependencies)
  - [Setting up ecosystems](#setting-up-ecosystems)
  - [Plan and command](#plan-and-command)
  - [Monorepos](#monorepos)
  - [What MergeWarden checks](#what-mergewarden-checks)
  - [Error messages](#error-messages)
  - [Limits of dependency changes](#limits-of-dependency-changes)
- [Checks](#checks)
  - [Rule catalogue: base branch or working tree](#rule-catalogue-base-branch-or-working-tree)
  - [Observing new rules](#observing-new-rules)
  - [Findings by cause](#findings-by-cause)
  - [Answering the findings of the round before](#answering-the-findings-of-the-round-before)
  - [Evidence requirement](#evidence-requirement)
  - [Tester](#tester)
- [Converting ADRs to new identifiers](#converting-adrs-to-new-identifiers)
  - [What the command checks first](#what-the-command-checks-first)
  - [What is rewritten](#what-is-rewritten)
  - [What stays](#what-stays)
  - [After the conversion](#after-the-conversion)
- [Limits](#limits)
<!-- /toc -->

## Installation

### Download and install

Take the archive of the latest release for your system from the "Releases" page
of the repository `mergewarden-releases`. It is named
`mergewarden-<version>-<platform>.tar.gz`; the platforms are `linux-x86_64`,
`linux-aarch64` and `macos-aarch64`. Rust or a compiler is not needed.

```bash
# Download the archive, SHA256SUMS and SHA256SUMS.minisig from the release. Check the
# signature first (program minisign), then the checksum, before anything runs
# (macOS: shasum -a 256 --check --ignore-missing)
minisign -Vm SHA256SUMS -P RWRnz6Jm5mu5cS8jeIZNnbgoW608gXDYXl1u9mXqdXFhsYJe6AiwYEAc
sha256sum --check --ignore-missing SHA256SUMS

tar -xzf mergewarden-<version>-<platform>.tar.gz
install -m 755 mergewarden-<version>-<platform>/mergewarden \
  mergewarden-<version>-<platform>/mergewarden-mcp ~/.local/bin/

# ~/.local/bin must be on the PATH; the probe shows it
mergewarden --lang en status
```

The checksums detect a damaged download, but not an attacker who can write to the release. The signature
`SHA256SUMS.minisig` closes that gap: it belongs to a key of MergeWarden that a person keeps, and through
`SHA256SUMS` it covers both programs of every archive. `minisign` reports
`Signature and comment signature verified`; otherwise treat the release as unchecked. The public key is
in the command above, in the `AGENTS` files and in the notes of every release.

### Calling and choosing a run

`mergewarden` is the command line, `mergewarden-mcp` the MCP server. Run the probe
in a project directory; without a run, `status` reports that none is running.

A run lives under `.mergewarden/runs/<ticket>/`. `--state-file` or
`MERGEWARDEN_STATE_FILE` moves the root; no other variables are needed while the
defaults fit. `--lang de` and `--lang en` switch the texts, `--role human` is
required for approvals.

A program that starts mergewarden and has checked where the worktree belongs passes
`--expected-git-dir` (`MERGEWARDEN_EXPECTED_GIT_DIR`): the command stops when the common git directory
of the project or of the runs root differs, or when `GIT_DIR` or `GIT_COMMON_DIR` is set. The check runs
at process start; what is rewritten later goes unnoticed. The agent of `mergewarden agent` inherits the
variable, not the option.

When the directory holds several runs and the branch names none of them,
`--run <run>` (or `MERGEWARDEN_RUN`) chooses one: the name of the run directory
(`gitlab-mergewarden-monitor-3`) or the ticket reference
(`gitlab:group/project#3`, `7`). The choice applies to every command, also to a
run that the base branch already holds. If the directory does not exist, the
message lists the ones there are.

### Configuration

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
  "gate": [
    {"name": "ci", "command": ["cargo", "xtask", "ci"]}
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
`draft_pull_requests` whether a merge request or pull request is created as a draft (default `false`;
GitHub offers drafts in private repositories only on a paid plan, a project there leaves it off). The
file is read from the branch `--base-branch` or `MERGEWARDEN_BASE_BRANCH` names
(default `main`); `--project` or `MERGEWARDEN_PROJECT` names the project
directory (default `.`). Reading checks the file against
the schema; an unknown key or a wrong type is an
error with its location, not a silent default. Without the file in the branch
the defaults apply. When the branch lists it but it cannot be read (a missing or
damaged object, a git that stops while reading, a repository git refuses), that
is an error, not the defaults
(ADR 261129-180806).

#### Section adr

`adr` describes where the ADRs of the project live and how a new one is named: `directory`
(required, relative to the project, not empty, without `..`), `format` (required) and
`last_numbered` (optional, the highest running number given out, read only with `timestamp` and
`date-slug`). `format` is `sequence` for a running number, `timestamp` for date and time in UTC
(`YYMMDD-HHMMSS`) or `date-slug` for date and topic (`YYYY-MM-DD-slug`).
Without the section nothing changes. A run checks only the section, not the ADRs themselves;
[`adr migrate`](#converting-adrs-to-new-identifiers) reads the section too, but from the file in the
working tree, not from the base branch. Older versions
reject a file with `adr`
(ADR 261210-124703).

#### Section file_length

`file_length` sets the limit on the length of a file (rule `MW-CODE-QUALITY-002`): `max_lines` (default 1,500,
at least 1), `exclude` (glob patterns of the paths that are not measured, relative and without `..`) and
`exceptions` (files that may stay above the limit, each with the length it may not grow beyond). The patterns know `*`, `**` and `?` and nothing more. The review checks
only files the diff touches and counts every line; a file that cannot be read (too large or without permission) and a path that the diff does not name as a path are a finding; a finding blocks `finish`. In the own repository
`cargo xtask file-length` enforces the same for all tracked text files, and an entry sinks with its file
(ADR 261212-215247).

#### Own checks: checks

`checks` describes checks of your own: `name` (a–z, 0–9, `-`, `_`), `paths` with
path patterns (`*` per directory, `**` across directories), `command` as a list
of program and arguments (`{files}` stands as its own word for the changed files)
and `directory` relative to the project root. They run without a shell; a check
runs only when a pattern matches a changed file, and a failure becomes a
`MW-CHECK-01` finding with the command that repeats it.
Every `name` occurs once and holds a letter. Its location is `<first file>:<name>` with the path from the project root; `except` for one
check leaves the others standing.

#### Tests and gate: tests, gate

`tests` names the test commands of the sub-projects: `name`, `paths`, `command` (program and
arguments, no shell), `directory` relative to the project root and `always` (runs on every
change). `mergewarden test` without a command picks the parts whose pattern matches a changed file
and runs them one after the other; all parts together are one test evidence, and a red part makes it
red. A changed file that no entry is responsible for aborts the call: a sub-project without tests
adds an entry with `["true"]`. MergeWarden reads the commands from the base branch, so a change to
the file in the branch does not change them for this run; a command in the call (`test -- …`) is
refused as soon as `tests` is configured. `gate` names the test gate, the definition of done of the project (for example `cargo xtask ci`):
`name`, `command` (program and arguments, no shell) and `directory`, without path patterns. It never
runs by itself: `mergewarden test --gate` runs all entries one after the other, without the tests of
`tests`, and counts as one test run with the same attempts. A criterion that names the command in
backticks is proven by a green run for the current diff (see [Checks](#checks)). Without `gate`,
`--gate` refuses; `--gate` together with a command is an error. `gate` is read from the base branch
like `tests`. `test_timeout_seconds` (60 to 7200, default 900) ends a
command that runs too long together with its process group; the result counts as not passed and
spends an attempt. The steps of `checks` and `gate` have the same limit, each for itself; a stopped step has
not passed. `test_environment` (`{"allow": ["JAVA_HOME"], "secrets": ["INTERNAL_KEY"]}`)
extends the environment rules of a test command and of the checks: `allow` names more variables a command
inherits, `secrets` more names whose value never arrives and shows as `<REDACTED>` in the report. The
defaults stay, a name with words like `TOKEN` or `PASSWORD` stays out even in `allow`, and case does not
matter. The key is read from the base branch like `tests`.

#### Mutation tools: mutation_frameworks

`mutation_frameworks` (list) names the mutation tools of the project. An entry has `framework`
(`cargo-mutants`, `stryker` or `pit`), `command` (program and arguments, no shell; placeholders `{diff}`,
`{files}`, `{output}` and `{mutant_timeout}`, the timeout per mutant in whole seconds, rounded up, at least 1;
for `cargo-mutants` e.g. `--timeout {mutant_timeout}`) and `paths` (glob patterns of the files the tool covers). Optional are
`directory` (default `.`), `mutant_timeout_seconds` (20), `total_timeout_seconds` (3600), `max_mutants` (500),
`report` (the report path inside the tree, preset per tool) and `source_roots` (default `["src/main/java"]`,
for PIT). `directory`, `report` and `source_roots` stay inside the project; an unknown tool, an empty
`command`, empty `paths`, `max_mutants` 0 or a timeout of 0 makes loading fail. So does a pattern in `paths` that
can never match (braces such as `*.{ts,tsx}`, a leading `/`, `./` or `!`, a `..`): write one entry per extension.
A typo in a placeholder (`{file}`) is refused as well; arguments with white space and `${name}` are left alone. The key is read from the base
branch like `tests`. The command runs in `directory`; `report`, `source_roots`, the file names of `{files}`
and the paths inside the report are relative to that directory (a changed file outside it does not start the
tool). `{files}` as an argument of its own becomes one argument per file; inside a longer argument
(`--mutate={files}`) the files are joined with commas, and a file name with a comma is then refused. `max_mutants` limits how many mutants of the report
enter the result: the tool tests them all, then the list is cut. Survivors are left out last, because they show gaps in
the tests; among equal outcomes the order of file and line decides. The output and the protocol name how many
mutants are missing. If a criterion loses its caught mutant that way, a higher value helps. The copy of the tree leaves out `.git`, `target`,
`node_modules`, `dist` and `.venv`; a tool that needs packages (Stryker) needs them in the copy
(Issue #136).
Examples for `command`: `["cargo", "mutants", "--in-diff", "{diff}", "--output", "{output}", "--timeout", "{mutant_timeout}"]` for cargo-mutants (report `{output}/mutants.out/outcomes.json`), `["mvn", "test-compile", "org.pitest:pitest-maven:mutationCoverage", "-DtargetClasses=com.example.*", "-DoutputFormats=XML", "-DtimestampedReports=false"]` for PIT
(the report `target/pit-reports/mutations.xml` names class and file; the path comes from `source_roots`; if a changed file also exists with the same path below another root, the run stops, because PIT cannot tell the two apart; give each root an entry of its own then) and
`["npx", "stryker", "run", "--reporters", "json", "--mutate={files}"]` for Stryker (report `reports/mutation/mutation.json`; `--mutate` takes one comma-separated list, hence the form with `=`).

#### Attempts and environment failures

`max_test_attempts` (default 5) blocks `test` after that many failed runs until
`rework` takes the run back to planning
(ADR 261117-115026, addendum 2026-12-01). The red run that `tests-done` of the
tester stage demands and accepts spends no attempt. A command that ends with 126 or 127, or with the
exit code and output pattern of an entry of `environment_failures`
(`[{"exit_code": 1, "pattern": "Cannot find module"}]`), could not run: that is no test result,
MergeWarden writes no `tests.json`, names part, command and cause and counts no attempt. After
`max_test_attempts` such runs in a row `test` locks all the same until a human steps in. When a run
failed on the environment all the same, a person resets the counter with
`mergewarden --role human reset-tests --reason <text>` in the implementation; the reason is in the
protocol (ADR 261208-230026). If the project configures `tests`,
`skeleton-done` and `tests-done` take only one of these commands.

#### Preparing the working tree: setup

Dependencies a fresh working tree does not bring (`node_modules`, a Python virtual environment) are
prepared by `setup`
(`[{"directory": "frontend", "command": ["npm", "ci"], "paths": ["node_modules"]}]`). MergeWarden
runs the steps itself, in list order, without a shell and with an argument vector, before `test`
starts its commands; the agent needs no free `npm` for it. The command comes from the configuration
of the base branch, never from the diff of the run. `directory` (default `.`) is relative to the
project. `paths` names what the step leaves behind, relative to `directory`: when all exist, the step
is met and does not run again; without `paths` it runs on every call. A step that fails or exceeds
`test_timeout_seconds` is an environment failure as above: no `tests.json`, no attempt, and the
message names the command, the exit code and the output. `check` and `mutate` do not prepare yet.


#### Dependencies: dependencies

`dependencies` names the ecosystems whose dependencies `deps` may change after the plan approval; see
[Changing dependencies](#changing-dependencies).

### Taking in the pipeline result

`mergewarden pipeline-ingest` (MCP: `pipeline_ingest`) takes the result of the pipeline review of the code commit
into the run, in the implementation and the merge request, as developer or human. Without a blocking finding
nothing happens. If the pipeline still runs the command says so; if it failed or is unknown and wrote nothing, it
ends with exit code 4. A closed, unmerged pull request escalates the run. With findings the setting
`pipeline_findings` in `.mergewarden/config.json` applies: `rework` (default) sends the run back by itself (only unverifiable criteria as a question, only criteria with at least one unmet one to the implementation, otherwise to the planning), `hold`
keeps the result, `status` names it, and `rework` adds it to the local findings
(ADR 261209-110407). Under the broker the command reports "no result" for now.

Without a result and with a pipeline that no longer runs (failed, unknown or green) the command counts every call at the same code
commit; at `max_reworks` observations the run escalates in its phase (`pipeline-failed`). If a marker of
`pipeline_environment_failures` (list in `.mergewarden/config.json`, default empty) appears in the log excerpt, the
failure counts as an environment failure in a separate series (`pipeline-environment`) and spends no rework; GitLab gives no excerpt so far, so every failure then counts as one of the code. Without a
code commit the command ends with exit code 5. `status` names an unreadable `pipeline-result.json` as a line.

### Wait for the pipeline

`mergewarden pipeline-ingest --wait` reads the pipeline every `interval_seconds` and waits while it runs; after that it
behaves as without the flag. The interval and the time limit are in `pipeline_polling` in `.mergewarden/config.json`
(`interval_seconds`, default 60; `timeout_minutes`, default 60). If the pipeline still runs after the time limit, the
command ends with exit code 6 and does not change the run.

Anybody can end the wait from outside: Ctrl-C or `kill` (the waiting command writes nothing before it ends), or the command
`mergewarden pipeline-ingest --cancel-wait` of the same run. It creates the volatile file `wait.cancel` in the run
directory; the waiting `--wait` sees it within a second, ends with exit code 7 and removes it. The monitor can end a
wait this way too. The state of the pipeline is a line `pipeline.state` (`<commit> <state>`) in the protocol of
the run, written only when it changes. The MCP tool `pipeline_ingest` waits with the parameter `wait`; it also ends when the client cancels the
request (ADR 261213-142617).

### Starting the merge

`mergewarden --role human merge` (MCP: `merge`) has the host merge the merge request of an accepted run (after
`finish`). Only the role `human` may; an agent cannot do it through the broker either. The merge requires a green
pipeline of the head and a diff that tests and review still cover; mergewarden sends the head as `sha`, and a head that
changed is refused. Like `finish` it compares the judged diff with the code at the head of the merge request: whoever
changes something after `open-mr` calls `open-mr` again, otherwise both refuse. `finish`
also keeps the code commit; with another one at the head, for example after a rebase with the same diff, `merge`
refuses. Then `reopen`, `open-mr` and `finish` follow again. For a run accepted earlier `merge` warns that it could
compare nothing. It uses a token of its own per host, apart from the token that reads and publishes:
`MERGEWARDEN_GITHUB_MERGE_TOKEN` goes only to github.com, `MERGEWARDEN_GITLAB_MERGE_TOKEN` only to the GitLab host from
`MERGEWARDEN_GITLAB_API` (gitlab.com without it). The former `MERGEWARDEN_MERGE_TOKEN` is no longer read. The environment
of an agent holds none of them. Whoever uses mergewarden-monitor updates it first, or it passes the new variables on to
every instance. A repetition after the merge changes nothing.
`merge` takes only the merge request of the run (same number) into the base branch. When another one of the branch is open
or merged, it refuses and names it; close a foreign open one or change its target.

Just before the merge, `merge` asks the host about the base branch and warns when the branch lacks newer commits of it or
when its pipeline is red. The warning does not stop the merge; it comes with the result and says what to watch
afterwards. When the host does not answer, for instance because the merge token lacks a right to read, that is said as
well. A pipeline that still runs is no warning. Only the host can prevent a merge without the current state, see
Many tickets at once. With `--wait-main`,
`main-pipeline --wait` follows. Auto-merge is not included (ADR 261213-205213).

### Pipeline on the base branch after the merge

`mergewarden main-pipeline` reads the pipeline of the commit the merge produced on the base branch and keeps its
state as the line `main-pipeline.state` in the protocol (only when it changes). Only the merge request of the run (same
number) into the base branch counts; others of the same branch are ignored. When a person opened it by hand, the newest
merge into the base branch since the start of the run counts. `--wait` waits as
`pipeline-ingest --wait` does (`pipeline_polling`; exit code 6 at the timeout, 7 after a stop), `--cancel-wait` ends a
wait. After the merge the run directory lies in the base branch; the command then needs `--run <directory or
ticket>`. A run counts as done only when this pipeline is green; otherwise `status` says "merged but not done". When
it is red, mergewarden writes `main-pipeline.red` once, adds to the status comment of the ticket and ends with exit
code 8. It never reverts by itself and never starts a new run by itself; a person decides. `start` warns when the base
branch is red (commit and time) and starts anyway (ADR 261213-185726).

### Report the cost

`mergewarden report-budget --phase <phase> --usd <amount>` (MCP: `report_budget`) takes the self-report of an agent
about the usage so far in one phase (`planning`, `implementation`, `merge-request`); the maximum per phase counts. If
the sum is over `run_budget_usd` (default 5.0, in `.mergewarden/config.json`) the run escalates (`budget-exceeded`);
from 80 percent of the limit on the answer carries a warning
(ADR 261209-121950).

### Set up and check a project

```bash
mergewarden --role human init
git add .mergewarden .claude/settings.json opencode.json && git commit -m "mergewarden: set up the project"
mergewarden --role human doctor
```

`init` creates `.mergewarden/config.json` (with `$schema` and the defaults), the template of the approval
rules `.mergewarden/approval-rules.md` and the three labels at the host (`plan-approved`, `merge-ready`,
`approval-required`, or the names the configuration gives). It also writes the protection for every known agent harness: `.claude/settings.json` for Claude Code and
`opencode.json` for OpenCode, both with deny rules for `WebFetch`/`webfetch`, `WebSearch`/`websearch` (`browser` too for OpenCode) and reading
`.env`, `.env.*` and files with `token` or `credential` in the name. `mergewarden init --harness opencode`
(several names with a comma, `claude-code` and `opencode`) writes only the named ones; an unknown or empty name stops
before a file is created (then `git add` only the files `init` names); the rules template has the path rule `APPROVAL-06` for the files that give an
agent tools or rights. Adapt both to your project: the deny rules are a base, not a seal. `mergewarden agent --harness claude-code` does not read `.claude/settings.json` but hands over the same protection itself (ADR 261212-123402); the file applies to Claude Code outside that call. `Bash` stays allowed (`cat .env`, `curl`), `.env` is named only for the project root, and the name patterns `token` and `credential` also hide source files such as `token.rs`. The same holds for OpenCode (`bash` stays open), and `grep`, `glob` and `list` are separate permissions that the `read` patterns do not cover: the `grep` tool may still show the content of a `.env`. The last matching rule wins there, `*.env` also matches `production.env` and subpaths, `*.env.*` also denies `.env.example`, so `*: allow` comes before the deny rules, and an `opencode.jsonc` next to the file is merged by OpenCode itself, `init` does not read it. A file that exists stays untouched (a directory or a dangling symlink in its place is an error; `init` tries every protection and names every failure, even when an obstacle lies at `.claude`), and so does
a label that exists; a second call changes nothing. When the host cannot be asked (no `origin`, no
credential), the files are created anyway, and the output says why the labels are missing. The test
commands stand under `tests` in the configuration (`mergewarden test` without a command); a project
without `tests` hands them over with every `mergewarden test -- <program> <arguments>`. MergeWarden reads configuration and rules from the base
branch; the files must be there before they apply.

`doctor` changes nothing and asks the following, giving the remedy with each answer when something is missing:

- Does the configuration load against the schema?
- Do the approval rules and the rules directory load?
- Do plan label and merge label differ?
- Does the CI run checks (`.gitlab-ci.yml`, `.github/workflows/*.yml`) that are missing under `tests`? This is
  a heuristic: `doctor` reads the files line by line (`script:`, `run:`) and knows only known check tools
  (`cargo fmt|clippy|test|nextest`, `npm test` and `npm run lint|format|typecheck`,
  `npx eslint|prettier|tsc`, `eslint`, `prettier`, `ruff`, `flake8`, `mypy`, `pytest`, `go vet|test`,
  `mvn test|verify`, `gradle test|check`). A script that wraps the check, an `include:` and a matrix stay
  unseen; then `doctor` says nothing about them. A test command that is itself a script covers no line of the CI; those lines are then reported as a defect.
- Is the host reachable and does it accept the credential (`GITHUB_TOKEN`, `GITLAB_TOKEN`, also
  `MERGEWARDEN_GITHUB_TOKEN` and `MERGEWARDEN_GITLAB_TOKEN`)?
- May the credential write (GitHub `push`, GitLab Developer and above)?
- Is the base branch protected?
- Do approvals lapse with new commits?
- Does the host merge only a branch that contains the current state of the base branch? A no is a note, not a defect.
- Do the three labels exist at the host?
- With `sandbox.image` or `sandbox.images` set: can the computer start the [sandbox](sandbox.md), is every image loaded, and is the login for it
  set? If the project names no image and does not switch the sandbox off, that is a note.

A question the host does not answer (for instance without the administration right) is shown as "not
checked" and is not a defect. On a defect `doctor` ends with exit code 1. The credential never appears in the
output. Both commands are the work of a person (`--role human`); the MCP server offers them as `init` and
`doctor` (ADR 261130-140218).

### Set up the sandbox

`mergewarden agent --harness …` starts the agent in the [sandbox](sandbox.md). For that, a person sets up their computer once. This works on Linux with KVM, if your
user may read and write `/dev/kvm`, and on a Mac with an Apple processor. The build needs about 1.2 GB of free space, plus
the space for the finished image. The command exists from version 0.3.0 on.

If the project already has a `sandbox.image` from a registry, call `sandbox-setup --image` with that value and do not
change the configuration; otherwise the sandbox no longer starts for the others. If the name there has no registry, ask
the person who built the image to put it into one, and do not overwrite the line.

If nothing is there yet, build the image. Do that too if you work on the project alone; then use the same `--script` as
before and replace the line:

```bash
mergewarden sandbox-setup
```

It downloads and checks `msb`, builds the image and prints the line for `sandbox.image`. You enter the line in
`.mergewarden/config.json` on the base branch yourself. `--script <file>` installs tools of the project during the build.
`--image <name>@sha256:<checksum>` pulls a finished image from a registry instead.

Then set `CLAUDE_CODE_OAUTH_TOKEN` to the token of `claude setup-token`, or set `ANTHROPIC_API_KEY`. The login of
`claude auth login` does not count in the sandbox. `mergewarden --role human doctor` checks the computer, the image and the
login.

For OpenCode, call `sandbox-setup --harness opencode`, enter the line under `sandbox.images.opencode` and set the key of
the provider ([Sandbox, OpenCode](sandbox.md#opencode)).

An agent that MergeWarden started cannot run `sandbox-setup`. Details, private registries and the way for teams
are under [Sandbox](sandbox.md#setup).

## A run

```bash
mergewarden start 42
mergewarden status
```

A bare number such as `42` is a local ticket, also in a repository with a host origin. Name a host's issue in the host's
form: `github:<owner>/<repo>#42` for GitHub, `gitlab:<host>/<project>#42` for
GitLab. If you give a bare number in a repository with a known host origin, `start` writes a hint
with the matching form to stderr and still starts the local ticket. Without a host origin it stays
quiet.

A ticket of the Clara board in the repository starts with `mergewarden start clara:CLARA-3`
(no project, no host). MergeWarden reads `.clara/tickets/CLARA-3.md` at the base branch,
never in the working tree, takes the title, the text before the first heading and the
acceptance criteria under "Acceptance", "Criteria" or "Acceptance criteria", and refuses a
board with a format version other than 1; `status: done` counts as closed
(ADR 261206-174807).

Phases: `Planning`, `Implementation`, `MergeRequest`, `Done`, `Escalated`,
`Aborted`. `start` creates the run directory; a second start next to an occupied
run is an error. Rework (`rework`) counts against the budget and escalates once
it is spent; the latest rework reason appears in `run.json`, in `status` during planning,
and as the reason of the accepted `rework` in `log.jsonl` and `timeline`. `reopen` grants an escalated run exactly one more cycle and also reopens a finished one that is not merged (see below). `answer` records a human's
answer and continues planning with a fresh counter. An acceptance criterion the
diff neither proves nor refutes escalates with the cause `question` instead of a
rework; the answer names the missing fact. What the run did when stands in
`log.jsonl`, the state in `run.json`; `mergewarden timeline` prints the protocol
as a timeline, `mergewarden metrics` counts the runs of the project: reworks,
duration per phase and median; `mergewarden audit` lists the decisions of all runs
and how they ended; `mergewarden classes` shows the rules that came back in more
than one run, how they are enforced, and the longest chain per run;
`mergewarden drift` compares every plan approval with today's basis;
`mergewarden open-mr` commits the code, pushes, and opens or
updates the pull request at GitHub (token from `GITHUB_TOKEN` or
`MERGEWARDEN_GITHUB_TOKEN`); a file outside the diff that does not belong to the
current run stops the command. Beforehand `mergewarden status` names in the implementation what `open-mr` still
lacks: plan approval, rule evaluation, review and acceptance of the current diff, the approved plan,
unchanged rules of the base branch, blocking findings and, with the hold, the confirmation; each point carries the role that supplies it. If nothing is missing, it says “Ready”. How the branch comes about is described under
[The run in its branch](#the-run-in-its-branch). `mergewarden close` deletes the branch of a finished run,
locally and at the host; the run directory stays as its record. When the merge deleted the branch
already, `close` succeeds all the same and says where it was missing. When the branch is still checked
out, `close` stops and names the command to switch to the base branch. An agent deletes the branch at the host
only once the host reports its merge request as merged and the branch still stands where it was merged; otherwise the broker refuses, and a person closes the
run (ADR 261209-061215). `mergewarden abort` does not
close an open pull request; the output names it, so that you can close it at the host. An aborted run
does not block `mergewarden start`: `start` then opens a new run with the next run number and reads the
ticket anew; the directory of the aborted run stays as it was.
`mergewarden discuss` opens a discussion thread at the pull
request for every blocking finding (role `reviewer` or `human`); `mergewarden finish` refuses to finish while a
thread is open or the target branch is unprotected. A GitLab project books the
run's duration as time spent at the end, and a remote ticket carries exactly one
status comment that every phase change rewrites
(ADR 261119-152933).
`mergewarden pipeline prepare --criteria <path>` reads the acceptance criteria
from the prepared revision, not from the working tree, and writes the mechanical
steps of the base branch configuration into `steps.json`. The CI job runs
them and writes `{"name", "command", "rc"}` per step into `check-steps.json`;
`pipeline evaluate` turns a failed step, and a step without a result, into a
blocking `MW-CHECK-01` finding (ADR 261118-232519).
`mergewarden export [--redacted] [--out file]` writes the run
as `tar.gz` with state, protocol and artifacts; `--redacted` replaces absolute
paths and shortens long output.

## The run in its branch

When the run root (default `.mergewarden/runs`) lies in a git working tree, MergeWarden records the run in git
(ADR 261207-115121). `start` creates the branch
`mergewarden/<run directory>` from the newest state of the base (`origin/<base>`, else `<base>`) and switches to
it. After every command that changes the state, MergeWarden commits the run record there: only files with fixed
names in the run directory such as `run.json`, `log.jsonl`, `plan.md` or `findings.json`. A person pushes the
commit right away, an agent through its broker. An agent without a broker only commits; the next push takes the
commit along. Without `origin` the commit stays local. MergeWarden pushes and fetches over https and ssh only:
an `origin` that is a local path, `file://` or `ext::` would run programs of that repository as you, so the
commit stays local there too and the output warns until `origin` points at an https or ssh address. A failed
commit or push does not abort the command; the output warns.

```bash
mergewarden start 42                 # creates mergewarden/local-42 and commits
mergewarden --role human approve-plan  # commits and pushes the new state
mergewarden open-mr                  # code commit with the paths of the diff, then the merge request
mergewarden --role human finish      # first finish ...
# ... then merge at the host
```

With the run root outside the tree or without git everything stays local as before, and `start` says so in
one line.

**Before the start.** `start` refuses when the branch exists already (locally or at `origin`) and names
`mergewarden resume <ticket>`. It also refuses a tree with changes outside the run root: commit or discard
them, then start again. A working tree has one `HEAD` and so one current run. To work on two tickets at once,
create a worktree of its own for the second (`git worktree add`).

**Current run and evidence.** After the merge the run record lies in `main`. Only the run whose directory does
not lie in the base branch yet is current; all others are evidence that `metrics`, `audit` and `classes` count
along. On `main` after the merge `start` is free again.
The base branch is `origin/<base>`, the local one only without it. Whoever fetches from another remote has an
old state there: `start` then names the run that is in the way and suggests `git fetch origin`. MergeWarden does not read the
local base in addition, or a commit on it could hide a current run.

**First `finish`, then merge.** `finish` commits and pushes the final state `Done` so that it reaches `main`
with the merge. Whoever merges first can still call `finish` (ADR 261201-194503). MergeWarden then commits the final
state locally only, does not push (the branch is merged and maybe deleted) and warns; in `main` the run then
stays in the phase `MergeRequest`. Everything recorded
since the last push is missing there, exceptions included. To add it, a person brings the run directory of the
named commit into the base branch with a merge request of its own.

**`open-mr`.** In a recorded run `open-mr` creates no branch. It requires the run's branch to be checked out
and commits only the paths of the diff, never the run record and never `git add --all`. It commits the
run record before that, in a commit of its own, once the checks let the merge request go. The push takes it
along: what is recorded up to then, exceptions included, reaches the merge request.

### Taking a run up

When the run lies in the tree, `mergewarden resume` restores its branch and reports where it stands. On another
machine or after switching to `main` it does not lie in the tree; then `mergewarden resume <ticket>` takes it
from its branch: the local branch, else a new one without tracking from `origin`. Before that the tree must be
clean outside the run root. Without a ticket and without a run the error names the argument; a ticket other
than the current run's is refused.

```bash
mergewarden resume gitlab:gitlab.example.com/group/project#42
```

**Migration.** A run from before this version usually lies unversioned on `main`. It stays current and works,
but MergeWarden commits nothing while it has no branch, and says so on every change of state.
`mergewarden resume` creates the branch once at the current state (the working tree comes along), commits the
run record and pushes. `open-mr` requires the branch and points to `resume`. Old finished run directories that
lie unversioned under the root count as further runs; archive them with `mergewarden export` and remove them.

### Running a ticket again

When the run record of a ticket lies in the base branch already, `start` runs it again with a run number:
directory and branch get `--<n>` appended, from 2 (`local-7--2`, `mergewarden/local-7--2`). The ticket is still
shown as `local:7`. `resume <ticket>` takes the highest number whose branch exists and whose directory does not
lie in the base branch.

### Run report for programs

`mergewarden status --json` and `mergewarden resume --json` print a JSON document instead of the text, which a
program (the mergewarden-monitor, say) can display without domain knowledge of its own. It holds codes and values
only, no sentence; `--lang` does not change it (ADR 261214-113222). For regular polling use
`status --json`: it only reads and appends nothing to the protocol. The keys are in alphabetical order.

```json
{"format":2,"next_step":"approve-plan","phase":"planning","phases":[{"duration_seconds":0,"phase":"planning","state":"current","waiting_seconds":0},{"duration_seconds":0,"phase":"implementation","state":"upcoming","waiting_seconds":0},{"duration_seconds":0,"phase":"merge-request","state":"upcoming","waiting_seconds":0},{"duration_seconds":0,"phase":"done","state":"upcoming","waiting_seconds":0}],"steps":[{"action":"start","actor":"developer","at":1794936000000,"outcome":{"kind":"accepted","phase":"planning","reason":null}}],"waiting_for":{"actor":"human","kind":"plan","since":1794936000000,"stage":null}}
```

- `format` is the version of the document (2), separate from the run file format; a field that changes its meaning
  raises it, a new field does not.
- `phases` is the chain `planning`, `implementation`, `merge-request`, `done` with `state` `done`, `current` or
  `upcoming`, plus `duration_seconds` and `waiting_seconds` per phase (without the open span of the current phase). An
  escalated or aborted run appends `escalated` or `aborted` as `current`; of the chain the phases up to and
  including the furthest one reached count as `done`, because the run spent time there.
- `steps` are the lines of the log in their order: `at` in Unix milliseconds, `actor` as in the log (`human`,
  `developer`, `reviewer`, `agent` …), `action` (spelled like the command: `approve-plan`, `open-mr`; the same names as `next_step`) and `outcome` with `kind` (`accepted`, `rejected`, `reworked`,
  `reopened`, `noted` …), `phase` and `reason` where present.
- `waiting_for` names `kind` (`plan`, `hold`, `code`, `answer`), `actor` (always `human`), `since` (start of the phase) and `stage` (stage of the implementation: `skeleton`, `interface-review`, `tests`, `build`; else `null`); `null` when the
  run expects nothing. `next_step` is the command that comes next (`approve-plan`, `finish` …), or `null`.
- While the phase `merge-request` has no open merge request yet (for example because the host refused it), `next_step`
  is `open-mr` and `waiting_for` is `null`. After `finish`, `next_step` is `merge` until a `merge` was accepted.
  The report does not ask the host: a merge at the web page stays unknown to it, and `merge` then answers that it is
  merged already. Without a recorded commit (finished after the merge, or without a host) `next_step` stays `null`.
- `reason` is the text a person wrote or, for `rejected`, the stored error message of the program.
- Without a run `status --json` writes `null`. `resume --json` does not ask the ticket but takes the run up like `resume` does (branch, protocol line, commit); notes about that go to stderr (a failed branch restore as a sentence in `--lang`; the MCP server has no second channel and stays silent); the MCP server offers both as
  the parameter `json` of `status` and `resume`; the document is the first text block, a program ignores further blocks (such as the recording of the run in `resume`).
- `hold` reports `waiting_for` also while the agent works in `skeleton`, `interface-review` or `tests`; the person is up only in the stage `build`.

### Reopening a finished run

A person can reopen a run in the phase `Done` as long as its merge request is not merged, for instance when
remarks came in at the host. The reason is required:

```bash
mergewarden --role human reopen --reason "address the review remarks on the merge request"
mergewarden --role human reopen --from remarks.md
```

When the run has a merge request, MergeWarden asks the host first. If it is merged, the run stays done; further
work needs a new run. If the host cannot be reached or the token is missing, it stays done as well, and a
second try with a network is enough. Otherwise the run goes back to planning, keeps branch and merge request,
loses plan approval and confirmed diff and counts one rework, at most up to the budget. With
`draft_pull_requests` the merge request becomes a draft again. `timeline` names the step "done, reopened". An
agent cannot reopen a finished run.

When reopening, MergeWarden also reads the feedback on the merge request: the unresolved threads and the
comments of people since the run entered the phase `MergeRequest`. MergeWarden's own comments stay out, and so
does anything without author or time. Only people who may write to the project count: on GitLab members from
the role Developer up, on GitHub collaborators with `write`, `maintain` or `admin`. MergeWarden asks the host
once per author. If the host cannot tell, that person's feedback is missing, and the output and `status` name
them. The
snapshot goes to `host-feedback.json` in the run directory and is committed with the run record. A text keeps
at most 2,000 characters, an author 100 and a path 400; the file holds at most 50 entries and at most 16 KiB
as a whole. Older entries go first, and the file says how many. If the file is broken or larger, planning
starts without the feedback and warns. If threads or comments of a finished run cannot be read, it stays done. An escalated run opens anyway,
and the output warns that the feedback is missing. The developer gets the feedback in planning after the
reason and the finding groups in the prompt, quoted as data and not as an instruction. `status` names the
count of threads and comments and the first three. The next plan approval removes it from prompt and
`status`. A normal `rework` in the phase `MergeRequest` still lacks it (issue #50); there, what needs doing
belongs in the reason.

### Pipelines on GitLab and GitHub

The expensive pipeline runs once per submission, by the same rules on both hosts:

| When | Record commit | Push | Runs on the host |
| --- | --- | --- | --- |
| before the merge request | ends with `[skip ci]` | after every change of state | nothing |
| `open-mr` | the head carries no marker | once | the full pipeline |
| its pipeline runs, is red or missing | ends with `[record]` | held back | nothing new |
| its pipeline succeeded | ends with `[record]` | after every change of state | the guard job only |

A held commit is no error: the output says what it waits for, and it goes with the next push. After new code the run
record also waits until `open-mr` has submitted it.

After the push `open-mr` asks the host up to five times, three seconds apart, for the pipeline of the head (GitLab creates it
only after a few seconds). If there is none after that, `open-mr` ends with success, names the finding and the way to a new push
(`rework`, the change, `open-mr`); at the MCP server the answer carries `head_pipeline: missing`. When the host cannot tell,
`open-mr` stays silent. Under the broker the broker asks (operation `host.head_pipeline`, right read).

A second `open-mr` with the merge request open and no new code changes nothing at the host: no commit, no empty `submit`
commit, no push, no call to the merge request. It ends with success ("already open"; at the MCP server the answer carries
`already_open: true`) and is in the protocol. That lets a held protocol go out once the pipeline of the submission has
succeeded. New code, for instance after `rework`, goes out as it did the first time (#206).

`finish`, `pipeline-status` and `pipeline retrigger` ask for the pipeline of the submission: the newest commit in the
merge request that holds the newest code and is no record commit. `pipeline-status` names it. When it has no
successful pipeline, `finish` refuses, and it also refuses when its message carries a CI skip marker (`[skip ci]`,
`[ci skip]`, `[no ci]`, `[skip actions]`, `[actions skip]`, `skip-checks: true`). On GitLab only pipelines started by
a push or by the merge request count; merged results pipelines and merge trains count when their trial merge has the
commit as the second of exactly two parents. On GitHub the pipeline is the check runs and commit statuses of the
commit; the access token needs read access to them. A red pipeline shows the red jobs and the cleaned end of the log of the
first three red jobs of GitHub Actions (right `actions: read`). The excerpt ends at the last error line (`##[error]`) of the
log, because GitHub writes only clean-up steps after it, and every job gets the same share of the limit. A log that cannot
be read leaves the excerpt out and does not change the state.

#### The guard job

So that `[record]` does not run everything again, the CI of your project needs a guard job:

```bash
mergewarden pipeline record-only --branch <source branch> --sha <head> --pr <number>
```

It succeeds only when the head is a record commit with `[record]`, only the run record changed since the submission
and its pipeline succeeded.

**GitLab.** The [template](../templates/gitlab/mergewarden.gitlab-ci.yml) ships it as the job `record-only`. In a
pipeline of your own every expensive job gets this rule:

```yaml
rules:
  - if: $CI_COMMIT_TITLE =~ /\[record\]$/
    when: never
  - when: on_success
```

**GitHub.** A job `guard` runs the command; the expensive jobs run unless it agreed explicitly. This matters because
GitHub counts a skipped job as passed.

```yaml
jobs:
  guard:
    runs-on: ubuntu-latest
    outputs:
      record-only: ${{ steps.check.outputs.record-only }}
    steps:
      - uses: actions/checkout@v4
        with:
          ref: ${{ github.event.pull_request.base.ref }}
          fetch-depth: 0
      # Install the MergeWarden release here.
      - id: check
        env:
          GITHUB_TOKEN: ${{ github.token }}
          BRANCH: ${{ github.head_ref }}
          SHA: ${{ github.event.pull_request.head.sha }}
          NUMBER: ${{ github.event.pull_request.number }}
        run: |
          git fetch --quiet origin "$SHA"
          if mergewarden pipeline record-only --branch "$BRANCH" --sha "$SHA" --pr "$NUMBER"; then
            echo "record-only=true" >> "$GITHUB_OUTPUT"
          fi

  tests:
    needs: guard
    if: ${{ !cancelled() && needs.guard.outputs.record-only != 'true' }}
    runs-on: ubuntu-latest
    steps:
      - run: echo "your tests"
```

Without the guard job every `[record]` push runs the full pipeline: more expensive, never falsely green. MergeWarden
no longer needs "Skipped pipelines are considered successful" in GitLab.

### Comparison with the host

Before a recorded run finishes or opens its merge request, MergeWarden checks that the run record was kept
honestly at the host (ADR 261209-061215). It asks the host for
the state of the run: at `open-mr` the head of the branch, at `finish` the head of the merge request (also after
the merge). An agent asks through its broker; without a broker `open-mr` fails. Then MergeWarden reads the
commits of the branch since `start` and checks three rules:

| Rule | What it demands | Location |
| --- | --- | --- |
| `MW-RECORD-001` | The local `log.jsonl` starts byte for byte with the protocol at the host. | `<path of log.jsonl>@<commit at the host>` |
| `MW-RECORD-002` | A commit that changes the run record changes nothing else. A code commit that only appends lines to `log.jsonl` is allowed. | the commit id |
| `MW-RECORD-003` | `log.jsonl` only grows: no line is changed or deleted, and the file does not disappear. | `<path of log.jsonl>@<commit>` |

**When.** `finish` checks on every host. `open-mr` checks in the pass that opens the merge request, on GitLab and
every host but GitHub. On GitHub record commits stay local until `open-mr`, so only `finish` checks there.
Without an `origin` over https or ssh, and for a run that does not live in a branch, MergeWarden checks nothing.

**What is not a finding.** Local commits that are not at the host yet, such as after a failed push. A line of a
refused command or of `except` that the agent takes into its code commit with `git add -A`. A history a person
rearranged at the host (rebase button, a commit in the web editor), as long as the protocol only grows.

**`MW-RECORD-001` mostly means: the clone is behind.** When the local `log.jsonl` lacks lines that stand at the
host, the usual cause is a clone that is behind the host, for instance because another checkout pushed. Fetch
the branch and take over its state, then repeat the command. Only when that does not help was a pushed line
changed or deleted. When the host holds no plain file under the name of `log.jsonl` (a link, an executable
file, a directory), that is a finding `MW-RECORD-001` as well.

**After the comparison the commit counts.** The comparison reads `log.jsonl` from the working tree. Before
`finish` or `open-mr` pushes the record commit, MergeWarden checks that the protocol in that commit still
continues the one at the host. When another process changed the file in between, the commit stays local and
the warning names the findings; a person checks the commit and pushes the branch themselves if it is fine.

**Lifting a finding.** The refusal names rule, location and the matching command for each finding. A person
checks the deviation and, if it is fine, lifts it with a reason:

```bash
mergewarden --role human except --rule MW-RECORD-002 --location 0123456789abcdef0123456789abcdef01234567 --reason "record file renamed by the update"
```

The location must match word for word, so the commit id in full length, as the message names it. A typical cause is
an update of MergeWarden in the middle of a run that renames files of the run record.

**Not a finding but an error.** When the host cannot be reached or its answer cannot be read, the command refuses;
`except` does not help here, a new attempt does. The comparison also stops when a commit that came into the
branch only through a merge commit changes the run directory, for instance because a person merged the branch
from the host into the local one. Then the only way is to tidy the history of the branch (rebase instead of
merge). If it comes from an earlier, deleted run of the same name in the base, only a new run directory
helps, for instance under another run root (`--state-file`); it too must lie inside the git working tree,
otherwise the run does not live in the branch and MergeWarden compares nothing. A shallow clone lacks the history; the message names `git fetch --unshallow`. On GitHub `finish` needs a
token for this; on GitLab without a token `finish` checks against the head of the branch and, once that is
deleted, only the local commits.

**Switching off.** A project can switch the rules off in `rules.json` like every built-in rule. We advise
against it: an agent could then rewrite the protocol without anyone noticing.

**Limits.** The comparison does not detect invented lines appended to `log.jsonl`, a forged `except` line
included; that is issue #48. Nor does it detect a change of `run.json` or `plan.md` in a pure record commit. On Windows,
`core.autocrlf=true` without an attribute for the line ending can make `git switch` put a `log.jsonl` with CRLF
into the working tree while the commit at the host holds LF; that gives a false finding `MW-RECORD-001`. This is
an open point of the Windows support.

### Notes

- **Public repositories:** ticket text, plan, protocol and costs become part of the repository and lie in
  `main` after the merge. In a public repository they are public.
- **Name and e-mail address:** a record commit needs both. MergeWarden reads them from
  `GIT_AUTHOR_*`/`GIT_COMMITTER_*`, the checkout or the global git configuration. When one is missing, it
  commits nothing and warns; the next command that changes the state makes up the missing commit:

  ```bash
  git config --global user.name "First Last"
  git config --global user.email "name@example.com"
  ```

- **Signature:** record commits run without hooks and without the global git configuration. Signing that the
  checkout configures itself applies; signing configured only globally does not. Unsigned record commits are fine, for
  instance when the agent lacks the key.
- **Push:** without a token MergeWarden pushes for a person with their global git configuration
  (`~/.gitconfig`, `~/.config/git/config`): ssh command, credential helpers and `insteadOf` from there, plus
  `GIT_SSH_COMMAND` and the ssh agent. Hooks, `pushurl` and credentials from `.git/config` of the checkout do
  not apply to it, because the agent can write them. So a `pre-push` hook of the team does not run here.
- **Push URLs of the broker:** If `origin` has several push URLs (a mirror, say), the broker picks for a ticket
  of GitLab or GitHub the URL whose host fits the origin of the ticket, not the first one. If none fits, the
  start ends with a message that names all push URLs without credentials and the origin it expected. If the
  token is missing, the message names the host and the address it comes from.
- **`.gitignore`:** `.mergewarden/` may stay in `.gitignore`, and that is recommended. The rule keeps volatile
  files such as `broker/`, locks and `diff.patch` out of `git status`; MergeWarden commits the run record anyway.
- **The agent's code:** the agent may commit on the same branch itself; its commits belong to the diff.
  MergeWarden never takes one of its files into a record commit. If a commit of the agent changes the run
  record by more than an append to `log.jsonl`, that is a finding `MW-RECORD-002` (see above). Any other file in the run directory counts like
  code in every check.

## Artifacts

The agent writes, MergeWarden reads:

| File | Content |
| --- | --- |
| `plan.md` | steps `- S1 (test): …` (classes `test`, `code`, `docs`, `reuse`, `dependency`; with the tester also `interface`), `- Goal:`, `- Question:` |
| `criteria.json` | acceptance criteria with strength and evidence kind |
| `ticket.md` | ticket text, `## Abnahmekriterien`, `## Umfang` |
| `analysis.json` | required with `ticket.md`: coverage and questions |
| `diff.patch` | the change under review; the tool writes it from `git` (see below) |
| `findings.json` | findings of the review |
| `mutation.json` | one mutant that is meant to prove a test |
| `tests.json` | report of the last test run |

## Check beforehand

`mergewarden status` names in planning which files are there (`ticket.md`, `analysis.json`,
`criteria.json`, `plan.md`) and what is missing next. `mergewarden check-plan` runs, for every
role, the same checks as `approve-plan` (plan, criteria, testability, ticket, analysis, plan shape)
and names the first defect with the same message; on success it names criteria, steps and steps
without a criterion. The command changes nothing, writes no protocol and approves nothing: a human
approves with `approve-plan`
(ADR 261124-174444).

MergeWarden writes `diff.patch` itself before `test`, `review`, `finish`, `discuss` or `open-mr`
read it: from the working tree against the base branch, new files included, the directory of the
runs left out. An agent needs no `git` for that, and a file it writes itself is overwritten.
The tool never calls `git add` for it and lets no filter, attribute or configuration of the
checkout run a program or hide content (ADR 261124-174444, item 6). Without a `.git` the file the caller
puts there still applies; in a repository whose base branch does not resolve the command ends
with an error.

## Approvals

```bash
mergewarden --role human approve-plan
mergewarden --role human confirm-merge-ready
mergewarden --role human finish
```

A person gives these commands in a terminal of their own or from the mergewarden-monitor. From inside an
agent run they are blocked: a process that `mergewarden agent` started, and everything it starts, cannot take
the role `human`, neither on the command line nor in the MCP server. The same holds for the commands that
MergeWarden starts for the project (tests, check steps, `mutate`, dependency change), even when you trigger
the call; the message names the reason. Whoever starts a program by hand from an agent shell stays blocked.
On macOS there is a gap ([how it works](how-it-works.md),
ADR 261222-213739).

### Exceptions and review findings

A false alarm can be lifted:

```bash
mergewarden --role human except --rule MW-REVIEW-001 --location src/a.rs:12 --reason "the rule sees a test double"
```

The exception applies word for word to that rule and location, stands in the protocol and
holds for the whole run, after further test runs and review rounds too. `status` lists the
exceptions and no longer names the finding; `review`, `open-mr` and `finish` leave it out, and so does the review package. Findings of the pipeline result still count
as causes in `rework` and `pipeline ingest`.
Sealed findings of the tester have conditions of their own (see there).

`except` takes only a location where the rule has a blocking finding right now, and otherwise
names the known ones. For that it reads `findings.json`, the acceptance and the check findings of the newest review and runs the
mechanical and configured checks, so it takes as long as they do. `MW-RECORD-*` and
`MW-TESTER-*` arise only in the command that needs them; there `except` takes any location.

Beside the findings of `findings.json` the review package shows those of the mechanical checks,
as the newest review of the same diff recorded them in the protocol. Without such a review they
are missing.

`MW-CHECK-01` comes only from the run of the configured checks. Entries with this rule in
`findings.json` do not count. A failed check therefore shows in `review`, `open-mr` and
`finish` only, not in the finding groups of `status`.

A review round spends no budget (`--max-reviews`) when the run's own change is the same as in the
newest round, for example after a rebase: the same added and removed lines in the same files.
The review still has to run for the new diff.

### Plan approval and rejection

Approvals are human: `approve-plan`, `revoke-plan`, `confirm-merge-ready`,
`finish`, `reopen`, `answer` reject an agent. `approve-plan` checks criteria, ticket,
analysis and plan and binds the fingerprint of `plan.md`; a change afterwards
voids the approval.

When a person does not like a plan, they reject it in planning:
`mergewarden --role human reject-plan "<remark>"` (or `--from <FILE>`, Markdown, as with `rework`).
The remark goes into the log and the run file; the plan stays unapproved, and neither phase nor rework
budget nor `check-plan` change. Each call appends a remark and nothing is overwritten: at its next planning
call the agent reads all remarks of the current planning as a numbered list, the newest last. `approve-plan`
deals with them and empties the list; they stay in the log. The MCP server calls the tool `reject_plan`.

After a rejection the derived criteria in `criteria.json` are those of the rejected round. `reject-plan` keeps
track of their content, and as long as it stays the same, `status` and `check-plan` (in the MCP server too) name
their ids: "Derived criteria from the rejected round (criteria.json unchanged since)". When the file changes, the
note disappears. If the agent keeps the criteria unchanged after comparing them, the note stays until the
approval.

When a person's `approve-plan` fails, the run stays in planning and `mergewarden agent` starts as before. It
reports on stderr that the plan is not approved and what the plan check currently fails on; with `--harness` the same
defect is a task in the planning prompt. If the check passes by now, it reports only the pending approval. A
`reject-plan` or an approval afterwards ends the report; refused attempts of an agent do not count. `plan.md` is
not protected by this: the agent can overwrite changes made by hand.

### Confirmation before the merge request

`confirm-merge-ready` is mandatory only with the setting `diff_review_before_mr: true`: then
`open-mr` waits until a person has confirmed the diff, by command, at the MCP server or at the ticket
with the label `merge-ready` or the comment `/confirm-merge-ready` (ADR 261125-235734). Without the setting
(the default) `open-mr` checks by itself that plan approval, rule evaluation, review and acceptance
match the current diff, and moves the phase on its own.

### Expiry and base branch

The approval also records which state of the base branch it applies to, and it
holds for a limited time: after 24 hours `finish` refuses to complete the run, and a
change to the rule files of the base branch makes `confirm-merge-ready` refuse
(ADR 261126-151914). What is compared is the digest of the approval rules,
of `.mergewarden/config.json` and of `rules.json` and the files under `rules/` in the
rules directory (`--rules-dir`, default `.mergewarden`), not the commit: a base branch that moves without a rule change
voids nothing. An expired approval requires a new one. When the merge request is merged already, `finish`
completes the run even with an expired approval. As long as no git is connected, the run compares
nothing.

MergeWarden resolves the base branch the same way for configuration, rules and this comparison: first
`origin/<branch>`, as the host knows it, then the local branch, and only by the full name
(`refs/remotes/origin/<branch>`, `refs/heads/<branch>`), so a tag of the same name replaces nothing
(ADR 261129-182816). A stale local `main` thus hides
no change any more. `origin/<branch>` is the state of the last `git fetch`. MergeWarden fetches the base branch only at
`start`, before `review` and before it starts an agent, so that the reviewed diff holds no foreign changes; inside an
agent run it fetches nothing. When the server cannot be reached, it warns and names the commit it compares with. This
applies to runs in the git working tree with an `origin` over `https` or `ssh`. When the local branch stands elsewhere than `origin/<branch>`, `sync` warns and names
both commits.

### Renewing an approval

When the rules changed but the plan did not, a person renews the approval without
planning again: with `mergewarden --role human approve-plan` (MCP: `approve_plan`) or
at the ticket (see below). This works in the implementation only; the phase stays, and the
expiry of the approval starts anew. Every renewal checks the plan again as the rules stand now, in
every project, with the tester on or off: a plan that no longer passes the plan check causes the
renewal to be refused. The renewal binds the plan it checked; if `plan.md` changes during the call, a renewal at the
ticket writes nothing and one at the CLI or MCP refuses because the plan is no longer the approved one. In the `merge-request` state there is nothing to renew: `open-mr`
compares no basis there any more.

## Approvals at the ticket

Whoever reads the plan at the ticket approves it there (ADR 261125-235734).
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

When `revoke-plan`, `rework`, `answer` or `reopen` voids the approval, or a new run starts after an
abort, a new approval round begins (ADR 261204-233700).
MergeWarden then asks again, also for the unchanged plan, and labels or commands from before do not
count. A label still set is removed and set again.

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
`/confirm-merge-ready` no longer confirms after such a renewal once the renewal request had been posted at the ticket.
When the renewal came by CLI or MCP before a `sync` posted the request, an old `merge-ready` still confirms.
When the basis cannot be read, `sync` fails with an error; the broker thread asks again at the next beat.

The approval is recognized in two ways:

```bash
mergewarden --role human sync
```

`sync` (MCP: `sync`) asks the ticket once, takes over an approval through the same entry as
`approve-plan` (the log carries `source` `ticket-label` or `ticket-command` and the person) and posts a
missing request. A local ticket has no host; `sync` says so and ends with success. The broker of an agent
run (`mergewarden agent`) asks the ticket in its thread every `approval_polling.interval_seconds`; the
timeout `timeout_minutes` counts only while a request at the ticket waits for a decision, not during the
implementation. When it runs out, the thread says so on stderr, and you can go on asking by hand with `sync`. An agent
has no operation for it and can neither set a label nor write a command.

### The hold before the merge request

With `diff_review_before_mr: true` a run stays in `implementation` after review and acceptance.
`open-mr` publishes nothing, names what is missing and ends with exit code 3, like every pause at a gate
(ADR 261123-072648); at the MCP server it is a result with `waiting_for`. The person checks the diff (see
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
the run back with `rework`, and the new diff needs a new confirmation. If the diff changed on purpose after
the confirmation (for example after a merge of `main` into the branch), a person confirms it again with
`confirm-merge-ready` while the run stands in `merge-request`: the run keeps its phase, its plan approval and
its rework budget, and binds the new fingerprint. An agent cannot do this. Without the setting (default)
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

Limitations: the flow has so far been tried in one trial run against GitLab and in one run against
GitHub (the public sample repository `HenryJobst/mergewarden-example`, release 0.2.0). Otherwise the GitHub side is
checked only against test servers on the local machine. Credentials of a GitHub
App fail at `/user` with 403: MergeWarden then does not know its own user and reads no approval at the
ticket (it fails closed instead of guessing); that needs the credentials of a person or of a machine account. The log in the run
directory is writable for an agent: a forged line of the role `human` would pass the check of the broker,
as it already does for the plan approval, and so would a forged fingerprint in `run.json`: the broker
checks that the state stands in `merge-request` and carries a confirmed fingerprint, but does not compute
the diff itself; `open-mr` does that with the diff it publishes. A short window remains between reading
that diff and the commit. The broker reads the setting from the `--config-branch` the person names when
starting `mergewarden agent` and hands it to the agent as `MERGEWARDEN_BROKER_HOLD`; `open-mr` at the CLI
and at the MCP server of an agent under the broker goes by it, not by its own `--config-branch`. A broker
started by hand with `mergewarden broker start` hands nothing over: then the agent must name the same
`--config-branch`. The run directory itself is opened by its path when the review package is
written; one gap remains open: a link at that spot is not ruled out there.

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
the project or the run directory (links resolved, not followed when opening, no wait for a FIFO), checked
for secrets and with the same sentence for every refusal. A person (`--role human`) reads any file the
person names.
The next developer invocation during planning receives the reason in its start prompt, even when
the project has its own developer prompt; the existing plan is revised against it.

## Rule draft from a rejection

A rejection stands with its reason in the protocol and in the start prompt of the next developer. That
does not rule the mistake out for later runs. So MergeWarden writes a **rule draft** for every successful
rejection: after `rework` (also through the MCP server) and after `reject-tests`
(ADR 261213-071724, #131).

The draft is a section of `rule-drafts.md` in the run directory and, with its fixed name, part of the run
record; it travels with the run branch into the merge request. Each draft is appended after the earlier
ones. It comes from a fixed template; MergeWarden calls no model for it. It names:

- the place: command, run and time of the rejection,
- the reason of the rejection, quoted, as the wording the rule starts from,
- the kind of check as an open question (`mechanical` or `judgment`),
- as evidence the files of the diff (up to 20, the rest is counted) and the pointer to `diff.patch`.

The draft puts no rule in force: no check reads the file, and it never lies under `.mergewarden/rules/`.
A person decides whether it becomes a rule and writes it into `.mergewarden/rules/` in a merge request of
its own; like every change to the rules, that one needs the approvals of plan and code. The protocol holds
a line `rule.draft` for each draft with file and number (`rule-drafts.md#2`). If the draft cannot be
written, the rejection stays valid, and the line says `not written` with the cause. A finding of the
review without a rule triggers no draft yet: the review rejects an unknown rule identifier as an error
today.

## Code approval

Some changes need the approval of a second person at the merge request: an approve that holds for
exactly the current head, comes after the request of MergeWarden, comes from an authorized person and
not from the author (ADR 261125-171148). The approval is independent
of the draft.

### Approving at the host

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

### Settings

Three keys in `.mergewarden/config.json` set it. They are read from the base branch, an agent cannot
loosen them in its branch, and the schema checks them:

- `code_approval`: `critical` (default), `always` or `off`. `always` asks for the approve at every
  merge request. `critical` asks for it when a source of the approval obligation hits (see
  [Approval obligation from rules](#approval-obligation-from-rules)): critical paths, a change of the
  configuration, the label, a rule of the rules file, a judgment of the reviewer; likewise when the merge
  request does not come from a branch of a run (`mergewarden/<origin>-<ticket>`; an ad-hoc branch has no
  run), when acceptance is not possible (the criteria of the head are missing) or when a criterion is accepted
  as existing behavior. `off` drops the duty.
- `approval_polling`: `enabled` (default `true`), `interval_seconds` (default 60) and `timeout_minutes`
  (default 60), each at least 1. It decides whether the broker of an agent run (`mergewarden agent`)
  asks for the approve by itself and then restarts the job `approval` once; it ends with the broker and
  never holds a runner. With `code_approval: off` it does not ask.
- `agent_pipeline_retry`: `enabled` (default `true`), `max_per_head` (default 3) and `jobs` (default
  empty, so every failed job). It bounds what an agent may restart through the broker (`pipeline.retry`)
  in the pipeline of its own merge request: only failed or cancelled jobs of the current head, at most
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

### Pipeline commands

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
example because only the gate sees the gap) and names the reason when it is required (no run, acceptance is not possible, existing behavior is accepted). Without `--pr` `pipeline gate` skips the approval check;
the template must therefore always pass `--pr`. A red pipeline holds `finish`; there is no switch of its own. A merge request that is already merged does not hold `finish` when it is the one of the run (same number) and went into the base branch; another one does not count. When a person opened it by hand, the run knows no number; the merge then has to come after the start of the run. An open merge request has to be the one of the run and go into the base branch as well, otherwise `finish` refuses. A branch with neither an open nor a merged merge request holds `finish` as well (ADR 261201-194503). The intended order is still first `finish`, then merge. For a recorded run on GitLab the pipeline of the code commit counts, not that of the head; when the branch changes only the run record, `finish` refuses (ADR 261207-115121).

The host starts no pipeline on an approve, so the job `approval` would stay red. `mergewarden pipeline
retrigger` restarts only this job, and only when a valid approve holds for the head; otherwise it does
nothing and says so. The later jobs continue on their own because they depend on it. Without `--pr` the
command takes the pull request of the run; it is a matter for a person (`--role human`, and so is the MCP
tool `pipeline_retrigger`), an agent asks its broker. With `--wait` it asks at the interval of
`approval_polling` until the timeout, also with `enabled: false`; a request for changes ends the waiting
at once. The waiting is local, never on a runner. The command ends with success when it started the job
or there was nothing to start, otherwise with a failure status. At GitHub the token needs the Actions right for
this; when it is missing, a fixed sentence says so with the status of the host.

Every restart is in the protocol `log.jsonl` of the run as a line `pipeline.retry` with role, job, head,
number of the attempt, source (`agent`, `person`, `polling`) and result (`restarted`, `refused` with a
reason, `not_available`); timeline, audit and metrics show the restarts per job and head. A restart
without a run (for example for a foreign pull request with `--pr`) is not written to a protocol.

### Approval obligation from rules

In mode `critical` the code approval is required when at least one of these sources hits
(ADR 261126-104955). Within one evaluation and across the `update`
calls of the domain the obligation only grows: a later step never lowers it. Every CI job recomputes, though.
A milder judgment on a rerun of the review job, or a label removed between two jobs, can lower the
obligation; the request comment an earlier job posted for the head stays. Every reason names its source.

- Built-in critical paths (among them `AGENTS.md`, `CLAUDE.md` and `CONTRIBUTING.md` with their language versions such as `AGENTS.de.md`, in every directory; also `.vscode/tasks.json` (a task with `runOn: folderOpen` starts a program when the folder opens), `.devcontainer/`, `.gemini/`, `GEMINI.md`, `.codex/`, `.windsurf/`, `.windsurfrules`, `.continue/`, `.roo/`, `.roomodes`, `.clinerules`, `.cline/`, `.kiro/`, `.cursorrules` and `.zed/`; `.vscode/launch.json` does not count, because it runs only when someone starts the debugger) and `critical_paths` in `.mergewarden/config.json`: a list of patterns (`*` per
  directory, `**` across directories), relative, without a leading `/` and without `..`; default empty. The
  former directory `.workflow/` is no longer a category of its own; whoever wants to protect it lists it here.
- A change of the tool's own configuration: everything under `.mergewarden/` except `runs/`, including the
  rules file and `.mergewarden/pipeline/`.
- The label on the merge request: `approval_label` (default `approval-required`), case-insensitive. Only the
  pipeline sees it, `approval-evaluate` does not.
- The path rules of the rules file, unless explicitly exempted.
- Verbal rules of the rules file, when the judgment of the reviewer reports them as applying.

The rules file is `.mergewarden/approval-rules.md`, read from the base branch, never from the working tree.
MergeWarden does not read the reference path `.workflow/freigabe.md`. A missing file means no rules; an
invalid line with an identifier is an error with its location. Every line has the form
`- <ID> (<features>): <text>`; the features are separated by semicolons inside the parentheses (the keywords
stay German, as in the reference):

- `Plan`, `Code` (comma-separated): when the rule applies; without either, both.
- `Paths: <pattern>, …` (paths): the rule hits mechanically as soon as a changed file matches, without a
  judgment.
- `Exempt from <ID>: <pattern>, …` (exempt from; instead of `Plan` and `Code`): lifts paths from the named path
  rule. An exemption never applies against built-in paths, `critical_paths`, the label, a configuration
  change, size, budget, a binary file or a judgment.
- `Mode: observe` or `Mode: enforce` (default `enforce`): an observed rule names its hits and never asks for an approval, see [Observing new rules](#observing-new-rules).
- A rule without `Paths` and without `Exempt from` is a verbal rule and needs the judgment of the reviewer.

```markdown
- APPROVAL-01 (Plan, Code): Authentifizierung, Sitzungen, Tokens
- APPROVAL-02 (Code; Paths: db/migrations/**): Datenbank-Migrationen
- APPROVAL-03 (Code; Paths: src/auth/**): Auth-Code
- EXEMPT-01 (Exempt from APPROVAL-03: src/auth/generated/**): erzeugter Code
```

Here APPROVAL-01 is verbal, APPROVAL-02 and APPROVAL-03 are path rules, and EXEMPT-01 exempts generated code from APPROVAL-03 but
not from APPROVAL-02. A rule with `Paths` gets no judgment; if the reviewer should also judge the auth code, the
file needs a separate verbal rule without `Paths` for that.

`mergewarden approval-evaluate [--kind plan|diff] [--judgement <file>]` (MCP: `approval_evaluate`) shows,
read-only, what the change requires: required, not required or judgment missing, with the reasons by source
(path rules with identifier and at most ten paths) and the conflicts. Rules and settings come from the base
branch, the files from the diff. `--kind plan` is a preview for the plan only; the pipeline does not
evaluate the plan, the diff decides. A judgment file counts only for this command; an agent role names only
files in the project or in the run directory. The exit code is 0 when the evaluation worked, also with
conflicts; an error (invalid rules file, unreadable judgment, unknown revision) ends with a failure status.
With `code_approval: off` nothing is read.

MergeWarden reports conflicts itself and without a model, as findings that do not block: `MW-APPROVAL-001`
(rules among themselves: duplicate identifier, same pattern), `MW-APPROVAL-002` (an exemption overlaps a rule
it does not name; the requirement stands) and `MW-APPROVAL-003` (the judgment contradicts the mechanics; the
stricter side stands). When a diff changes the rules file, the gate also checks the new version at the
prepared sha. For that it needs the revision object locally; a shallow checkout without the commit fails
(`GIT_DEPTH: "0"` is enough).

The request comment at the merge request names the reasons, once per head. `pipeline approval` and
`pipeline gate` end with a failure status while the approval is missing or refused; they end with success
when no approval is needed or a valid approve exists. Only the gate (stage Final) reads the judgment: when
it is missing or belongs to another sha, the gate ends without success and names the rules. The job
`approval` (stage BeforeReview) does not read it and knows only the mechanical sources. The gate also ends
without success when there is no prepared sha. A changed binary file raises the
obligation (`MANUAL-REVIEW-01`), because nobody reads its diff. So does a symlink
or submodule pointer that is added, changed or removed (`MW-MODE-01`): what it points to is not in the diff.
`diff.patch` needs the options of the template below for that. Color, an external diff tool or
`diff.relative` would make the diff empty for MergeWarden; a text without a `diff --git` line stops the job. Without `--submodule=short` and
`--ignore-submodules=none` a git setting can leave a submodule change out or show it differently, without
`--no-renames` a renamed symlink does not say that it is one.

### Judgment of the reviewer

MergeWarden does not judge verbal rules itself, and it writes no judgment file. The project's review job
writes the judgment before `pipeline gate` runs. The job reads `approval-rules.json`, which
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
  head commit of the pull request; GitLab: `CI_COMMIT_SHA`). A judgment for another sha does not count.
- Every verbal rule needs an entry, `applies` is `true` or `false`. Unknown keys are an error; the file may
  be at most 1 MiB and must not be a link. `reason` is for readers; MergeWarden does not evaluate it.
- The pipeline directory must come from the artifacts of earlier jobs, never from the branch. A file in the
  branch cannot carry the hash of its own commit, and `.mergewarden/pipeline/` in the diff would be a
  configuration change anyway.
- A project with verbal rules and no producer fails the gate in mode `critical` (fail-closed) until it adds a
  review job with this file or removes the verbal rules. Projects with only path rules or no rules are
  not affected.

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

For GitLab a ready-made file ships with the project: [`templates/gitlab/mergewarden.gitlab-ci.yml`](../templates/gitlab/mergewarden.gitlab-ci.yml).
With it every merge request is checked without an agent run. Its jobs:

| Job | Task |
|-----|------|
| `prepare` | diff against the target branch, review targets, and the acceptance criteria on a branch `mergewarden/<run>` |
| `approval` | stays red while a required approve is missing; the expensive jobs do not run then |
| `tests` | the commands of `tests` and `checks` in the configuration of the target branch |
| `review` | one Claude Code call per review target |
| `evaluate` | puts everything together into the comment on the merge request |
| `gate` | decides on the approval |

Setup:

1. Copy the file, preferably into a CI project of its own that your project names under Settings → CI/CD → "CI/CD configuration file". Then a
   merge request cannot change it.
2. Enter `MERGEWARDEN_VERSION` and `MERGEWARDEN_SHA256` in the file: a version after 0.1.1 from
   [mergewarden-releases](https://github.com/HenryJobst/mergewarden-releases/releases) and the checksum of the `linux-x86_64` archive from
   `SHA256SUMS`; check the signature of `SHA256SUMS` first (section Installation). Without both every job stops with a message.
3. Set two masked CI variables: `MERGEWARDEN_GITLAB_TOKEN` (project access token, role Developer, scope `api`; `CI_JOB_TOKEN` is not
   enough) and `CLAUDE_CODE_OAUTH_TOKEN`. Give both the environment scope `mergewarden` instead of `*`: then only the jobs that need
   them get them. The job `tests` stops when it sees one of the two, `GITLAB_TOKEN`,
   `MERGEWARDEN_GITHUB_MERGE_TOKEN`,
   `MERGEWARDEN_GITLAB_MERGE_TOKEN`, `MERGEWARDEN_MERGE_TOKEN` or `ANTHROPIC_API_KEY`. Limit your other secret variables as well, so that `tests` does
   not get them; the template does not check those.
4. Set `MERGEWARDEN_TEST_IMAGE` to an image in which your tests run. `MERGEWARDEN_MODEL` and `MERGEWARDEN_EFFORT` choose the reviewer.

Only the job `tests` runs code of the merge request: without `.git`, without variables other than `PATH`, `HOME` and `LANG`, with commands
from the target branch. Only the environment of the commands is empty: the code can read the variables of the runner's shell through
`/proc`, hence the scope in step 3. It runs all commands, whatever their `paths`. A red check step or test turns the job red, even if later code
overwrites the result file. A check step that itself loads code of the merge request (build scripts, the configuration of a linter) can
still make itself pass; a person's approve guards against that. Without `CLAUDE_CODE_OAUTH_TOKEN` or after a failed reviewer the gate stays
closed. On a branch without acceptance criteria the default mode `critical` demands the approve of a person.

After the approve the job `approval` has to be restarted; GitLab does not do that by itself. `mergewarden
--role human pipeline retrigger --pr <number>` does it (by hand or with `--wait`), or, in an agent run,
the polling of the broker. There is no ready-made file for GitHub yet. The excerpt for GitHub Actions has two workflows: the one for pull requests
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
      # install mergewarden here from the release archive (see Installation)
      - run: |
          git diff --submodule=short --ignore-submodules=none --no-renames --no-color --no-ext-diff --no-textconv --no-relative "origin/${{ github.base_ref }}...${{ github.event.pull_request.head.sha }}" > diff.patch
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
head. At GitHub the token needs the right `actions: write` for this. The excerpt is a template and has not
been tried against a runner; it posts the request with `GITHUB_TOKEN`, and whether a request that a bot posts
this way counts is unchecked (risk: at GitHub only a comment of a person with `author_association`
`OWNER`, `MEMBER` or `COLLABORATOR` counts); until a run shows it, use the token of a person with write
access for posting. In the GitHub excerpt, the installation of `mergewarden`, caches and further jobs (reviewers,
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
are sorted by it (ADR 261119-232955).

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
`MERGEWARDEN_GITLAB_TOKEN`; a token of the other kind is never read. The token appears
neither on the command line nor in the environment of `git` nor in a named file: `git`
asks the binary itself through `GIT_ASKPASS`, and it answers only for the host of
`origin`. If the host refuses the token, MergeWarden reports it with a fixed sentence
without an address (ADR 261120-022552). Without a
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
and an expiry date; the token of a person makes that person the author of the merge request and
reaches across their whole account. At the start the broker checks the API next to the git
access (`git ls-remote`): does it answer at the named address, and does the token have at
least the role Developer in the project or its group? Otherwise the start stops with a
fixed sentence, without address and without token.

```bash
export MERGEWARDEN_GITLAB_API=https://gitlab.example.com/api/v4
read -rs GITLAB_TOKEN
GITLAB_TOKEN=$GITLAB_TOKEN mergewarden agent gitlab:gitlab.example.com/group/project#1 --role developer --non-interactive --time-limit 30 --harness claude-code --budget 2
```

**Limit on Linux and macOS:** The agent runs under the same user id as `mergewarden agent`. `ps -E` (macOS)
and `/proc/<pid>/environ` (Linux) show the environment a process was started with; removing the variable
inside the process does not help. So `mergewarden agent` (and `broker start`) starts itself once more, with
the same process id and without the token variables in its environment. The token travels in a file without
a name whose number stands in `MERGEWARDEN_RELAUNCH_DESCRIPTOR`. The new start reads it and empties it; the
agent inherits an empty file. On Linux MergeWarden also forbids the agent to read the memory. macOS has no
switch for that; there the operating system refuses a process of the same user without root and without a
debug entitlement access to the memory (`task_for_pid` fails, checked on macOS 27.0). One thing stays open:
the shell that started the command. If it set the token with `export`, `ps -E` still shows it there. Whoever
runs the agent therefore sets the token for that one call only (`GITLAB_TOKEN=… mergewarden agent …`),
takes a token with a small scope and an expiry date, and runs the agent in a sandbox if it is not trusted
(ADR 261122-104410, addendum 2026-12-12).

**Limit on Windows:** On Windows, too, MergeWarden does not protect the memory. A process of the same user,
the agent included, can read the token from the shell that started `mergewarden agent` and from the start
process itself. On Windows, too, the token is not on the command line or in the environment the agent
inherits; for `git` it sits in a temporary file that only the user can read. Take a token with as few rights and as short a lifetime as possible, for example a
project access token with the role Developer that expires within a few days
(architecture, security promises per operating system).

At GitLab the broker serves push, merge request (create, find, update), branch deletion,
pipeline, time, status comment, GitLab tickets as well as comments at the merge request,
discussion threads and the protection of the target branch; `finish` has the same thread and
protection gate there as at GitHub. A thread is a general discussion with no position in the
diff. A merge request of a fork with the same branch name does not count as the one of the run.
The pipeline commands with `--pr` work at GitHub only, except `pipeline approval`, `pipeline gate` and
`pipeline retrigger`, which also work at GitLab (see "Code approval").

With `draft_pull_requests: true` in the configuration a merge request is born a draft (`Draft: `
in the title; at GitHub the field `draft`), and every new state of `open-mr` sets it back to draft. The draft is a merge lock at the host: while it stands, the host does not let the request be
merged. Only a person may lift it: `finish` lifts the draft after the gate passed, and
`confirm-merge-ready` does so when the merge request already exists. An agent has neither the
right nor an operation for it. If lifting fails, the run stays finished, a fixed sentence says so,
and the person lifts the draft at the host
(ADR 261125-140435). The code approval by an approve at the
host is independent of this (see "Code approval").

A trial run
against GitLab managed push, merge request and deleting the
branch; deleting it closed the open merge request. The token held `api` and `write_repository`;
whether `api` alone suffices is open (ADR 261123-234907). `open-mr`
does not treat the files of the current run as foreign. When further unversioned run directories lie under
the run root, `open-mr` stops with `UNEXPECTED-FILES-01` and "the working tree holds files the run did not write", unless the
project ignores them (`.mergewarden/` in `.gitignore` or `.git/info/exclude`).

## Broker

`mergewarden broker start <ticket>` starts the broker of a task, the one process
meant to hold the token. It checks the run, `origin` and the token variable
before it creates anything, and reports every shortcoming in one line without
token and address. Then it locks the task, writes "Broker is running." and
answers the requests from `broker/requests/` in the run directory until
`broker.stop` arrives. A second broker for the same run fails with one line that
names the process from the lock file as unverified. Which operations exist and
what the documents look like is in ADR 261121-003753
and in the schema `docs/schema/broker.schema.json`.

`mergewarden agent <ticket> --role <role> -- <command…>` starts broker and
agent together: it checks like `broker start`, asks the host with
`git ls-remote` whether it accepts the login, and starts the command without
`GITHUB_TOKEN`, `GITLAB_TOKEN`, `GH_TOKEN`, `GIT_ASKPASS`, `SSH_AUTH_SOCK`,
`GIT_CONFIG_*` and the askpass variables in its environment;
`MERGEWARDEN_ROLE` and `MERGEWARDEN_STATE_FILE` are set. When the command ends,
the broker ends and with it the process group of the agent. The role is required
(`--role` or `MERGEWARDEN_ROLE`), for `broker start` too. Allowed are `analyst`,
`developer`, `reviewer` and `tester`; an analyst only reads, a reviewer writes threads and
comments, a tester writes and runs tests, a developer pushes and publishes
(ADR 261122-104410).

The ticket can be left out: the run is then the one `status` shows at the same place, that is the one of `--run`, the
one of the branch or the only one in the directory. `agent` names it on stderr before the start. With no run or several,
nothing starts.

With `--start`, `agent` creates the run first, with the same checks and hints as the command `start`:

```bash
mergewarden agent --start github:owner/repo#42 --role developer -- <command…>
mergewarden agent --role reviewer -- <command…>
```

`--start` needs the ticket. When that ticket has an open run already, the switch has no effect and the agent goes on in
that run, so the same call can be repeated. After an aborted run `--start` creates a new one, as `start` does. `agent`
checks role, limits, harness and access to the host first: when one of these checks fails, neither branch nor run record
is created. When the run lies in a branch that is not checked out, `--start` refuses as `start` does and names
`mergewarden resume <ticket>`.

An agent role reaches the host only through this broker: `open-mr`, `close` and
`pipeline-status` end without a running broker with a sentence that names
`mergewarden agent`, and threads, branch protection, time and status comment go
through it as well. A person works with `--role human`; without `--role` the
role is `developer`
(ADR 261122-162820).

When an agent works with `MERGEWARDEN_STATE=broker`, the broker runs its commands on the host, and git starts no
programs of the configuration of the project there: no hooks, no `fsmonitor` and no filters. This holds for a broker
started by hand without a sandbox too. In the sandbox the clone runs the `pre-commit` before `open-mr`
([Hooks and filters](sandbox.md#hooks-and-filters-of-the-project)); without a sandbox it does not run on this way.
Without the variable hooks run as with every `git commit`.

So projects with Git filters such as Git LFS should not use this way: the commit would be made without the filter. The
sandbox refuses such projects at the start, a broker started by hand does not.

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
| 0 | The merge request is published (or the run is finished) |
| 1 | Failed: the command ended with an error, even when the run reached the merge request, the run cannot be read, or it stands in the phase `merge-request` without a published merge request (for instance after a refused `open-mr`) |
| 3 | Paused at a gate: a human has to approve the plan, decide an escalation or confirm the diff at the hold |
| 4 | The limit (time or budget) is used up before the run reached a gate or the merge request |

Exit code 2 remains reserved for the argument check. One line on `stderr` names the outcome, the
phase and how the command ended. The switch approves nothing: approvals stay actions
of a human, and `--role human` stays forbidden for `agent`. Without
`--non-interactive` the exit code of the command applies as before
(ADR 261123-072648).

### Claude Code as the agent

Instead of a command of your own, MergeWarden starts Claude Code itself:

`mergewarden agent <ticket> --role developer --non-interactive --time-limit 120 --harness claude-code --budget 5`

`--harness` replaces the command behind `--` (both together are an error), requires
`--non-interactive` and `--budget` (dollars, greater than 0) and knows
`claude-code` and [`opencode`](#opencode-as-the-agent); the command refuses `pi-dev` and `aider-desk`. Both run in the
[sandbox](sandbox.md), which you [set up](#set-up-the-sandbox) once. If the project switches it off for Claude Code,
the command checks before the start that `claude` is in the `PATH` and that a login exists
(`CLAUDE_CODE_OAUTH_TOKEN`, `ANTHROPIC_API_KEY` or `~/.claude/.credentials.json`; on
macOS it lives in the keychain and is not checked); if something is missing, one line
names it, without a value, and nothing is created. The call is `claude -p` with
`--permission-mode acceptEdits`, the allowed tools `Bash(mergewarden:*)`, `Bash(mv *)` (the agent moves and renames files; Claude Code still refuses to move a file that must not be read, or to move a file onto a settings file, ADR 261212-171142), `Grep` and `Glob` (read-only search without a shell, ADR 261123-092214) and the budget.
`acceptEdits` lets the agent change files in the working directory (it files the plan and the
change itself) and denies the rest; `--permission-mode dont-ask` denies that too,
`--permission-mode auto` lets Claude Code decide itself. The call takes nothing from the
files and extensions of the caller (environment variables of Claude Code and managed settings of the system stay as they are): `--strict-mcp-config` (no MCP servers, claude.ai connectors included),
`--setting-sources ""` (no settings files, those of the repository included, because the agent can change
them), `--disable-slash-commands` (no skills) and `--settings` with the protection of `init` as JSON; auto-memory is off (`CLAUDE_CODE_DISABLE_AUTO_MEMORY=1`), and a `CLAUDE.md` is not loaded without setting sources. No
switch loosens this; the protocol holds the entry `agent.config` before the start
(ADR 261212-123402). `--model <NAME>` chooses the
model (`--model haiku`), `--effort <LEVEL>` the effort (`low`, `medium`, `high`, `xhigh`, `max`);
without the switches the model category of the role applies (see "Model and effort per role"
below). The directory
of the `mergewarden` binary is put at the front of the agent's `PATH`, and the start prompt gives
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
- The agent runs with the marker `MERGEWARDEN_AGENT_RUN=1` and cannot take the role `human` (see
  "Approvals"). `agent` adopts processes that detach from the agent and ends them at the end of the run
  (Linux: subreaper; Windows: named job). On macOS there is no way to do that.
- The agent runs in a virtual machine; setup and limits are under [Sandbox](sandbox.md). If the project switches it
  off with `sandbox.off`, the agent runs with the `HOME` of the caller, with its files and keychain. The filtered
  environment then only keeps host tokens away.
- The budget is a limit with overhang: Claude Code stops only after a turn and then
  costs more than stated.
- Trial run with a small model and a tight budget (`mergewarden agent` for analysis and plan,
  implementation, review, merge request and `close`): The agents kept the rules of
  their role. A mixed Bash command (`ls && git …`) was refused every time and cost turns. A run
  with a `criteria.json` without strength stopped, because the prompt leaves existing files
  unchanged; a human replaces it
  (ADR 261123-092214, ADR 261124-213406).

### OpenCode as the agent

With `--harness opencode`, MergeWarden starts OpenCode, and only in the sandbox:

`mergewarden agent <ticket> --role developer --non-interactive --time-limit 120 --harness opencode --model openrouter/deepseek/deepseek-v4.1-flash-1214 --budget 2`

You choose the provider and the model: OpenRouter, Anthropic or DeepSeek with your own API key or, through
`--harness-config`, another provider, a gateway such as LiteLLM or a model in the local network. First set up the image
with `mergewarden sandbox-setup --harness opencode`. Exit codes and gates are the same as with Claude Code. With
OpenRouter, providers that train on your input stay locked until the project sets `openrouter.allow_training` to `true`
on the base branch. Setup, configuration file, cost and limits are under [Sandbox, OpenCode](sandbox.md#opencode).

### Model and effort per role

A role names a model category, never a model; a table says which model and which effort stand
behind it. Three categories are built in: `fast` (`haiku`/`low`), `standard`
(`sonnet`/`medium`) and `thorough` (`sonnet`/`high`). Every role uses `standard` as long as the
project says nothing else. A project changes this in the key `agents` of `.mergewarden/config.json`,
read from the base branch:

```json
{
  "agents": {
    "categories": {
      "standard": { "model": "sonnet", "effort": "medium" },
      "thorough": { "model": "opus", "effort": "high",
                      "by_harness": { "claude-code": { "model": "claude-opus-5" } } }
    },
    "roles": { "reviewer": "thorough" }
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
  `aider-desk`) and, if you want, an effort of its own (`effort`); without an entry `model` applies.

Precedence: `--model` and `--effort` (each on its own) over the role's category, which comes before
the built-in table. The built-in table does not apply to OpenCode: the model comes from `--model` or the table of the
project and is named `<provider>/<model>`, and OpenCode gets an effort only from `--effort` or
`by_harness.opencode.effort`. A change under
`.mergewarden/` needs the code approval (`CONFIG-CHANGE`) (ADR 261201-084415). The
agent gets the chosen model as `MERGEWARDEN_MODEL`, and a published text names it.

### Prompts per role

The start prompt depends on the role (`--role analyst|developer|reviewer|tester`) and the output
language of the project (`prompts.output_language`, not `--lang`); it is the task of the role, in the formats and commands of
MergeWarden (ADR 261124-213406):

| Role | Task |
| --- | --- |
| `analyst` | `analysis.json` and `criteria.json` from the ticket; no questions to a human, but `questions` in the analysis |
| `developer` | Plan (`plan.md`), test-first implementation, tests with `mergewarden test`, publishing with `open-mr`; if analysis or criteria are missing, it writes them first; with the tester on, first the skeleton and `interfaces.json`, ending with `skeleton-done` |
| `reviewer` | Review (`findings.json`, `mergewarden review`) and acceptance (`acceptance.json`), without changing code; in the stage `interface-review` the interface review (`interface-review.json`, `mergewarden interface-review`) |
| `tester` | Tests for the criteria in files of their own, against the skeleton, without changing skeleton or production code; ends with `tests-done` |

All four check their files beforehand (`status`, `check-plan`), stop at the gates and end with a
result report. The examples in the prompts are those of the parser: a test reads them from the
default texts and has the real adapters check them.
After rework, MergeWarden adds the stored reason as quoted text to the developer prompt;
the analyst and reviewer do not receive this addition.

**Prompts per project.** A project can add to the default text of a role or replace it entirely. All
files live under `<rules-dir>/prompts/` (by default `.mergewarden/prompts/`) and are read from the base
branch (`--config-branch`), never from the working tree: an agent that writes files under `acceptEdits`
does not change the prompt of later runs with it. Its change applies only after the merge.

| File | Effect |
| --- | --- |
| `append.md` | addition for every role |
| `<role>.append.md` | addition for this role only, on top of the first |
| `<role>.md` | replaces the default text of the role entirely |
| `--prompt-append <TEXT\|@FILE>` | addition for this start of `mergewarden agent` only; it is not saved |

The prompt is put together in this order: default text (or replacement), a sentence on the output
language, `append.md`, `<role>.append.md`, the addition of the call, then the closing rules of the default
text (stop at the gates, result report). The additions thus stand before the closing rules, and those keep
the last word. Each addition stands under a fixed heading ("Project rules", "Project rules of the role",
"Addition for this run") that says it adds to the rules and does not replace them. If a later text
contradicts an earlier one, the later one applies. The additions hold when a project replaces the default
text, too. The state machine still enforces the mandatory steps; an addition cannot get around them, but it
can mislead the agent.

Every file may exist in a version per language: `append.fr.md`, `developer.fr.append.md`,
`developer.fr.md`. For each level: if `<name>.<tag>.md` exists, that file applies, else `<name>.md`, else
nothing (for additions) or the default text (for the replacement). The file for the language replaces the
neutral one; both are never inserted together. Whoever wants to keep only one set of prompts creates only
the neutral files. An error in the chosen file ends the start even if the other version would be valid. A
file `<name>.append.md` whose `<name>` is no role is not read; the start names it in a hint line.

Placeholders: in a replacement `{ticket}`, `{role}` and `{directory}` are required, `{request}` and
`{language}` are allowed. In an addition `{ticket}`, `{role}`, `{directory}` and `{request}` are allowed,
none is required. An unknown placeholder, a missing required placeholder, more than 10 KB per file or
option and a text that is not UTF-8 end the start with one line that names the source, before a token is
read or a process is started. For the addition of the call a value that starts with `@` counts as a file
name. It comes only from whoever triggers the start; the agent cannot set it. The protocol (`log.jsonl`)
and the review material name only its size and checksum, never the text. The MCP server has no
parameter for it, because it starts no agent; the project files have the same effect for both drivers.

**Output language.** The language in which the agent writes the plan, findings, acceptance, interface
review, result report and commit texts is set in the project configuration, not in `--lang`:

```json
{ "prompts": { "output_language": "de" } }
```

The default is `en`. Any language tag is allowed (`en`, `de`, `fr`, `pt-BR`, …). Every prompt holds a
fixed sentence that names this language, a replacement included; a replacement may put it in a place of its choosing
with `{language}`. The default text exists in German and English: for `de` (and `de-AT` and so on) the
German one applies, for every other tag the English one. The tag is also the `<language>` in the file
names. `--lang` and `MERGEWARDEN_LANG` now set only the output of MergeWarden itself (help, status,
errors).

**Note, changed default:** projects that so far ran with `--lang de` now get English prompts and English
artifacts without a setting. `"output_language": "de"` restores the old behavior.

To adapt a prompt, an addition is usually enough. Whoever wants to replace a default text anyway copies it
from `crates/mergewarden_adapters/src/harness_claude_code/prompts/` (blocks `head`, `analysis`, `plan`,
`skeleton`, `reviewer`, `interface-review`, `tail` per language) and changes it.

### Roles in sequence

`mergewarden agent` starts exactly one role. After each agent run a host calls `mergewarden advance` (MCP:
`advance`). The command does the next step the calling role may do, or says who is up:

- In the implementation, when nothing is missing and the role has the right to publish (developer, human):
  the same way as `open-mr`, with the same checks and the same result.
- If something is missing, it names all points with the role for each, like `status`. With
  `diff_review_before_mr` only the confirmation by a human is pending; `advance` then never publishes.
- In the other phases it names the next command and the role that may give it (plan approval, `finish`,
  `answer`, the closing commands of the tester stages) and runs nothing.
- When it only reports, it writes nothing to the protocol.

The exit code is 0 when `advance` did a step or nothing is left to do, 3 when the run waits for a step that
`advance` does not do itself, and 1 on an error. A host therefore calls the roles in this loop until the
code is no longer 0:

```bash
mergewarden agent --start 42 --role developer --non-interactive --time-limit 60 --harness claude-code --budget 5
mergewarden agent --role reviewer --non-interactive --time-limit 60 --harness claude-code --budget 5
mergewarden --role developer advance
```

`advance` does not run `mutate`: the evidence defaults to `warn` and blocks nothing; with `block` the
developer (or a human) writes the mutant and calls `mutate`. The reviewer may not call `mutate`.

## Changing dependencies

A plan can add a package, remove one or move one to another version. The agent needs no free `npm` or
`cargo` for that: it calls `mergewarden deps`, and MergeWarden runs the package manager, only for the
packages the approved plan names (ADR 261212-160628).

### Setting up ecosystems

The ecosystems live under `dependencies` in `.mergewarden/config.json`. Like `tests`, MergeWarden reads them
from the base branch; a change in the run's branch does not apply to that run. The example takes the preset
`npm` for `frontend` and describes an ecosystem of its own with a private registry for `tools/intern`:

```json
{
  "dependencies": [
    {"name": "npm", "preset": "npm", "directory": "frontend"},
    {
      "name": "intern",
      "directory": "tools/intern",
      "manifest": "package.json",
      "lockfile": "package-lock.json",
      "add": ["npm", "install", "--ignore-scripts", "--allow-git=none", "--save-exact", "{package}@{version}"],
      "remove": ["npm", "uninstall", "--ignore-scripts", "--allow-git=none", "{package}"],
      "update": ["npm", "install", "--ignore-scripts", "--allow-git=none", "--save-exact", "{package}@{version}"],
      "registries": ["npm.example.com"],
      "name_chars": "abcdefghijklmnopqrstuvwxyz0123456789-._~@/",
      "env": ["NPM_TOKEN"],
      "lock_has_urls": true,
      "lock_url_keys": ["resolved"],
      "lock_link_key": "link",
      "lock_entries_key": "packages",
      "config_files": [".npmrc"]
    }
  ]
}
```

For `intern`, `tools/intern/.npmrc` in the base branch holds `registry=https://npm.example.com/` and
`//npm.example.com/:_authToken=${NPM_TOKEN}`; npm fills in the variable's value itself. The preset makes it
shorter: `{"name": "intern", "preset": "npm", "directory": "tools/intern", "registries": ["npm.example.com"],
"env": ["NPM_TOKEN"]}`. Every field an entry states itself replaces the preset's value.

#### Fields

The fields:

- `name`: the name in the plan line, made of `a`–`z`, `0`–`9`, `-` and `_`, once per file.
- `preset`: `npm`, `pnpm`, `yarn`, `cargo` or `go`. An unknown name is an error that names the known ones.
- `directory`: where the commands run, relative to the project root (default `.`).
- `manifest` and `lockfile`: relative to `directory`. `manifest` is required. Without `lockfile` a changed
  manifest is enough and the host check is skipped; the output says so.
- `add`, `remove`, `update`: program and arguments with the placeholders `{package}` and `{version}`, without
  a shell. An empty list means the action does not exist. A placeholder in the program's place is an error.
- `registries`: the hosts every checked source in the lock file has to point at. An entry may carry a path
  (`github.com/rust-lang/crates.io-index`) and then admits only that path and what lies below it. Scheme,
  port, `@`, `%` and `..` do not belong in it.
- `name_chars`: the characters a package name and version may hold; required. Fixed rules apply on top: a
  name starts with an ASCII letter, a digit or `@`, has no `@` after that and no `:` anywhere. A range as a
  version is refused, a partial version is not (see [Plan and command](#plan-and-command)).
- `name_form`: `package` (default) or `path`. `package` is the name of a registry (`serde`, `@types/node`), `path` a
  path of segments with a host in front, like the module path of Go (`golang.org/x/text`): at least two segments,
  none empty, none with `:` or `@` or ending in `.`, a dot in the first. `..`, a start with `/` and a URL are never a
  name.
- `set_env`: variables the command gets with exactly this value, whatever the host or the project says (name:
  value). A preset fixes the source this way when the lock file holds no URLs (`GOPROXY` for go). A name cannot be
  in `env` as well. An own `set_env` replaces that of the preset as a whole.
- `env`: the variables the command gets from the host, by name only and on top of those of a test command.
  Values of 8 characters or more show as `<REDACTED>` in the output. `HOME` and the other home variables always
  point at a fresh, empty directory, whatever the list names.
- `lock_has_urls`: `false` declares that the lock file holds no URLs; then the host check is skipped and the
  output says so (default `true`).
- `lock_url_keys`: the keys of a lock file in JSON, YAML or the format of yarn 1 whose values are the only sources
  (npm: `resolved`, pnpm: `tarball` and `repo`, yarn: `resolved`). Each value has to be a string and, as a whole, a URL; the rest of the file does
  not count. A lock file that is not in the format of `lock_format` fails. Without the field every URL in the
  lock file counts. An empty list is an error; to keep the preset's keys, leave the field out.
- `lock_format`: `json` (default), `yaml` or `yarn`, the format of the lock file when `lock_url_keys` names keys. A
  parser of YAML reads the file, and the values of the keys are checked at any depth and in any spelling;
  anchors, aliases, tags, the key `<<`, a repeated key, a second document, a source that is no text and
  characters that YAML 1.1 and 1.2 read differently are refused (ADR 261213-000319).
  With `yarn` the parser `yarn-lock-parser` reads the `yarn.lock` of yarn 1; MergeWarden counts the headers and the
  `resolved` lines in the text and refuses the file when the parser saw another number, an entry has no `resolved`
  line or such a line stands elsewhere (ADR 261215-081434). Berry (yarn 2 and newer) and bun are
  refused. With `yaml` and `yarn` there is no `lock_link_key`, with `yarn` no `lock_entries_key`, and `lock_url_keys`
  is exactly `["resolved"]`.
- `lock_link_key`: the key whose value `true` marks an entry as a link to a directory of the project (npm:
  `link`, for workspaces). In such an entry a key of `lock_url_keys` may hold a relative path. Needs
  `lock_url_keys`.
- `lock_entries_key`: the key that has to hold an object at the top of the lock file (npm: `packages`). If it
  is missing, the file counts as a lock file of version 1 and is refused. In YAML the key only has to be
  there (pnpm: `lockfileVersion`). Needs `lock_url_keys`.
- `lock_url_ignore`: fixed pieces of a line, such as `homepage =`; MergeWarden does not check a URL right
  after one. Works only without `lock_url_keys`.
- `config_files`: the package manager's configuration files, relative to `directory`. Before the start each
  of them, in the directory and in every directory above it up to the project root, has to be exactly as in
  the base commit: a new, missing or changed file, or a symbolic link on the way, stops the command.

#### Presets

| Preset | Manifest and lock file | `add` and `update` | `registries` | `config_files` |
| --- | --- | --- | --- | --- |
| `npm` | `package.json`, `package-lock.json` | `npm install --ignore-scripts --allow-git=none --save-exact {package}@{version}` | `registry.npmjs.org` | `.npmrc` |
| `pnpm` | `package.json`, `pnpm-lock.yaml` | `pnpm add --ignore-scripts --ignore-pnpmfile --save-exact {package}@{version}` | `registry.npmjs.org` | `.npmrc`, `pnpm-workspace.yaml`, `.pnpmfile.cjs`, `.pnpmfile.mjs` |
| `yarn` | `package.json`, `yarn.lock` | `yarn add --ignore-scripts --no-default-rc --exact {package}@{version}` | `registry.yarnpkg.com`, `registry.npmjs.org` | `.yarnrc`, `.npmrc` |
| `go` | `go.mod`, `go.sum` | `go get {package}@{version}` | `proxy.golang.org`, `sum.golang.org` (no host check, see below) | `go.work`, `go.env`, `.config/go/env` |
| `cargo` | `Cargo.toml`, `Cargo.lock` | `cargo add {package}@={version}` | `github.com/rust-lang/crates.io-index`, `index.crates.io`, `static.crates.io` | `.cargo/config.toml`, `.cargo/config`, `rust-toolchain.toml`, `rust-toolchain` |

`remove` is `npm uninstall --ignore-scripts --allow-git=none {package}`, `pnpm remove --ignore-scripts --ignore-pnpmfile {package}`, `yarn remove --ignore-scripts --no-default-rc {package}` and
`cargo remove {package}`. With pnpm `registry` in `pnpm-workspace.yaml` redirects the registry too, which is why
the file is under `config_files`. With pnpm `--ignore-scripts` suppresses only the scripts of the packages; pnpm still runs the hook file `.pnpmfile.cjs`, and `--ignore-pnpmfile` stops it (shown with pnpm 12.4.2, also when `.npmrc` or `pnpm-workspace.yaml` names another path). A project that needs a `.pnpmfile.cjs` for `readPackage` gets a resolution without that hook from the preset. With yarn 1 `yarn-path` in a `.yarnrc` runs a program even with `--ignore-scripts`, and `registry` in `.yarnrc` or `.npmrc` redirects the registry; `--no-default-rc` makes yarn read neither file (shown with yarn 1.22.22, `scripts/check-yarnrc.sh`). A project that relies on settings of these files gets a different result from the preset. `go.sum` holds no URL (only `module version h1:hash`), so the host check is skipped and the output says so. The preset fixes the source instead: `GOPROXY=https://proxy.golang.org` without `direct`, `GOSUMDB`, `GOTOOLCHAIN=local` (no downloaded toolchain), `GOWORK=off` (no `go.work`), `GOENV=off`, `GOVCS=*:off` and `GOFLAGS=-mod=mod -modcacherw` (shown with go 1.27.3, `scripts/check-go.sh`). `remove` is `go get {package}@none`. Private modules do not work with it; an own entry with its own `set_env` (its own proxy, `GOPRIVATE`) replaces the values (ADR 261215-102129). uv, pip, maven and gradle have no preset because the checks do not hold there; the ADR gives the reasons. An entry of
your own is possible. Check first whether the manager runs files of the project (interpreter, build backend,
build scripts): then the broker runs code the agent wrote.

#### Managers without a preset

Why an entry of your own is not worth it for these managers:

- **maven and gradle:** Both run build scripts or plugins of the project when called. Maven has no lock file, and
  gradle has no command that adds a dependency.
- **uv:** uv starts files the agent can write (interpreter, build backend from `pyproject.toml`).
- **pip:** No command changes `requirements.txt`, and without a lock file the host checks nothing.

### Plan and command

A dependency goes into the plan as a step of the class `dependency`:

```markdown
- S9 (dependency): add npm vite@7.1.0
- S10 (dependency): remove npm left-pad
- S11 (dependency): update cargo serde@1.0.228
```

The step names exactly the action, the ecosystem and the package, with a version for `add` and `update`.
The plan check refuses a range (`^7`, `~7.1`, `>=7`, `*`, `latest`) with `MW-PLAN-015`. A partial version
(`vite@7`, `7.1`, `7.x`) passes: the approval then fixes the version only roughly, and the package manager picks the
newest matching version: npm enters it exactly in manifest and lock file, cargo only in the lock file
(`cargo add serde@=1` writes `serde = "=1"` into the manifest). For a fixed version the plan needs the full version. A scoped name
(`@scope/package@1.2.3`) splits at the last `@`.

Manifest and lock file (`package.json` and `package-lock.json`, `Cargo.toml` and `Cargo.lock`) have to be in
the ticket's scope (`## Umfang`) or be named as its scope; otherwise the review reports them as `SCOPE-01`
findings although the plan approved the change. After the approval the agent calls, in the implementation:

```bash
mergewarden deps add npm vite@7.1.0 --reason "S9: Vite for the new build"
mergewarden deps remove npm left-pad --reason "S10: no longer needed"
```

Without a version, the plan's version applies. `--reason` is required and goes into the protocol. `deps` is open to the
roles `developer` and `human`, in the implementation only. Under an agent role the request goes to the broker
of `mergewarden agent`; without a broker the command refuses. A person (`--role human`) runs the package
manager in their own process, with the configuration of the base branch. The MCP tool is `deps`
([MCP server](mcp.md#tools)).

When the change succeeds, the output names the plan line and the exit code, the lock file hash before and
after, a note when no hosts were checked, and the package manager's output. The protocol gets a `dependency`
line with action, ecosystem, package, version, reason, plan step, both hashes, `hosts_checked` and the exit
code; `timeline` and `audit` show it. The package manager's output is not in the protocol.

### Monorepos

In a workspace (npm `workspaces`, cargo `[workspace]`) the lock file lies at the root. An entry whose
`directory` points at a member therefore fails. Set up the ecosystem at the root and name the member in
`manifest` and in the commands:

```json
{
  "name": "web",
  "preset": "npm",
  "manifest": "packages/web/package.json",
  "add": ["npm", "install", "--ignore-scripts", "--allow-git=none", "--save-exact", "-w", "packages/web", "{package}@{version}"],
  "remove": ["npm", "uninstall", "--ignore-scripts", "--allow-git=none", "-w", "packages/web", "{package}"],
  "update": ["npm", "install", "--ignore-scripts", "--allow-git=none", "--save-exact", "-w", "packages/web", "{package}@{version}"]
}
```

The same holds for cargo with `"manifest": "crates/web/Cargo.toml"` and `-p web` in the commands
(`["cargo", "add", "-p", "web", "{package}@={version}"]`). `directory` stays `.`, the lock file is the root's.

### What MergeWarden checks

1. `plan.md` has the hash of the approval. Under the broker it has to be the approval the broker read at its
   start.
2. Exactly one plan line matches action, ecosystem, package and version.
3. The ecosystem is configured and accepts name and version.
4. The files of `config_files` are as in the base commit.
5. MergeWarden takes the bytes of manifest and lock file. A path that leaves the project or passes a symbolic
   link stops the command.
6. The command runs without a shell in `directory`, with the cleaned environment of a test command, the
   variables of `env` and a fresh, empty home, for 600 seconds at most.
7. Afterwards manifest and lock file have to have changed, and every source in the lock file has to point at
   an entry of `registries`.

If one of steps 5 to 7 fails, MergeWarden restores manifest and lock file; a file that was missing before is
deleted again. `node_modules` and other installed directories stay as the command left them.

### Error messages

| Message | Meaning and remedy |
| --- | --- |
| the change of the dependency does not match the approved plan: … | No plan line matches, or more than one; the message names the plan's lines. Change the plan and have it approved again. |
| plan.md is not the approved plan; … | `plan.md` changed after the approval. Restore the approved state or plan again with `rework`. |
| the broker found no plan approval when it started; … | The agent ran before the approval. Start the agent again. |
| the plan approval in run.json is not the one the broker read when it started; … | A new approval during the session. Start the agent again. |
| the ecosystem … is not configured; … | The entry under `dependencies` is missing in the base branch. |
| the ecosystem refuses the name or the version of … | A character is missing from `name_chars`, or the name breaks a fixed rule. |
| the ecosystem is not set up for this; … | The action has no command (`add`, `remove` or `update` empty). |
| the configuration file … of the package manager is not as in the base commit: … | Bring the file back to the base commit, or change it through the base branch. |
| the configuration files of the package manager cannot be compared with the base commit; … | The call lacks the comparison with the base commit; a fault of the setup, not of the plan. |
| a change of a dependency needs a reason (--reason); … | Pass `--reason`. |
| the dependency could not be changed; the manifest and the lock file are back to how they were, other files … are not, … | Check other files the package manager wrote (`node_modules`, a lock file in another directory) (as a person, with `git status` for instance). The reason follows, for a failure of the package manager with its output (see below). |
| warning: the manifest and the lock file could NOT be put back … | Check both files by hand before going on. |
| dependency step S… is invalid: … | The plan line is not `<action> <ecosystem> <package>[@<version>]` or has no exact version (`MW-PLAN-015`). |
| deferred step S… is invalid: … | The line does not name exactly one criterion and one follow-up ticket; write `- S5 (deferred): CRITERION-4 -> #190, reason` (`MW-PLAN-016`). |

The reasons behind "could not be changed":

- `the package manager ended with exit code …` or `ran over its time limit`: the package manager failed or ran
  too long; the message names the allowed registries and the redacted output. An unreachable registry shows
  up here.
- `the command left the manifest … as it was`: nothing changed, for instance because the version is already
  there.
- `the command changed the manifest but not the lock file …`: only the manifest changed.
- `the lock file points at the host …`: a source in the lock file is not on an allowed registry. In place of a
  host it may also say `<no URL>` (a value that is no URL), `<no JSON>`, `<invalid authority>`, `<invalid
  escape>` or `<lockfile version 1>`.
- `cannot change …`: a path leaves the project or passes a link, or the command deleted a file. With `the
  command wrote no lock file here` it wrote the lock file elsewhere, mostly at the root of a workspace (see
  [Monorepos](#monorepos)).
- `npm error code EALLOWGIT` in the output: the manifest or a package names a git dependency; the npm preset
  allows none.
- `cannot start …`: the program is missing, or the fresh home was no longer empty before the start.

### Limits of dependency changes

- There is no sandbox. The package manager runs on the host and reaches the network and every file the user
  can write. `--ignore-scripts` stops npm's scripts, not a manager that runs files of the project.
- Nobody checks transitive packages one by one. The host check only makes sure they come from an allowed
  registry.
- Private registries and git sources work only through `env` and the `config_files` of the base commit; the
  npm preset refuses git dependencies altogether (`--allow-git=none`, from npm 11.9.0 on). Older versions ignore the
  switch with the warning `Unknown cli config "--allow-git"`; there the path stays open, and a git
  dependency in the manifest can run a program. Use npm 11.9.0 or later. The command does not see `~/.npmrc`, `~/.cargo/credentials.toml`, `~/.ssh` or
  `~/.gitconfig`. The caches in the home are empty on every run; when `npm_config_cache` is set, npm uses that
  cache of the host.
- The checks apply only to the path through `deps`. If an agent writes manifest and lock file by hand, only
  the review of the diff remains.
- If the broker ends while the package manager runs, nothing restores the files.
- The check refuses `file:` dependencies and npm lock files of version 1. It lets `http://` to an allowed
  registry through.
- The broker waits up to 600 seconds for the package manager and answers no other request meanwhile. If the
  agent's tool gives up earlier (Claude Code after 120 seconds, 600 at most), the change goes on. Calling the
  same line again then reports an unchanged manifest; `mergewarden timeline` shows whether the change
  succeeded.
- The broker takes the values of `env` out of the agent's environment. The same user can still read the
  broker's environment, depending on the operating system. The other residual risks are in the ADR.

## Checks

```bash
mergewarden test
mergewarden test --gate
mergewarden test -- cargo test
mergewarden mutate -- cargo test
mergewarden mutate --framework
mergewarden evidence
mergewarden --role reviewer review
mergewarden check
mergewarden rules --language rust
```

`test` runs the command (or the configured parts) without a shell and writes `tests.json`; the protocol names the command line of every part (`commands`). A criterion that names only commands in backticks ("`cargo xtask ci` is green") counts as proven when a green run of `test` for the current diff holds exactly that command line; the checker does not judge it. A red run, a missing one and a run for an older diff prove nothing, and the checker judges as before (`ACCEPTANCE-04` without a judgment). A project with configured tests runs the command as a configured part; a command in the call is not allowed there. The definition of done, such as `cargo xtask ci`, therefore stands under `gate`; `test --gate` runs it and the protocol names its command line like that of a part. A red test is no
error. The command gets only `PATH`, `HOME`, the locale variables, `TMPDIR`, `TZ`,
`TERM`, `USER`, `LOGNAME`, `SHELL` and the toolchain places `RUSTUP_HOME`, `CARGO_HOME`, `RUSTUP_TOOLCHAIN`; the value of a secret (names like `*_TOKEN`,
from 8 characters on) stands as `<REDACTED>` in the output and the report. If the run
creates files that `.gitignore` does not know, `test` names them as a hint
(`new_files` in `tests.json`). This protects against accidents and is no sandbox. `mutate` applies `mutation.json` in a copy of the tree: if the tests fail
there, the guarantee is proven, otherwise the mutant survived. `evidence` reads
from the protocol whether a test was red before it was green. A diff state with a failure and a pass is
unreliable and does not prove the order; `evidence` and the review package name it. Only the roles `reviewer` and `human` record a review round; `review` refuses every other one, the default `developer` included. `review` binds a
round to the diff and names every binding finding with rule, location and description, for a configured check
also the command that reproduces it; `rules` shows the rule catalogue. Blocking findings stop
`finish` only at completion (milestone 5). When `open-mr` or `finish` refuses for blocking findings,
the message names the same findings as `review`. An MW-CHECK-01 finding names only the check and its command, so
the same diff gives the same finding; `check` runs the configured checks on the diff and shows the output of each
failed one (stdout and stderr, at most 200 lines per check, control characters escaped). So an agent that may
call only `mergewarden` also reads what the check finds wrong. `check` changes nothing and writes nothing into
the protocol. Because a check can run code of the diff (a build script, say), the checks of `review` and `check`
start like `test` with the allowed variables only; the value of a secret stands as `<REDACTED>` in the output,
which ends after 64 KiB.

The mutant stands in `mutation.json` in the run directory, with exactly these keys and no others:

```json
{"criterion": "CRITERION-1", "path": "src/add.rs", "line": 3, "from": "a < b", "to": "a <= b"}
```

`criterion` is the criterion the mutant is meant to prove, `path` a file in the diff, `line` the line (from 1),
`from` the text in that line and `to` its replacement. An unknown or missing key makes the file unreadable; the
message and `mergewarden mutate --help` name the format.

`mutate --framework` takes the mutation tool from `mutation_frameworks` (base branch) instead of `mutation.json` and lets it
mutate the changed code itself; a command after it is an error. The output names per criterion how many mutants the tests
caught and how many survived, and the timeouts (they count as caught) per criterion and in total, plus the unassigned mutants and those missing because of
`max_mutants`; the protocol keeps one
entry per mutant.

### Rule catalogue: base branch or working tree

`review` and `finish` read the rule catalogue (`rules.json` and `rules/` in the rules directory) from the
base branch, not from the working tree. An agent cannot set a rule to `enabled: false` or `mode: observe`
in its own working tree, or lower its severity, and so hide findings of the local review; a change to the
catalogue counts after the merge. The same holds for the MCP server and the command `rules`.

Two cases read the working tree, and both appear in the protocol of the run as a `rules.source` line:

- The base branch has no catalogue yet (or the project is no repository, or the rules directory lies
  outside it).
- You pass `--rules-from-worktree` to try a new rule before it is merged. The pipeline does not know the
  switch; neither does the MCP server.

When a branch changes the catalogue so that it is unreadable or invalid, `review` reports this as
`MW-RULES-001`, and `finish` blocks until the file is right. If the catalogue is already broken on the base
branch, every run fails at reading the rules. Then repair it in a run on the command line and pass
`--rules-from-worktree` with every command.

(ADR 261212-080013)

### Observing new rules

A new rule can raise many false alarms. Without a trial period, that only shows when a run is blocked. So a single
rule or a single approval duty starts in observe mode and is switched to enforcing once the protocol shows it
is quiet enough (ADR 261207-073109). The mode always belongs to exactly one rule, never to
a group of rules.

In `rules.json` and in the JSON files under `rules/`, `mode` (`observe` or `enforce`, default `enforce`) stands
on the rule. A rule that overrides an earlier one keeps its mode as long as it names none. In the approval rules
the feature `Mode: observe` or `Mode: enforce` follows the first feature; an exemption has no mode.

```json
{"rules": [
  {"id": "MW-REVIEW-002", "mode": "observe"},
  {"id": "MW-PROJ-001", "title": "no unsafe block", "target": "review", "severity": "must", "mode": "observe"}
]}
```

```markdown
- APPROVAL-04 (Code; Paths: src/billing/**; Mode: observe): billing code
```

An observed rule works as usual. Its findings keep severity and location, but they do not bind:

- They stand in the protocol (`timeline` names the observed rules of a review round), in `status` (one line
  under the run line) and in `metrics` (a line of its own, "observed rules", apart from the counted rules; an
  observed rule is no failure class). `rules` lists it as "observing".
- They never block `finish` and open no discussion thread at the merge request.
- They trigger no rework: they are no cause of a rework, so they form no standstill, and they use up no attempt.
- MergeWarden does not show them to the developer: the finding count of `review`, the review package and the
  comment of the pipeline leave them out. The comment at the merge request holds the JSON block of the record;
  it lists them with `"observed": true`.
- An observed approval duty asks for no approval and no request at the merge request. `approval-evaluate`,
  `pipeline approval` and `pipeline gate` name the hit in a line "observed, asks for no approval". An observed
  verbal rule does not stop the gate when its judgment is missing; when the judgment names it, a hit is
  reported. `approval-rules.json` carries `"mode": "observe"` for it.

A person switches the rule to enforcing by removing `mode` or setting it to `enforce`. That is a change of the
configuration: it lies under `.mergewarden/`, needs the code approval of a second person in the mode `critical`
(`CONFIG-CHANGE`) and changes the digest of the rule files, so a plan approval is renewed
(ADR 261126-151914). MergeWarden reads the approval rules from the base
branch, never from the working tree. `rules.json` lies in the checkout the agent writes; the same line of
protection holds there as for severity and `enabled: false`, and a person sees the change before deciding on the
finish. There is no replay against earlier runs: the protocol is the data basis.

### Findings by cause

Reviewers often report the same defect several times, at different lines of the same file. So MergeWarden
gathers the blocking findings of `findings.json` by rule and file, without a model and always the same way
(ADR 261207-090903). The file is the location without its line (`:12` or `:12-40`). A
location without a line, such as `plan.md:S2`, forms a group of its own. Observed findings are in no group.

`status` shows the groups below the run line, the same on the command line and in the MCP server:

```text
blocking findings by rule and file:
- CQ-01 in src/a.rs (3): src/a.rs:4, src/a.rs:9-12, src/a.rs:40
- PLAN-01 in plan.md:S2 (1): plan.md:S2
```

After a rework the developer gets the groups in the prompt, right after the reason of the person and in the
output language of the project. They are to treat each group as one cause. The findings themselves stay
single: the protocol keeps every finding, and the standstill detection keeps comparing every finding on its own.

### Answering the findings of the round before

A blocking finding of the reviewer ends only with an answer
(ADR 261224-182340). The reviewer reports it in `findings.json` once more, with the same rule
and location:

| `verdict` | Meaning | Effect |
|---|---|---|
| `closed` | fixed, with the reason in `ground` | ends |
| `refuted` | was unfounded, with the reason in `ground` | ends |
| `confirmed` | still stands | keeps blocking |
| `open` | not settled yet | keeps blocking |

If the reviewer leaves the finding out, it keeps blocking as well. `review` then names the findings without an answer, and
`status` lists them in the groups. What MergeWarden checks itself and the acceptance need no answer, because every round
determines both anew. A person can also lift a finding with `except`.

### Evidence requirement

After the last test run, `finish` checks two pieces of evidence, each with its own switch under
`test_evidence` in `.mergewarden/config.json` (see [configuration](#code-approval)):

- `red_first`: A test run failed before the first one passed (over the whole protocol of the run; it
  stays valid across rework). A failure on a diff state that also has a pass does not count.
- `mutation`: Every criterion with the evidence kind `test` and the strength `must` has a caught mutant
  (`mutate`) that belongs to the current diff. If the diff changes afterwards, `mutate` has to run
  again; a line without a fingerprint from an old protocol counts as stale.

With `off` the check does not run. With `warn` (default) `finish` succeeds and names the shortfall as a
hint (once per shortfall and diff in the protocol; `evidence` and the review package always show it).
With `block`, `finish` rejects and names evidence and criteria. A run without a criterion of the
evidence kind `test` has nothing to prove. If `rules.json` switches off the rule `MW-TEST-001` or
`MW-TEST-005`, the matching evidence counts as `off`. `finish` never runs `mutate` itself. Limit:
`pipeline gate` and the job `approval` do not check the evidence, because they do not read the
protocol (ADR 261201-004505).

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
the interfaces in full or in part. An unknown value or key makes reading the configuration fail. The decisions behind it stand in
ADR 261201-174332 (role), ADR 261201-174333 (stages),
ADR 261201-174334 (contract and review) and
ADR 261201-174335 (protection of the tests, with the known limits).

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
key, an empty field or a criterion the run does not know is an error; the file may be at most 64 KB. The
schema is `docs/schema/interfaces.schema.json`.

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
criterion, an unknown key or value is an error; the file may be at most 64 KB. The schema is
`docs/schema/interface-review.schema.json`. `diff` is the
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
like any other file. There is no size limit per file. A file the process may not read makes the transition
fail, naming its path; a human fixes the read permission. If `tester-base.json` would be larger than 8 MB, the
transition to `tests` is refused before the tester begins. The tester writes the tests in files of their own in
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
`SCOPE-01` (ADR 261117-154717).

##### Closing the stage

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

The schema of `tester-tests.json` is `docs/schema/tester-tests.schema.json`.

Only MergeWarden writes both files; a path in them serves only to compare fingerprints. They lie in the
run directory, which the agent can write as well
(ADR 261125-235734, point 9). So MergeWarden seals every write in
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
build that does not compile; both are red. Without configured `tests` the test command is the agent's: `tests-done -- false` fails
and so counts as "red against the skeleton" and as the red run of "red before green", and
`skeleton-done -- true` "proves" that the skeleton builds. The protocol line does not record the
command, and every run overwrites the test report `tests.json`. This holds only without configured
`tests`; with them both commands refuse any other command. A `run-tests` that passes in `skeleton`
or `interface-review` is the first passing run without a red one before it, so "red before green" stays
missing for the rest of the run, also after the red run of `tests-done`
(ADR 261201-174335).

##### Rejecting the tests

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

##### Protection in the stage build

In the stage `build` the tests of the tester stay protected (`MW-TESTER-001`). The developer may add
tests in new files but may not change a file from `tester-tests.json`. `review`, `finish` and the check
before the pull request compare the working tree with the file: each handed-over test whose fingerprint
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

## Converting ADRs to new identifiers

Two branches that add an ADR at the same time easily take the same running number.
`mergewarden adr migrate` converts the numbered ADRs of a project to identifiers where that does not
happen, and updates the references. First look at what would change, then run the conversion:

```bash
mergewarden adr migrate --dry-run --format timestamp --directory docs/adr
mergewarden --role human adr migrate --format timestamp --directory docs/adr
```

- `--format timestamp` turns `9001-first-topic.md` into `261117-054425.md`, after date and time of
  the first commit in UTC. `--format date-slug` turns it into `2026-11-17-first-topic.md`.
- `--directory` names the directory of the ADRs. If the section `adr` of the configuration holds
  both values (read from the working tree), you can leave them out. `sequence` is no target.
- `--exclude <path>`, repeatable, keeps the content of a file or directory as it is. That helps with
  test data that contains old numbers on purpose. An ADR under such a path is still renamed, but gets
  no alias line. The command also lists no leftovers and no ranges for excluded files. If a path
  matches no file that Git tracks, the command says so. It does not remember the excludes: pass the
  same ones on every later run.

The command reads from the Git history when an ADR was written, and follows the renames that Git
detects. Git detects them by how similar the contents are and can be wrong. So check the dates in the
new identifiers in the dry run.

The dry run (`--dry-run`) changes nothing and needs no role. The conversion itself needs
`--role human` and a working tree without changes and without new files. It does not commit: review
the result with `git diff HEAD`, stage the changes with `git add -u`, then commit them with
`git commit`. Without `git add -u` the commit would hold only the renames with the old content and
`aliases.json`. If the command stops halfway, `git reset --hard && git clean -fd` restores the old
state.

### What the command checks first

Before it changes anything, the command stops, in the dry run too, when

- the configuration file in the working tree cannot be read or is faulty, even if you pass `--format`
  and `--directory`,
- the target form or the directory is named neither in the call nor in the configuration,
- the project is not a Git repository or is a shallow clone, because the history is missing,
- the ADR directory does not exist or holds no files,
- `--directory` or `--exclude` leads out of the project or names the project itself,
- a file that Git tracks cannot be read, for example for lack of permissions,
- a numbered ADR is not committed yet,
- one number appears with different slugs (`9001-topic.md` and `9001-topic.en.md`, in contrast, are
  one ADR in two languages),
- `aliases.json` in the ADR directory cannot be read or is invalid,
- an ADR carries a number that is already an alias,
- with `date-slug` the new file name is already taken,
- an ADR that is not under `--exclude` is no readable text file, such as a symbolic link.

### What is rewritten

The command changes only UTF-8 text files that Git tracks. Files in another encoding and binary
files stay as they are, and it lists nothing in them. The run records under `.mergewarden/runs/` and
under the directory named with `--state-file` stay unchanged too. In all other files it rewrites:

- the file name of an ADR, so links too,
- the number after "ADR", for example "ADR 9001" or "ADR-9001",
- lists after it, for example "ADR 9001, 9002 and 9003",
- link texts that consist of the number only and point to that ADR.

### What stays

It does not rewrite ranges such as "ADRs 9001 to 9003", or numbers that stand alone without "ADR" in
front. The hyphenated spelling, "ADR-9001", also stays when

- a file ending follows, as in `ADR-9001.pdf`, `ADR-9001.md` or `ADR-9001-context.png`,
- it stands in a path or an address: the unbroken piece of text around it, bounded by white space,
  brackets, quotation marks, backticks, `|` or dashes, contains `/`, `\`, `?`, `=` or `#`, for
  example `ADR-9001/diagram.png`, `https://wiki.example.com/?q=ADR-9001` or `//ADR-9001` without a
  space,
- it is the target of a Markdown link, as in `[x](ADR-9001)`.

It still rewrites lists with a slash such as "ADR-9001/9002" or "ADR-9001/ADR-9002", and the file name
of an ADR, also with a directory in front and `#anchor` behind it. The command lists everything that
stays with file and line, and you change it by hand where needed.

Read the whole list of numbers that were not replaced. Besides numbers that mean something else, such
as a year, it holds real references: phrases such as "instead of 9001", "ADR" with a number for which
there is no ADR, and ranges without "ADR" in front, such as "9001 to 9003", which show up as single
numbers. Numbers with letters attached, such as "ADR9001" or "9001er", are neither rewritten nor
listed. Search for them yourself.

### After the conversion

The old number can still be found: every ADR gets the line `- **Alias:** ADR 9001`, and
`aliases.json` in the ADR directory holds the new identifier for each old number. If the section
`adr` names the same directory, the command sets `format` there to the new form and removes
`last_numbered`. In doing so it writes the file anew in a uniform format; the order of the keys
stays. Otherwise the configuration stays as it is.

The command changes only files in the project. Issues, merge requests, commit messages and other
places outside it keep the old numbers. `aliases.json` helps you find the ADR that such a number
means.

If a branch later brings another numbered ADR or old references, run the command again after the
merge, with the same `--exclude`. It converts only what is new. A new ADR must not carry a number
that is already an alias.

If you generate an overview from the ADRs, it is still in the old order after the conversion.
Generate it again. In the repository of MergeWarden `cargo xtask adr` does that, but only after a
conversion to `timestamp`; after one to `date-slug` it fails with an error.

The command exists only in the CLI, not as an MCP tool.

## Limits

- One checkout runs exactly one active run; two run directories under one root
  that both do not lie in the base branch make access fail. A second run at the
  same time needs its own worktree.
- The checks call no model and are deterministic. MergeWarden goes to the network only for the host:
  to push and fetch, for ticket, pipeline and approvals, and for the comparison of the run record at `open-mr`
  and `finish`.
- The mutation copy skips `.git`, `.mergewarden/runs`, `target`, `node_modules`,
  `dist` and `.venv`; the first test run in it builds cold. Rules and configuration in `.mergewarden`
  travel with it, so a test may read them and a rule file can be mutated. The test command runs
  once in the unchanged copy first: if it is red there, `mutate` reports an error with the output,
  because such a command would catch every mutant. For a mutation whose path lies in a skipped
  directory, the message names that directory.
  The command starts like a test command: in a process group of its own, with the time limit `test_timeout_seconds` and the cleaned environment (allowed names only, no secrets). A baseline that passes the limit is an error; a mutant that passes it counts as caught.
- A finding outside the changed files never blocks. The exceptions are a changed test of the tester
  (`MW-TESTER-001`) and the findings of the comparison with the host (`MW-RECORD-001` to `-003`).
