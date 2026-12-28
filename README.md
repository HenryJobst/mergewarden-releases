<!-- badges:start -->
[![AI cost](https://img.shields.io/badge/AI_cost-about_4677_USD-blue)](docs/development-effort.md)
[![Tests](https://img.shields.io/badge/Tests-6614-blue)](docs/development-effort.md)
[![Rust LoC](https://img.shields.io/badge/Rust_LoC-250k-blue)](docs/development-effort.md)
[![Line coverage](https://img.shields.io/badge/Line_coverage-92_%25-green)](docs/development-effort.md)
<!-- badges:end -->
[![Sponsor](https://img.shields.io/badge/Sponsor-GitHub%20Sponsors-EA4AAA?logo=githubsponsors&logoColor=white)](https://github.com/sponsors/HenryJobst)

# MergeWarden - Releases

> [Deutsch](README.de.md) · **English**

MergeWarden is the deterministic guard rail for AI-assisted development workflows:
an agent plans, implements and delivers. MergeWarden verifies that the process is
followed and enforces human approvals where they cannot be delegated. The website
lives at [mergewarden.de](https://mergewarden.de).

This repository holds only what belongs to downloading and using the product: the
built programs, their checksums and the license notices. The source code of
MergeWarden lives in another, non-public repository.

## What sets it apart

Most guard rails for coding agents are instructions in a prompt. An agent can
ignore them, misread them or talk its way around them. MergeWarden keeps the rules
outside the agent, in code that the agent cannot change.

- **Checks without a model.** The plan against the acceptance criteria, the tests,
  the findings of a review and the gate before the merge are checked by
  deterministic code. The same input gives the same result.
- **Approvals only by people.** Plan, code, exceptions and finishing a run need the
  role `human`. No agent role can give itself that right. An approval is bound to
  the state it confirmed; if the plan changes afterwards, the approval is void.
- **No credentials for the agent.** The agent starts without tokens for GitHub or
  GitLab. A separate broker process holds them and talks to the host, and a secret
  scan runs before anything is posted.
- **Sandbox by default.** `mergewarden agent --harness …` starts Claude Code or
  OpenCode in a small virtual machine on your computer. There the agent sees a copy
  of the project, but not your home directory, your keychain or your tokens, and it
  reaches only allowed hosts. `mergewarden sandbox-setup` sets it up without Docker
  ([guide](docs/sandbox.md)).
- **Rules from the base branch.** Configuration, rules, prompts and approval rules
  are read from the base branch, never from the agent's working tree. The agent
  cannot change what it is checked against.
- **Evidence instead of reports.** Whether something is done follows from the run:
  tests that MergeWarden runs itself, the diff, the pipeline. Rules catch deleted,
  disabled and weakened tests. With the optional tester role, tests have to fail
  before the implementation and pass after it.
- **Two programs, no service.** A command line and an MCP server offer the same
  actions. No background service runs, and MergeWarden does not operate a hosted
  service that executes your code.

The sandbox runs on Linux with KVM (tested on x86-64) and on Macs with Apple
silicon, not yet on Windows. A project can switch it off for Claude Code. The
agent then runs with the rights of the person who starts it, and so does a free
command after `--`. What MergeWarden does not do yet, and what is planned against
it, is listed under
[Limits](docs/how-it-works.md#limits).

## Contents of a release

Each release under [Releases](../../releases) has one archive per platform (Linux x86_64, Linux aarch64, macOS aarch64) with:

- `mergewarden`: the command line,
- `mergewarden-mcp`: the MCP server,
- the `LICENSE` and the license notices of the libraries used (`NOTICE`),
- `README.md`, `AGENTS.md` (German: `README.de.md`, `AGENTS.de.md`) and the documentation (`docs/`).

The file `SHA256SUMS` holds the checksums of all archives, and `SHA256SUMS.minisig` is its minisign signature. Verify the signature first, then the checksum of the archive; the public key and the commands are in [AGENTS.md](AGENTS.md#install).

How an agent installs and uses MergeWarden is described in [AGENTS.md](AGENTS.md).

<!-- docs:start -->
## Documentation

- [User handbook](docs/guide.md)
- [Sandbox for the agent](docs/sandbox.md)
- [MCP server](docs/mcp.md)
- [Glossary](docs/glossary.md)
- [Language](docs/language.md)
- [How it works and the trust model](docs/how-it-works.md)
- [Assessment against the state of AI-assisted development](docs/landscape-assessment.md)
- [Development effort](docs/development-effort.md)
<!-- docs:end -->

## Feedback

The source code is not public, so there are no pull requests for the program. Bug reports, wishes and questions go in an [issue](../../issues) of this repository; [CONTRIBUTING.md](CONTRIBUTING.md) says what helps.

## Support the project

MergeWarden is free to use under its license. It is developed with AI models. I pay for ongoing subscriptions at Anthropic and ChatGPT for that. The "AI cost" badge above does not show those costs; it shows what the same usage would cost if billed per token. If you use MergeWarden and want to contribute, you can do so through [GitHub Sponsors](https://github.com/sponsors/HenryJobst), once or monthly. It is voluntary; no feature depends on it.

## License

MergeWarden is licensed under the [Functional Source License 1.1, Apache 2.0 Future
License](LICENSE) (`FSL-1.1-ALv2`), Copyright 2026 Henry Jobst. The license permits
any non-commercial use as well as commercial use that does not compete with the
product; two years after a version is published, Apache 2.0 applies to that
version. The license text is included in every archive.

This is not an open-source license as defined by the Open Source Definition; the
source code is not provided. The name "MergeWarden" is not covered by the license
(see the "Trademarks" section of `LICENSE`).
