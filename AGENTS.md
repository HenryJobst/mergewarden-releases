# Instructions for AI agents

> [Deutsch](AGENTS.de.md) · **English**

> Status: version 0.2.0, 2026-12-20

## Purpose

This repository distributes the built programs of MergeWarden, the deterministic
guard rail for AI-assisted development: an agent plans, implements and delivers;
MergeWarden verifies the process and enforces human approvals. There is **no source
code** here. There is nothing to build and nothing to change; changes to the
program are not part of this repository.

## Install

1. Download the archive of the latest release for your system from
   Releases. Archives are named
   `mergewarden-<version>-<platform>.tar.gz`; platforms are `linux-x86_64`,
   `linux-aarch64` and `macos-aarch64`.
2. Before running anything, verify the signature of `SHA256SUMS` first, then the checksum of
   the archive. The minisign public key is
   `RWRnz6Jm5mu5cS8jeIZNnbgoW608gXDYXl1u9mXqdXFhsYJe6AiwYEAc`:
   `minisign -Vm SHA256SUMS -P RWRnz6Jm5mu5cS8jeIZNnbgoW608gXDYXl1u9mXqdXFhsYJe6AiwYEAc` and
   `sha256sum --check --ignore-missing SHA256SUMS`.
3. Put `mergewarden` (command line) and `mergewarden-mcp` (MCP server) into a
   directory on the `PATH`.
4. Check: `mergewarden --lang en status` in a project directory.

None of this needs Rust or a compiler. An agent does not run scripts from the
network and installs only what the user asks it to install.

## Set up a project

This is the work of a person (`--role human`), not of an agent:

```bash
mergewarden --role human init
git add .mergewarden && git commit -m "mergewarden: set up the project"
mergewarden --role human doctor
```

`init` creates `.mergewarden/config.json`, the template of the approval rules and
the labels at the host. `doctor` changes nothing and checks configuration, access,
protection of the base branch and labels. MergeWarden reads configuration and rules
from the base branch; the files must be there before they apply. The details are in
the user handbook (section "Installation").

## Use

A run belongs to exactly one ticket and lives under `.mergewarden/runs/<ticket>/`:

```bash
mergewarden start 42
mergewarden status
mergewarden --lang en status
```

For agents the MCP server is the direct route. It offers the same actions as tools
and runs over stdio:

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

The role is set when the server starts: `--role analyst|developer|reviewer|tester`
for agents.

## Rules for agents

- An agent never grants an approval (plan, code, exception, abort) itself. The role
  `human` exists for that; an agent neither starts it nor works around it.
- Only a person changes `.mergewarden/config.json` and the approval rules. An agent
  does not adjust them to pass a check.
- Credentials (`GITHUB_TOKEN`, `GITLAB_TOKEN`) belong in the person's environment,
  never in commands, files, tickets or logs.
- An agent does not skip a step of the run and does not reinterpret a finding. When
  MergeWarden reports an error, it fixes the cause.

## Further reading

- [User handbook](docs/guide.md), [MCP server](docs/mcp.md) and
  [glossary](docs/glossary.md).
- Website: [mergewarden.de](https://mergewarden.de).

## License

Functional Source License 1.1, Apache 2.0 Future License (`FSL-1.1-ALv2`), see
[LICENSE](LICENSE). Whoever passes MergeWarden on includes the license text.
