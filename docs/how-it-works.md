# How it works and the trust model

> [Deutsch](how-it-works.de.md) · **English**

> Status: version 0.3.0, 2026-12-28

## What MergeWarden is

MergeWarden drives one run per ticket: plan, approvals, tests, review and a run log. The agent works, MergeWarden checks and records what happened. The checks
are deterministic: they rest on rules, diffs, test runs and the state at the host,
not on the judgment of a model.

MergeWarden is no substitute for review by people. It enforces the
process and the approvals; it does not protect against an agent doing harm with the
rights it has; only the [sandbox](sandbox.md) limits what it reaches (see "Limits").

## Roles and approvals

Each role holds only the rights of its task:

- **analyst** reads.
- **developer** implements, pushes and publishes.
- **reviewer** writes discussion threads and comments.
- **tester** (optional) writes and runs tests.
- **human** grants the approvals.

The following decisions belong to the role `human` alone: approve and revoke the
plan, confirm merge readiness, finish, reopen, abort, answer an open question and
grant an exception. The check sits in the domain logic, not in the command line or
the MCP server.

The caller names the role at start. So that an agent cannot simply pick it, the
command line and the MCP server refuse the role `human` when the process belongs
to an agent run. Two features show that. The first is the marker
`MERGEWARDEN_AGENT_RUN` in the environment: `mergewarden agent` sets it, and every
project command that MergeWarden starts (tests, check steps, `mutate`) carries it,
even when a person triggers the call. The same holds for hooks and filters that
MergeWarden starts through git. The second is the chain of parent processes:
if a `mergewarden agent` is in it, the process counts as part of the agent run,
even when the agent removed the variable. On Linux and Windows this also catches a
process that detaches from the agent with a double fork (Linux: `agent` adopts
orphans and ends them at the end of the run; Windows: a named job). If the origin
cannot be established, `human` stays allowed, so that a start by hand in a terminal
or from the mergewarden-monitor always works. A person therefore approves in a
terminal of their own, not from inside an agent run
(ADR 261222-213739).

## The workflow of a run

A run belongs to exactly one ticket and passes through the phases `Planning`,
`Implementation`, `MergeRequest` and `Done`; there are also `Escalated` and `Aborted`.
Every transition is explicit, typed and checked. Rework (`rework`) counts
against a budget (default: 3). When it is spent, the run escalates to a person;
`reopen` grants exactly one more cycle.

The plan is checked against the acceptance criteria; acceptance requires a
judgment with evidence for every criterion and is bound to the diff. A red pipeline prevents finishing, even with a valid approval.

Optionally a tester writes the tests before the implementation. The tool enforces
the order "red first, then green"; the developer may not change the tester's tests.

## Where configuration and rules come from

MergeWarden reads configuration, rules and prompts from the base branch, not from
the working tree. A change to these files in the agent's branch does not change the
rules of this run. A configuration with an unknown key or a wrong type is reported as an
error with its location, not silently replaced by a default.

## What happens on the machine and at the host

- **Two programs**, no container and no background service: `mergewarden` (command
  line) and `mergewarden-mcp` (MCP server over stdio, no open port).
- **State** lives in files under `.mergewarden/runs/<ticket>/`: the state in
  `run.json`, the run log in `log.jsonl`. Writes are atomic.
- **The host (GitHub, GitLab)** is queried and written to only for what the call
  needs: pushing a branch, opening a merge request or pull request, labels, comments,
  approval state, pipeline status.
- **The agent holds no tokens.** An agent role reaches the host only through a broker, a separate process that holds the token. The agent is started without
  `GITHUB_TOKEN`, `GITLAB_TOKEN` and similar variables. The token appears neither
  on the command line nor in the environment of `git`.
- **Secret check:** Before every post to the host, MergeWarden checks the text for
  tokens and keys. A match prevents the post; the message names the rule and the line,
  never the value.
- **Marking:** Every text MergeWarden publishes carries, in its first visible line,
  the notice that an agent wrote it.

## What you can check

The state of a run is readable and comparable (`status`, `timeline`, `audit`). The
run log holds steps, findings and costs. `doctor` checks a project without changing
anything: configuration, rules, access to the host, protection of the base branch
and labels.

## Limits

These limits are known:

- **The block on `human` in an agent run guards against accidents, not against an attack.**
  An agent that runs with the caller's rights and attacks on purpose can get around it: with `ptrace` or
  `/proc` against the start process, by killing `mergewarden agent`, through a service that is not its
  child (`systemd-run --user`, `at`, `cron`, a running `tmux` server, `schtasks`, WMI) and, on Windows,
  by duplicating the job handle. **On macOS the gap is open:** there is neither adoption of orphans nor a
  job. An unrestricted shell, a double fork and removing the variable together lead to `human`. In Kubernetes
  deployments the launcher runs outside the sandbox; there the marker and the boundary of the sandbox
  protect, not the check of the parent chain.
- **Without the sandbox there is no isolation.** If the project switches it off for Claude Code (`sandbox.off`), or if you
  start a free command after `--`, the agent runs with the `HOME` of the caller, with the caller's
  files and keychain. The filtered environment only keeps the host's tokens away from it.
- **The [sandbox](sandbox.md) has limits.** `mergewarden agent --harness …` starts Claude Code or OpenCode in a local
  virtual machine, on Linux and on Macs with an Apple processor. OpenCode runs only there, with a
  [provider](glossary.md) of your choice. An allowed host remains a way out, test results remain
  statements of the guest, and whoever starts code of the agent on the host after the run is not protected.
- **The permission mode is no protection against prompt injection.** It refuses
  what is not allowed; it does not protect against a text in the ticket or in the
  code talking the agent into something that is allowed. The mode
  `bypassPermissions` is not used.
- **The run log is in the working tree and is writable there.** Whoever can write to
  the run directory can forge a log line for the role `human`. To counter this, the domain logic
  holds the decision, the broker pins the hold, every confirmation is bound to the
  fingerprint of the diff, and MergeWarden compares the run record with the state at the
  host (ADR 261209-061215). This does not close the gap completely.
- **The protection of the agent tool's configuration is a base, not a seal.** `init` writes
  the deny rules for Claude Code and OpenCode and the path rule `APPROVAL-06` for the files
  that give an agent tools or rights (settings, `.mcp.json`, `AGENTS.md`, `CODEOWNERS`).
  `Bash` stays allowed, and for a tool `init` does not know, a person enters the path rule
  by hand.
- **The budget can be overshot:** Claude Code stops only after a turn has finished
  and can then cost more than stated. MergeWarden ends OpenCode a few steps after the budget is reached, and without a
  known price `--budget` does not limit a run with OpenCode. Only a limit at the provider bounds it reliably.
- **Each checkout holds exactly one active run.**
- **An agent can influence local results.** The local run is not a reliable
  verifier: what tests, check steps and the run log report lies in the agent's working
  tree. The pipeline mode, which moves the check to the CI runner, will follow in a later version.
- **The test job of the GitLab template protects only the tokens it knows.** Code from the
  merge request can read the variables of the runner's shell. The template stops when the job
  sees one of MergeWarden's tokens; the project itself has to limit every other secret CI
  variable to other jobs. GitLab gives `CI_JOB_TOKEN` to every job; it stays readable and is
  valid while the job runs.
- **The GitLab template has a known gap.** The job `tests` runs the check steps first and
  then the test commands in the same file system. Test code from the merge request can
  therefore overwrite `check-steps.json` and report a red check step as green. For
  critical changes the approval of a second person helps; for all others there is no
  countermeasure.
- **The process has so far been tried in one trial run against GitLab and in one run against GitHub.**
  The GitHub run was the public sample repository (`HenryJobst/mergewarden-example`, release 0.2.0);
  beyond that the GitHub connection is checked only against test servers.
- **Findings outside the changed files never block;** the exception is a change
  to a tester's test.
- **It checks only up to the merge.** What happens afterwards in operations is not
  part of MergeWarden.

## Planned

These points are planned but not yet implemented. They are not a promise, and there is
no date; a release always describes only what it can do.

| Limit today | Planned answer |
| --- | --- |
| The sandbox exists only for Claude Code and OpenCode and not on Windows | More agent tools in the sandbox, Windows, and OpenSandbox in a Kubernetes cluster |
| More files that should never be approved automatically (symlinks, submodule pointers, `CODEOWNERS`) are not yet covered | These files are added as built-in critical paths |
| Tried against GitLab and in one run against GitHub (sample repository), otherwise GitHub only against test servers; the pipeline template not yet against a real runner | More trial runs against GitHub and a trial run against a real runner |
| A catalogue for testing the security boundaries is missing | A security review of our own boundaries with a scenario catalogue that runs as a test suite |

Further planned features:

- Extending the role prompts per project and per call.
- Program output in more languages.

## Status of this page

This page describes the version of the release it belongs to. Before every release it
must be checked against the user handbook and the technical documentation.
