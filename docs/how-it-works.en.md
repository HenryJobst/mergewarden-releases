# How it works and the trust model

> [Deutsch](how-it-works.md) · **English**

> Status: version 0.1.0, 2026-12-04

> **Draft.** This page is meant to be published next to the programs. It describes
> what MergeWarden does, what you can rely on and where the limits lie, without
> showing the structure of the source code. All statements are derived from the user
> handbook and the technical documentation and are to be checked against them before
> every release.

## What MergeWarden is

MergeWarden drives one work run for a ticket: plan, approvals, tests, review and a
protocol. The agent works, MergeWarden checks and records what happened. The checks
are deterministic: they rest on rules, diffs, test runs and the state at the host,
not on the judgement of a model.

MergeWarden is no substitute for review by people and no sandbox. It enforces the
process and the approvals; it does not protect against an agent doing harm with the
rights it has (see "Limits").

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
the MCP server; a role cannot give itself these rights.

## The course of a run

A run belongs to exactly one ticket and passes through the phases `Planning`,
`Implementation`, `MergeRequest` and `Done`; `Escalated` and `Aborted` come on top.
Every transition is explicit, typed and checked. A rejection (`rework`) counts
against a budget (default: 3). When it is spent, the run escalates to a person;
`reopen` grants exactly one more cycle.

The plan is checked against the acceptance criteria; the acceptance demands a
judgement with evidence for every criterion and is bound to the diff. A red
pipeline denies the end, even with a valid approval.

Optionally a tester writes the tests before the implementation. The tool enforces
the order "red first, then green"; the developer may not change the tester's tests.

## Where configuration and rules come from

MergeWarden reads configuration, rules and prompts from the base branch, not from
the working tree. A change to these files in the agent's branch does not change the
rules of this run. A configuration with an unknown key or a wrong type is an error
with its location, not a silent default.

## What happens on the machine and at the host

- **Two programs**, no container and no background service: `mergewarden` (command
  line) and `mergewarden-mcp` (MCP server over stdio, no open port).
- **State** lives in files under `.mergewarden/runs/<ticket>/`: the state in
  `run.json`, the protocol in `log.jsonl`. Writes are atomic.
- **The host (GitHub, GitLab)** is asked and written to only for what the call
  needs: push a branch, open a merge request or pull request, labels, comments,
  approval state, pipeline status.
- **The agent holds no tokens.** An agent role reaches the host only through a
  mediator (the broker) that holds the token. The agent is started without
  `GITHUB_TOKEN`, `GITLAB_TOKEN` and similar variables. The token appears neither
  on the command line nor in the environment of `git`.
- **Secret check:** Before every post at the host, MergeWarden checks the text for
  tokens and keys. A hit prevents the post; the message names the rule and the line,
  never the value.
- **Marking:** Every text MergeWarden publishes carries, in its first visible line,
  the notice that an agent wrote it.

## What you can check

The state of a run is readable and comparable (`status`, `timeline`, `audit`). The
protocol holds steps, findings and costs. `doctor` checks a project without changing
anything: configuration, rules, access to the host, protection of the base branch
and labels.

## Limits

These points are known and deliberately stated here:

- **No sandbox.** The agent runs with the `HOME` of the caller, with its files and
  keychain. The filtered environment only keeps tokens of the host away. Whoever
  needs more starts the command in a container or under a separate user. OpenSandbox is planned as the sandbox (see "Planned").
- **The permission mode is no protection against prompt injection.** It refuses
  what is not allowed; it does not protect against a text in the ticket or in the
  code talking the agent into something that is allowed. The mode
  `bypassPermissions` is not used.
- **The protocol is stored locally.** Whoever can write to the run directory can
  forge a line of the role `human`. Against this, the domain logic holds the
  decision, the broker fixes the hold, and every confirmation is bound to the
  fingerprint of the diff. This is not completely closed.
- **The configuration of the agent tool is not protected by `init`.** Its settings and
  files such as `AGENTS.md` live in the repository; an agent that may change them can
  change its own rules. Today only a path rule protects them, which `init` does not yet
  write, so a person enters it by hand.
- **The budget is a limit with overhang:** Claude Code stops only after a turn and
  then costs more than stated.
- **One checkout runs exactly one active run.**
- **The process has so far been tried in one trial run against GitLab.** The
  GitHub connection is checked only against test servers, not against the real host.
- **Findings outside the changed files never block;** the exception is a changed
  test of the tester.
- **It checks only up to the merge.** What happens afterwards in operations is not
  part of MergeWarden.

## Planned

These points are planned but not yet implemented. They are no promise, and there is
no date; a release always describes only what it can do.

| Limit today | Planned answer |
| --- | --- |
| No sandbox, the agent runs with the `HOME` of the caller | A sandbox for the agent run based on OpenSandbox, so that files and keychain of the caller stay outside the agent's reach |
| The protocol is only stored locally and cannot be checked against an independent trail; a run cannot be continued on another device | The protocol moves into the repository and is pushed by MergeWarden itself, not by the agent. The host then holds the trail against which the local protocol is checked, and a run can be continued on another device |
| Files of the agent tool (for example its settings and `AGENTS.md`) are only protected by a path rule that `init` does not yet write | `init` writes the protection of the agent tool's configuration, per tool behind its own interface |
| More files that should never be approved automatically (symlinks, submodule pointers, `CODEOWNERS`) are not yet covered | These files are added as built-in critical paths |
| New rules take effect at once | An observe mode: a new rule first only reports and is enforced after a period of observation |
| Tried against GitLab; GitHub only against test servers, the pipeline template not against a real runner | Trial runs against GitHub and a real runner |
| A catalogue for testing the security boundaries is missing | A security review of our own boundaries with a scenario catalogue that runs as a test suite |

Further planned features:

- Group findings by cause before a rework begins.
- Extend the prompts of the roles per project and per call.
- Program output in further languages.
- JSON schemas for the contracts of the tester role.

## Status of this page

This page describes the version of the respective release. Before every release it
is to be checked against the handbook and the technical documentation.
